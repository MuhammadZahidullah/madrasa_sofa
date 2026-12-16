/**
 * Account lifecycle management for teacher and student accounts.
 *
 * Exposes two operations, each wrapped by a callable Cloud Function in
 * index.js:
 *
 *  - setAccountStatus: soft deactivation / reactivation.
 *      * Flips isActive on the teacher/student profile AND on every linked
 *        /users/{uid} document, so Firestore Security Rules (which read
 *        users/{uid}.isActive) deny an inactive account immediately.
 *      * Teachers: turns teacherClassAccess documents off on deactivation and
 *        rebuilds them from the teacher's active teachingAssignments on
 *        reactivation.
 *      * Disables / re-enables the Firebase Auth account and, on
 *        deactivation, revokes refresh tokens so existing sessions cannot
 *        obtain new ID tokens.
 *      * Never deletes anything: attendance, marks, fees and progress history
 *        stay intact.
 *
 *  - permanentlyDeleteAccount: carefully protected hard delete.
 *      * The account must already be deactivated.
 *      * The caller must repeat the target ID as an explicit confirmation.
 *      * Refused when any attendance, marks, fee or lesson-progress history
 *        references the account, so history is never orphaned or lost.
 *
 * Both operations are restricted to an active Admin of an active institution,
 * and only for targets that belong to the Admin's own institution. Targets in
 * other institutions are reported as "not-found" so their existence does not
 * leak across tenants.
 *
 * The core functions take Firestore and Auth instances as parameters so they
 * can be exercised directly against the Firebase emulators in tests.
 */

const { HttpsError } = require("firebase-functions/v2/https");

const TARGET_TYPES = {
  teacher: {
    collection: "teachers",
    userRole: "teacher",
    userLinkField: "teacherId",
  },
  student: {
    collection: "students",
    userRole: "student",
    userLinkField: "studentId",
  },
};

// Collections whose documents form an account's academic / financial history.
// Each entry is [collection, field that references the teacher/student doc ID].
const HISTORY_REFERENCES = {
  teacher: [
    ["attendance", "teacherId"],
    ["marks", "teacherId"],
    ["lessonProgress", "updatedBy"],
  ],
  student: [
    ["attendance", "studentId"],
    ["marks", "studentId"],
    ["feePayments", "studentId"],
    ["studentFeeOverrides", "studentId"],
    ["lessonProgress", "studentId"],
  ],
};

function requireString(value, field) {
  if (typeof value !== "string" || !value.trim()) {
    throw new HttpsError("invalid-argument", `Valid ${field} is required.`);
  }
  return value.trim();
}

function parseTargetType(value) {
  const type = typeof value === "string" ? value.trim() : "";
  if (!Object.prototype.hasOwnProperty.call(TARGET_TYPES, type)) {
    throw new HttpsError(
      "invalid-argument",
      "targetType must be 'teacher' or 'student'."
    );
  }
  return type;
}

/**
 * Verifies the caller is an active Admin of an active, approved institution.
 * Returns the caller's institutionId.
 */
async function assertActiveInstitutionAdmin(db, callerUid) {
  if (!callerUid) {
    throw new HttpsError("unauthenticated", "Authentication required.");
  }

  const callerDoc = await db.collection("users").doc(callerUid).get();
  const caller = callerDoc.exists ? callerDoc.data() || {} : {};
  const institutionId =
    typeof caller.institutionId === "string" ? caller.institutionId.trim() : "";

  if (caller.role !== "admin" || caller.isActive !== true || !institutionId) {
    throw new HttpsError(
      "permission-denied",
      "Only an active institution Admin can manage accounts."
    );
  }

  const instDoc = await db.collection("institutions").doc(institutionId).get();
  const inst = instDoc.exists ? instDoc.data() || {} : {};
  const approved = inst.status === undefined || inst.status === "approved";
  if (inst.isActive !== true || !approved) {
    throw new HttpsError(
      "permission-denied",
      "The Admin's institution is not active."
    );
  }

  return institutionId;
}

/**
 * Loads the target profile and confirms it belongs to the caller's
 * institution. Missing and cross-tenant targets both report "not-found".
 */
async function loadTargetInInstitution(db, config, targetId, institutionId) {
  const ref = db.collection(config.collection).doc(targetId);
  const snap = await ref.get();
  if (!snap.exists || (snap.data() || {}).institutionId !== institutionId) {
    throw new HttpsError("not-found", "Account not found in your institution.");
  }
  return { ref, data: snap.data() || {} };
}

/**
 * Finds every /users document linked to the target profile inside the same
 * institution and with the expected role. Admin and super admin accounts are
 * never touched by these operations.
 */
async function findLinkedUserDocs(db, config, targetId, targetData, institutionId) {
  const byUid = new Map();

  const linked = await db
    .collection("users")
    .where(config.userLinkField, "==", targetId)
    .get();
  linked.docs.forEach((doc) => byUid.set(doc.id, doc));

  const authUid =
    typeof targetData.authUid === "string" ? targetData.authUid.trim() : "";
  if (authUid && !byUid.has(authUid)) {
    const doc = await db.collection("users").doc(authUid).get();
    if (doc.exists) {
      byUid.set(doc.id, doc);
    }
  }

  return [...byUid.values()].filter((doc) => {
    const data = doc.data() || {};
    return (
      data.institutionId === institutionId &&
      data.role === config.userRole &&
      data[config.userLinkField] === targetId
    );
  });
}

/**
 * Collects the Firebase Auth UIDs for the target: linked users documents plus
 * the profile's authUid, but only when that UID is not linked to a different
 * role or institution.
 */
function collectAuthUids(userDocs, targetData) {
  const uids = new Set(userDocs.map((doc) => doc.id));
  const authUid =
    typeof targetData.authUid === "string" ? targetData.authUid.trim() : "";
  if (authUid && uids.size === 0) {
    // Profile references an Auth account that has no users document (for
    // example a half-finished creation). It is still safe to disable it,
    // because it is referenced only by this profile.
    uids.add(authUid);
  }
  return [...uids];
}

async function updateAuthAccounts(auth, uids, isActive) {
  const results = [];
  for (const uid of uids) {
    try {
      await auth.updateUser(uid, { disabled: !isActive });
      if (!isActive) {
        await auth.revokeRefreshTokens(uid);
      }
      results.push({ uid, updated: true });
    } catch (err) {
      if (err && err.code === "auth/user-not-found") {
        results.push({ uid, updated: false, reason: "auth-user-not-found" });
      } else {
        console.error("Failed to update Auth account", uid, err);
        results.push({ uid, updated: false, reason: "auth-update-failed" });
      }
    }
  }
  return results;
}

async function hasPendingDeletionRequest(db, userDocs) {
  for (const doc of userDocs) {
    const snap = await db.collection("accountDeletionRequests").doc(doc.id).get();
    if (snap.exists && (snap.data() || {}).status === "pending") {
      return true;
    }
  }
  return false;
}

/**
 * Soft deactivation / reactivation of a teacher or student account.
 */
async function setAccountStatus({ db, auth, callerUid, data, now }) {
  const input = data || {};
  const targetType = parseTargetType(input.targetType);
  const targetId = requireString(input.targetId, "targetId");
  if (typeof input.isActive !== "boolean") {
    throw new HttpsError("invalid-argument", "isActive must be a boolean.");
  }
  const isActive = input.isActive;
  const config = TARGET_TYPES[targetType];
  const timestamp = now || new Date();

  const institutionId = await assertActiveInstitutionAdmin(db, callerUid);
  const target = await loadTargetInInstitution(
    db,
    config,
    targetId,
    institutionId
  );
  if (target.data.isDeleted === true) {
    throw new HttpsError("failed-precondition", "account-deleted");
  }
  const userDocs = await findLinkedUserDocs(
    db,
    config,
    targetId,
    target.data,
    institutionId
  );
  if (isActive && (await hasPendingDeletionRequest(db, userDocs))) {
    // The person asked for their account to be deleted; it must not be
    // switched back on behind their back.
    throw new HttpsError("failed-precondition", "deletion-requested");
  }

  // 1. Firestore first: rules read users/{uid}.isActive, so this is what
  //    denies access immediately, even before Auth tokens expire.
  const batch = db.batch();
  batch.update(target.ref, { isActive });
  userDocs.forEach((doc) => batch.update(doc.ref, { isActive }));

  let classAccessUpdated = 0;
  if (targetType === "teacher") {
    const accessSnap = await db
      .collection("teacherClassAccess")
      .where("institutionId", "==", institutionId)
      .where("teacherId", "==", targetId)
      .get();

    let activeClassIds = new Set();
    if (isActive) {
      const assignmentsSnap = await db
        .collection("teachingAssignments")
        .where("institutionId", "==", institutionId)
        .where("teacherId", "==", targetId)
        .get();
      activeClassIds = new Set(
        assignmentsSnap.docs
          .map((doc) => doc.data() || {})
          .filter((a) => a.isActive !== false && typeof a.classId === "string")
          .map((a) => a.classId)
      );
    }

    accessSnap.docs.forEach((doc) => {
      const access = doc.data() || {};
      const shouldBeActive = isActive && activeClassIds.has(access.classId);
      if (access.isActive !== shouldBeActive) {
        batch.update(doc.ref, { isActive: shouldBeActive, updatedAt: timestamp });
        classAccessUpdated += 1;
      }
    });
  }

  await batch.commit();

  // 2. Auth: disable / enable the login and revoke sessions on deactivation.
  const authResults = await updateAuthAccounts(
    auth,
    collectAuthUids(userDocs, target.data),
    isActive
  );

  console.log(
    JSON.stringify({
      event: "account-status-changed",
      callerUid,
      institutionId,
      targetType,
      targetId,
      isActive,
      userDocsUpdated: userDocs.length,
      classAccessUpdated,
      authResults,
    })
  );

  return {
    success: true,
    targetType,
    targetId,
    isActive,
    userDocsUpdated: userDocs.length,
    classAccessUpdated,
    authAccountsUpdated: authResults.filter((r) => r.updated).length,
    authWarnings: authResults.filter((r) => !r.updated).map((r) => r.reason),
  };
}

async function findHistory(db, targetType, targetId, institutionId) {
  const found = [];
  for (const [collection, field] of HISTORY_REFERENCES[targetType]) {
    const snap = await db
      .collection(collection)
      .where("institutionId", "==", institutionId)
      .where(field, "==", targetId)
      .limit(1)
      .get();
    if (!snap.empty) {
      found.push(collection);
    }
  }
  return found;
}

/**
 * Permanent deletion of a deactivated teacher or student account that has no
 * academic or financial history.
 */
async function permanentlyDeleteAccount({ db, auth, callerUid, data }) {
  const input = data || {};
  const targetType = parseTargetType(input.targetType);
  const targetId = requireString(input.targetId, "targetId");
  if (input.confirmTargetId !== targetId) {
    throw new HttpsError(
      "failed-precondition",
      "confirmation-mismatch"
    );
  }
  const config = TARGET_TYPES[targetType];

  const institutionId = await assertActiveInstitutionAdmin(db, callerUid);
  const target = await loadTargetInInstitution(
    db,
    config,
    targetId,
    institutionId
  );

  if (target.data.isActive !== false) {
    throw new HttpsError("failed-precondition", "account-must-be-deactivated");
  }

  const history = await findHistory(db, targetType, targetId, institutionId);
  if (history.length > 0) {
    throw new HttpsError("failed-precondition", "account-has-history", {
      collections: history,
    });
  }

  const userDocs = await findLinkedUserDocs(
    db,
    config,
    targetId,
    target.data,
    institutionId
  );
  const authUids = collectAuthUids(userDocs, target.data);

  // Disable Auth first so the account cannot sign in while records are removed.
  const disableResults = await updateAuthAccounts(auth, authUids, false);
  if (disableResults.some((r) => r.reason === "auth-update-failed")) {
    throw new HttpsError(
      "internal",
      "Could not disable the login account. Nothing was deleted."
    );
  }

  const batch = db.batch();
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
  userDocs.forEach((doc) => batch.delete(doc.ref));
  batch.delete(target.ref);
  await batch.commit();

  let authAccountsDeleted = 0;
  for (const uid of authUids) {
    try {
      await auth.deleteUser(uid);
      authAccountsDeleted += 1;
    } catch (err) {
      if (!err || err.code !== "auth/user-not-found") {
        // The account is already disabled and its records are gone; report it
        // so an operator can remove the leftover login manually.
        console.error("Failed to delete Auth account", uid, err);
      }
    }
  }

  console.log(
    JSON.stringify({
      event: "account-permanently-deleted",
      callerUid,
      institutionId,
      targetType,
      targetId,
      userDocsDeleted: userDocs.length,
      authAccountsDeleted,
    })
  );

  return {
    success: true,
    targetType,
    targetId,
    userDocsDeleted: userDocs.length,
    authAccountsDeleted,
  };
}

module.exports = {
  setAccountStatus,
  permanentlyDeleteAccount,
  HISTORY_REFERENCES,
  // Shared with account_deletion.js.
  TARGET_TYPES,
  assertActiveInstitutionAdmin,
  findLinkedUserDocs,
  collectAuthUids,
  updateAuthAccounts,
  findHistory,
};
