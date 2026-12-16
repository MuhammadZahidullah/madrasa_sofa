/**
 * User-initiated account deletion (Google Play account-deletion requirement).
 *
 * Exposes three operations, wrapped by Cloud Functions in index.js:
 *
 *  - requestAccountDeletion (callable, any signed-in admin/teacher/student):
 *      * Records accountDeletionRequests/{uid} with status "pending" and a
 *        due date DELETION_GRACE_DAYS ahead.
 *      * Immediately turns sign-in off: users/{uid}.isActive = false, the
 *        teacher/student profile isActive = false, teacher class access off,
 *        Firebase Auth disabled and refresh tokens revoked.
 *      * The last active Admin of an institution cannot request deletion, so
 *        an institution is never left without an Admin.
 *
 *  - processAccountDeletion (callable):
 *      * Teacher/student requests: an active Admin of the same institution or
 *        an active Super Admin. Admin requests: an active Super Admin only.
 *
 *  - processOverdueAccountDeletions (scheduled daily): completes every pending
 *    request whose due date has passed, so no request waits longer than
 *    DELETION_GRACE_DAYS.
 *
 * Completing a request:
 *   * Deletes the Firebase Auth account and the users/{uid} document.
 *   * Teachers: deletes teachingAssignments and teacherClassAccess.
 *   * Teacher/student profile: deleted outright when no attendance, marks,
 *     fee or lesson-progress history references it. Otherwise it is
 *     anonymized: personal details (name, father's name, phone, address,
 *     email, qualification, authUid) are removed and the profile is marked
 *     isDeleted, so the institution keeps its academic and financial records
 *     without anything that identifies the person.
 *   * The request document is kept as an audit record without the name.
 */

const { HttpsError } = require("firebase-functions/v2/https");
const {
  TARGET_TYPES,
  assertActiveInstitutionAdmin,
  findLinkedUserDocs,
  collectAuthUids,
  updateAuthAccounts,
  findHistory,
} = require("./account_management");

const REQUESTS = "accountDeletionRequests";
const DELETION_GRACE_DAYS = 30;
const DAY_MS = 24 * 60 * 60 * 1000;
const OVERDUE_BATCH_LIMIT = 100;

const ROLE_TARGET_TYPE = { teacher: "teacher", student: "student" };

// Fields kept on an anonymized profile. Everything else is removed.
const RETAINED_PROFILE_FIELDS = {
  teacher: ["institutionId", "createdAt"],
  student: [
    "institutionId",
    "createdAt",
    "classId",
    "rollNumber",
    "accountStatus",
    "customMonthlyFee",
    "requestedByTeacherId",
  ],
};

function cleanString(value) {
  return typeof value === "string" ? value.trim() : "";
}

function anonymizedLabel(targetId) {
  return `#${targetId.slice(-6)}`;
}

async function loadCaller(db, callerUid) {
  if (!callerUid) {
    throw new HttpsError("unauthenticated", "Authentication required.");
  }
  const snap = await db.collection("users").doc(callerUid).get();
  return snap.exists ? snap.data() || {} : {};
}

async function countOtherActiveAdmins(db, institutionId, excludeUid) {
  const snap = await db
    .collection("users")
    .where("institutionId", "==", institutionId)
    .where("role", "==", "admin")
    .where("isActive", "==", true)
    .get();
  return snap.docs.filter((doc) => doc.id !== excludeUid).length;
}

/**
 * Loads the caller's own teacher/student profile when it belongs to the
 * caller's institution. Returns null otherwise.
 */
async function loadOwnProfile(db, targetType, targetId, institutionId) {
  if (!targetType || !targetId) {
    return null;
  }
  const ref = db.collection(TARGET_TYPES[targetType].collection).doc(targetId);
  const snap = await ref.get();
  if (!snap.exists || (snap.data() || {}).institutionId !== institutionId) {
    return null;
  }
  return { ref, data: snap.data() || {} };
}

/**
 * Signed-in user asks for their own account to be deleted.
 */
async function requestAccountDeletion({ db, auth, callerUid, data, now }) {
  const input = data || {};
  if (input.confirm !== true) {
    throw new HttpsError("invalid-argument", "confirmation-required");
  }

  const caller = await loadCaller(db, callerUid);
  const role = cleanString(caller.role);
  const institutionId = cleanString(caller.institutionId);
  if (!["admin", "teacher", "student"].includes(role) || !institutionId) {
    throw new HttpsError(
      "permission-denied",
      "Only institution accounts can request deletion here."
    );
  }

  const timestamp = now || new Date();
  const requestRef = db.collection(REQUESTS).doc(callerUid);
  const existing = await requestRef.get();
  if (existing.exists && (existing.data() || {}).status === "pending") {
    return {
      success: true,
      alreadyRequested: true,
      dueAt: existing.data().dueAt,
    };
  }

  if (role === "admin") {
    const others = await countOtherActiveAdmins(db, institutionId, callerUid);
    if (others === 0) {
      throw new HttpsError("failed-precondition", "last-admin");
    }
  }

  const targetType = ROLE_TARGET_TYPE[role] || null;
  const targetId = targetType
    ? cleanString(caller[TARGET_TYPES[targetType].userLinkField])
    : "";
  const profile = await loadOwnProfile(db, targetType, targetId, institutionId);
  const dueAt = new Date(timestamp.getTime() + DELETION_GRACE_DAYS * DAY_MS);

  const batch = db.batch();
  batch.set(requestRef, {
    uid: callerUid,
    institutionId,
    role,
    targetId: targetId || null,
    name: cleanString(caller.name),
    status: "pending",
    requestedAt: timestamp,
    dueAt,
  });
  batch.update(db.collection("users").doc(callerUid), { isActive: false });
  if (profile) {
    batch.update(profile.ref, { isActive: false });
  }
  if (targetType === "teacher" && targetId) {
    const accessSnap = await db
      .collection("teacherClassAccess")
      .where("institutionId", "==", institutionId)
      .where("teacherId", "==", targetId)
      .get();
    accessSnap.docs.forEach((doc) => {
      if ((doc.data() || {}).isActive !== false) {
        batch.update(doc.ref, { isActive: false, updatedAt: timestamp });
      }
    });
  }
  await batch.commit();

  const authResults = await updateAuthAccounts(auth, [callerUid], false);

  console.log(
    JSON.stringify({
      event: "account-deletion-requested",
      callerUid,
      institutionId,
      role,
      targetId: targetId || null,
      authResults,
    })
  );

  return { success: true, alreadyRequested: false, dueAt };
}

/**
 * Removes or anonymizes everything linked to a pending request and marks it
 * completed. Shared by the Admin action and the daily scheduler.
 */
async function completeAccountDeletion({ db, auth, requestSnap, now, completedBy }) {
  const req = requestSnap.data() || {};
  const uid = requestSnap.id;
  const institutionId = cleanString(req.institutionId);
  const targetType = ROLE_TARGET_TYPE[req.role] || null;
  const targetId = cleanString(req.targetId);
  const timestamp = now || new Date();

  const batch = db.batch();
  const authUids = new Set([uid]);
  let outcome = "account-deleted";

  if (targetType && targetId && institutionId) {
    const config = TARGET_TYPES[targetType];
    const profile = await loadOwnProfile(db, targetType, targetId, institutionId);

    if (profile) {
      const linkedUsers = await findLinkedUserDocs(
        db,
        config,
        targetId,
        profile.data,
        institutionId
      );
      linkedUsers.forEach((doc) => batch.delete(doc.ref));
      collectAuthUids(linkedUsers, profile.data).forEach((id) => authUids.add(id));

      const history = await findHistory(db, targetType, targetId, institutionId);
      if (history.length === 0) {
        batch.delete(profile.ref);
        outcome = "profile-deleted";
      } else {
        const kept = {};
        for (const field of RETAINED_PROFILE_FIELDS[targetType]) {
          if (profile.data[field] !== undefined) {
            kept[field] = profile.data[field];
          }
        }
        batch.set(profile.ref, {
          ...kept,
          name: anonymizedLabel(targetId),
          fatherName: "",
          ...(targetType === "teacher" ? { assignedClassIds: [] } : {}),
          isActive: false,
          isDeleted: true,
          deletedAt: timestamp,
        });
        outcome = "profile-anonymized";
      }
    }

    if (targetType === "teacher") {
      for (const collection of ["teachingAssignments", "teacherClassAccess"]) {
        const snap = await db
          .collection(collection)
          .where("institutionId", "==", institutionId)
          .where("teacherId", "==", targetId)
          .get();
        snap.docs.forEach((doc) => batch.delete(doc.ref));
      }
    }
  }

  batch.delete(db.collection("users").doc(uid));
  batch.set(requestSnap.ref, {
    uid,
    institutionId: institutionId || null,
    role: req.role || null,
    targetId: targetId || null,
    status: "completed",
    outcome,
    requestedAt: req.requestedAt || null,
    dueAt: req.dueAt || null,
    completedAt: timestamp,
    completedBy,
  });
  await batch.commit();

  const authFailures = [];
  for (const id of authUids) {
    try {
      await auth.deleteUser(id);
    } catch (err) {
      if (!err || err.code !== "auth/user-not-found") {
        console.error("Failed to delete Auth account", id, err);
        authFailures.push(id);
      }
    }
  }
  if (authFailures.length > 0) {
    // Records are gone and the login was already disabled at request time;
    // flag the request so an operator can remove the leftover login.
    await requestSnap.ref.update({ authDeleteFailed: true });
  }

  console.log(
    JSON.stringify({
      event: "account-deletion-completed",
      uid,
      institutionId,
      role: req.role || null,
      outcome,
      completedBy,
      authDeleteFailures: authFailures.length,
    })
  );

  return { outcome, authDeleteFailed: authFailures.length > 0 };
}

/**
 * Admin / Super Admin completes a pending deletion request.
 */
async function processAccountDeletion({ db, auth, callerUid, data, now }) {
  const input = data || {};
  const uid = cleanString(input.uid);
  if (!uid) {
    throw new HttpsError("invalid-argument", "Valid uid is required.");
  }

  const caller = await loadCaller(db, callerUid);
  const isSuperAdmin = caller.role === "superAdmin" && caller.isActive === true;
  const callerInstitutionId = isSuperAdmin
    ? null
    : await assertActiveInstitutionAdmin(db, callerUid);

  const requestSnap = await db.collection(REQUESTS).doc(uid).get();
  const req = requestSnap.exists ? requestSnap.data() || {} : null;
  if (!req || (!isSuperAdmin && req.institutionId !== callerInstitutionId)) {
    throw new HttpsError("not-found", "Deletion request not found.");
  }
  if (req.role === "admin" && !isSuperAdmin) {
    throw new HttpsError("permission-denied", "admin-request-needs-super-admin");
  }
  if (req.status !== "pending") {
    throw new HttpsError("failed-precondition", "request-not-pending");
  }

  const result = await completeAccountDeletion({
    db,
    auth,
    requestSnap,
    now,
    completedBy: callerUid,
  });
  return { success: true, uid, ...result };
}

/**
 * Completes pending requests whose due date has passed.
 */
async function processOverdueAccountDeletions({ db, auth, now }) {
  const timestamp = now || new Date();
  const snap = await db
    .collection(REQUESTS)
    .where("status", "==", "pending")
    .where("dueAt", "<=", timestamp)
    .limit(OVERDUE_BATCH_LIMIT)
    .get();

  let completed = 0;
  let failed = 0;
  for (const requestSnap of snap.docs) {
    try {
      await completeAccountDeletion({
        db,
        auth,
        requestSnap,
        now: timestamp,
        completedBy: "scheduler",
      });
      completed += 1;
    } catch (err) {
      failed += 1;
      console.error("Overdue account deletion failed", requestSnap.id, err);
    }
  }

  console.log(
    JSON.stringify({ event: "overdue-account-deletions", completed, failed })
  );
  return { completed, failed };
}

module.exports = {
  requestAccountDeletion,
  processAccountDeletion,
  processOverdueAccountDeletions,
  completeAccountDeletion,
  DELETION_GRACE_DAYS,
};
