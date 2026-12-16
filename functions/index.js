/**
 * Firebase Cloud Functions for Madrasa Soffa
 *
 * Implements secure callable Cloud Function to create Institution Admin accounts.
 * - Restricted strictly to active Super Admins.
 * - Verifies institution existence and active status.
 * - Creates Firebase Auth user and /users/{uid} profile atomically with rollback on failure.
 * - Handles duplicate email detection safely.
 * - Preserves Super Admin caller's session.
 */

const admin = require("firebase-admin");
const { onCall, HttpsError } = require("firebase-functions/v2/https");

const { onSchedule } = require("firebase-functions/v2/scheduler");

const accountManagement = require("./account_management");
const accountDeletion = require("./account_deletion");

if (!admin.apps.length) {
  admin.initializeApp();
}

/**
 * Callable Cloud Function: createInstitutionAdmin
 *
 * Input:
 * {
 *   institutionId: string,
 *   name: string,
 *   email: string,
 *   password: string
 * }
 */
exports.createInstitutionAdmin = onCall(
  {
    region: "us-central1",
    cors: true,
  },
  async (request) => {
    // 1. Verify caller authentication
    if (!request.auth || !request.auth.uid) {
      throw new HttpsError(
        "unauthenticated",
        "Authentication required. You must be signed in as Super Admin."
      );
    }
    const callerUid = request.auth.uid;

    // 2. Verify caller is an active Super Admin
    const callerDoc = await admin
      .firestore()
      .collection("users")
      .doc(callerUid)
      .get();

    if (!callerDoc.exists) {
      throw new HttpsError(
        "permission-denied",
        "Caller user record not found in system."
      );
    }

    const callerData = callerDoc.data() || {};
    const callerRole = (callerData.role || "").trim().toLowerCase();
    const isSuperAdmin = callerRole === "superadmin";
    const isActive = callerData.isActive === true;

    if (!isSuperAdmin || !isActive) {
      throw new HttpsError(
        "permission-denied",
        "Access denied. Only active Super Admins can create institution admins."
      );
    }

    // 3. Validate input parameters
    const data = request.data || {};
    const { institutionId, name, email, password } = data;

    if (
      !institutionId ||
      typeof institutionId !== "string" ||
      !institutionId.trim()
    ) {
      throw new HttpsError(
        "invalid-argument",
        "Valid institution ID is required."
      );
    }
    const cleanInstId = institutionId.trim();

    if (!name || typeof name !== "string" || name.trim().length < 2) {
      throw new HttpsError(
        "invalid-argument",
        "Admin name is required and must be at least 2 characters."
      );
    }
    const trimmedName = name.trim();

    if (!email || typeof email !== "string" || !email.trim()) {
      throw new HttpsError(
        "invalid-argument",
        "Valid admin email is required."
      );
    }
    const trimmedEmail = email.trim().toLowerCase();
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(trimmedEmail)) {
      throw new HttpsError(
        "invalid-argument",
        "Invalid email address format."
      );
    }

    if (!password || typeof password !== "string" || password.length < 6) {
      throw new HttpsError(
        "invalid-argument",
        "Password must be at least 6 characters long."
      );
    }

    // 4. Verify target institution exists and is active
    const instDoc = await admin
      .firestore()
      .collection("institutions")
      .doc(cleanInstId)
      .get();

    if (!instDoc.exists) {
      throw new HttpsError(
        "not-found",
        "Target institution does not exist."
      );
    }

    const instData = instDoc.data() || {};
    if (instData.isActive !== true) {
      throw new HttpsError(
        "failed-precondition",
        "Target institution is inactive. Admins can only be created for active institutions."
      );
    }

    // 5. Pre-check email uniqueness in Firestore users collection
    const existingFirestoreUser = await admin
      .firestore()
      .collection("users")
      .where("email", "==", trimmedEmail)
      .limit(1)
      .get();

    if (!existingFirestoreUser.empty) {
      throw new HttpsError(
        "already-exists",
        "A user with this email address already exists in the system."
      );
    }

    // 6. Pre-check email uniqueness in Firebase Auth
    try {
      await admin.auth().getUserByEmail(trimmedEmail);
      throw new HttpsError(
        "already-exists",
        "A user with this email address already exists."
      );
    } catch (authLookupErr) {
      if (authLookupErr instanceof HttpsError) {
        throw authLookupErr;
      }
      if (authLookupErr.code !== "auth/user-not-found") {
        console.error("Error checking Firebase Auth email uniqueness:", authLookupErr);
        throw new HttpsError(
          "internal",
          "Error checking user email uniqueness."
        );
      }
    }

    // 7. Create Auth user and Firestore user profile with rollback on failure
    let createdAuthUser;
    try {
      createdAuthUser = await admin.auth().createUser({
        email: trimmedEmail,
        password: password,
        displayName: trimmedName,
        disabled: false,
      });
    } catch (authCreateErr) {
      if (authCreateErr.code === "auth/email-already-exists") {
        throw new HttpsError(
          "already-exists",
          "A user with this email address already exists."
        );
      }
      if (authCreateErr.code === "auth/invalid-password") {
        throw new HttpsError(
          "invalid-argument",
          "Password must be at least 6 characters long."
        );
      }
      console.error("Failed to create Firebase Auth user:", authCreateErr);
      throw new HttpsError(
        "internal",
        `Failed to create user account: ${authCreateErr.message}`
      );
    }

    try {
      await admin
        .firestore()
        .collection("users")
        .doc(createdAuthUser.uid)
        .set({
          uid: createdAuthUser.uid,
          name: trimmedName,
          email: trimmedEmail,
          role: "admin",
          institutionId: cleanInstId,
          isActive: true,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
          createdBy: callerUid,
        });
    } catch (firestoreWriteErr) {
      console.error(
        "CRITICAL: Firestore profile write failed. Rolling back Auth user:",
        createdAuthUser.uid,
        firestoreWriteErr
      );
      try {
        await admin.auth().deleteUser(createdAuthUser.uid);
      } catch (rollbackErr) {
        console.error(
          "CRITICAL: Failed to rollback Auth user after database error:",
          rollbackErr
        );
      }
      throw new HttpsError(
        "internal",
        "Failed to create user profile in database. The operation was safely rolled back."
      );
    }

    return {
      success: true,
      uid: createdAuthUser.uid,
      email: trimmedEmail,
      institutionId: cleanInstId,
      message: "Institution admin account created successfully.",
    };
  }
);

/**
 * Callable Cloud Function: setAccountStatus
 *
 * Soft-deactivates or reactivates a teacher or student account in the
 * caller's institution. See account_management.js for the full contract.
 *
 * Input: { targetType: 'teacher' | 'student', targetId: string, isActive: boolean }
 */
exports.setAccountStatus = onCall(
  {
    region: "us-central1",
    cors: true,
  },
  async (request) =>
    accountManagement.setAccountStatus({
      db: admin.firestore(),
      auth: admin.auth(),
      callerUid: request.auth ? request.auth.uid : null,
      data: request.data,
    })
);

/**
 * Callable Cloud Function: permanentlyDeleteAccount
 *
 * Permanently deletes a deactivated teacher or student account that has no
 * attendance, marks, fee or lesson-progress history.
 *
 * Input: { targetType: 'teacher' | 'student', targetId: string, confirmTargetId: string }
 */
exports.permanentlyDeleteAccount = onCall(
  {
    region: "us-central1",
    cors: true,
  },
  async (request) =>
    accountManagement.permanentlyDeleteAccount({
      db: admin.firestore(),
      auth: admin.auth(),
      callerUid: request.auth ? request.auth.uid : null,
      data: request.data,
    })
);

/**
 * Callable Cloud Function: requestAccountDeletion
 *
 * A signed-in Admin, Teacher or Student asks for their own account to be
 * deleted. Sign-in is turned off immediately; the deletion is completed by an
 * Admin (Super Admin for Admin accounts) or automatically after 30 days.
 * See account_deletion.js for the full contract.
 *
 * Input: { confirm: true }
 */
exports.requestAccountDeletion = onCall(
  {
    region: "us-central1",
    cors: true,
  },
  async (request) =>
    accountDeletion.requestAccountDeletion({
      db: admin.firestore(),
      auth: admin.auth(),
      callerUid: request.auth ? request.auth.uid : null,
      data: request.data,
    })
);

/**
 * Callable Cloud Function: processAccountDeletion
 *
 * Completes a pending deletion request: deletes the login and users document
 * and deletes or anonymizes the teacher/student profile.
 *
 * Input: { uid: string }
 */
exports.processAccountDeletion = onCall(
  {
    region: "us-central1",
    cors: true,
  },
  async (request) =>
    accountDeletion.processAccountDeletion({
      db: admin.firestore(),
      auth: admin.auth(),
      callerUid: request.auth ? request.auth.uid : null,
      data: request.data,
    })
);

/**
 * Scheduled Cloud Function: processOverdueAccountDeletions
 *
 * Once a day, completes every pending deletion request older than 30 days.
 */
exports.processOverdueAccountDeletions = onSchedule(
  {
    region: "us-central1",
    schedule: "every 24 hours",
  },
  async () => {
    await accountDeletion.processOverdueAccountDeletions({
      db: admin.firestore(),
      auth: admin.auth(),
    });
  }
);
