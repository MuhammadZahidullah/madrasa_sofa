/**
 * Account lifecycle security tests (E1: deactivation and deletion).
 *
 * Runs the setAccountStatus and permanentlyDeleteAccount Cloud Function logic
 * (functions/account_management.js) against the Firestore AND Auth emulators,
 * then checks with the real security rules what each account can still do.
 *
 * Covers:
 *  - Deactivation: profile, users/{uid}, class access and Auth are all turned
 *    off; Firestore rules deny the account immediately; login is blocked.
 *  - Soft delete preserves attendance history.
 *  - Reactivation restores access, rebuilt from teaching assignments.
 *  - Cross-institution protection for both operations.
 *  - Caller authorization (unauthenticated, teacher, inactive admin).
 *  - Permanent deletion guards: must be inactive, explicit confirmation,
 *    refused when history exists, removes everything otherwise.
 *  - Client-side rules: deletes of teachers/students/users and teacher
 *    edits of a student's isActive are denied.
 *
 * Run (no production connection; demo project only):
 *   npx firebase emulators:exec --only firestore,auth \
 *     --project demo-account-lifecycle --config test_rules/firebase.json \
 *     "node test_rules/account_lifecycle_security_test.js"
 */

const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require("@firebase/rules-unit-testing");
const admin = require("firebase-admin");
const fs = require("fs");
const path = require("path");
const {
  setAccountStatus,
  permanentlyDeleteAccount,
} = require("../functions/account_management");

const PROJECT_ID = "demo-account-lifecycle";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");
const AUTH_HOST = process.env.FIREBASE_AUTH_EMULATOR_HOST || "127.0.0.1:9099";

if (!process.env.FIRESTORE_EMULATOR_HOST || !process.env.FIREBASE_AUTH_EMULATOR_HOST) {
  console.error(
    "FIRESTORE_EMULATOR_HOST and FIREBASE_AUTH_EMULATOR_HOST must be set. " +
      "Run this file through `firebase emulators:exec --only firestore,auth`."
  );
  process.exit(2);
}

const INST_A = "inst_a";
const INST_B = "inst_b";
const CLASS_1 = "class_1";
const SUBJECT_1 = "subject_1";

const ADMIN_A = "uid_admin_a";
const ADMIN_B = "uid_admin_b";
const ADMIN_A_INACTIVE = "uid_admin_a_inactive";

const TEACHER_UID = "uid_teacher_1";
const TEACHER_ID = "teacher_1";
const TEACHER_NO_HISTORY_UID = "uid_teacher_2";
const TEACHER_NO_HISTORY_ID = "teacher_2";

const STUDENT_UID = "uid_student_1";
const STUDENT_ID = "student_1";
const STUDENT_NO_HISTORY_UID = "uid_student_2";
const STUDENT_NO_HISTORY_ID = "student_2";
const STUDENT_B_ID = "student_b";

const ATTENDANCE_ID = "attendance_1";
const PASSWORD = "secret123";

let testEnv;
let db;
let auth;
let passed = 0;
let failed = 0;

async function check(name, fn) {
  try {
    await fn();
    passed += 1;
    console.log(`  PASS: ${name}`);
  } catch (err) {
    failed += 1;
    console.error(`  FAIL: ${name}\n        ${err && err.message ? err.message : err}`);
  }
}

function assert(condition, message) {
  if (!condition) throw new Error(message);
}

async function expectHttpsError(promise, code, message) {
  try {
    await promise;
  } catch (err) {
    assert(err.code === code, `expected code ${code}, got ${err.code} (${err.message})`);
    if (message) {
      assert(err.message === message, `expected message ${message}, got ${err.message}`);
    }
    return err;
  }
  throw new Error(`expected HttpsError ${code}, but the call succeeded`);
}

function call(fn, callerUid, data) {
  return fn({ db, auth, callerUid, data });
}

async function signIn(email) {
  const res = await fetch(
    `http://${AUTH_HOST}/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=demo-key`,
    {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ email, password: PASSWORD, returnSecureToken: true }),
    }
  );
  const body = await res.json();
  return { ok: res.ok, error: body.error ? body.error.message : null };
}

// Attendance written from a client (JS Date values become Firestore
// timestamps). Uses today's date so the temporal attendance rules apply.
function newAttendance() {
  const now = new Date();
  const dateKey = now.toISOString().slice(0, 10);
  return {
    studentId: STUDENT_ID, classId: CLASS_1, teacherId: TEACHER_ID, dateKey,
    status: "present", institutionId: INST_A, createdAt: now, updatedAt: now,
  };
}

function clientDb(uid) {
  return testEnv.authenticatedContext(uid).firestore();
}

async function exists(collection, id) {
  return (await db.collection(collection).doc(id).get()).exists;
}

async function data(collection, id) {
  return (await db.collection(collection).doc(id).get()).data();
}

async function seed() {
  const now = admin.firestore.Timestamp.now();
  const batch = db.batch();
  const set = (c, id, d) => batch.set(db.collection(c).doc(id), d);

  set("institutions", INST_A, { name: "Inst A", isActive: true, status: "approved", createdAt: now });
  set("institutions", INST_B, { name: "Inst B", isActive: true, status: "approved", createdAt: now });

  set("users", ADMIN_A, { role: "admin", isActive: true, institutionId: INST_A });
  set("users", ADMIN_B, { role: "admin", isActive: true, institutionId: INST_B });
  set("users", ADMIN_A_INACTIVE, { role: "admin", isActive: false, institutionId: INST_A });

  set("classes", CLASS_1, { name: "Class 1", institutionId: INST_A, isActive: true });
  set("subjects", SUBJECT_1, { name: "Quran", institutionId: INST_A, isActive: true });

  for (const [id, uid] of [[TEACHER_ID, TEACHER_UID], [TEACHER_NO_HISTORY_ID, TEACHER_NO_HISTORY_UID]]) {
    set("teachers", id, { name: id, fatherName: "F", isActive: true, authUid: uid, institutionId: INST_A, createdAt: now });
    set("users", uid, { role: "teacher", isActive: true, teacherId: id, institutionId: INST_A });
    set("teachingAssignments", `assign_${id}`, { teacherId: id, classId: CLASS_1, subjectId: SUBJECT_1, isActive: true, institutionId: INST_A, createdAt: now });
    set("teacherClassAccess", `${id}_${CLASS_1}`, { teacherId: id, classId: CLASS_1, subjectIds: [SUBJECT_1], isActive: true, institutionId: INST_A, updatedAt: now });
  }

  for (const [id, uid] of [[STUDENT_ID, STUDENT_UID], [STUDENT_NO_HISTORY_ID, STUDENT_NO_HISTORY_UID]]) {
    set("students", id, {
      name: id, fatherName: "F", classId: CLASS_1, rollNumber: "1", isActive: true,
      accountStatus: "active", authUid: uid, institutionId: INST_A, createdAt: now,
    });
    set("users", uid, { role: "student", isActive: true, studentId: id, classId: CLASS_1, institutionId: INST_A });
  }
  set("students", STUDENT_B_ID, {
    name: "Other", fatherName: "F", classId: "class_b", rollNumber: "1", isActive: false,
    accountStatus: "active", institutionId: INST_B, createdAt: now,
  });

  set("attendance", ATTENDANCE_ID, {
    studentId: STUDENT_ID, classId: CLASS_1, teacherId: TEACHER_ID, dateKey: "2026-12-01",
    status: "present", institutionId: INST_A, createdAt: now, updatedAt: now,
  });

  await batch.commit();

  for (const uid of [TEACHER_UID, TEACHER_NO_HISTORY_UID, STUDENT_UID, STUDENT_NO_HISTORY_UID]) {
    await auth.createUser({ uid, email: `${uid}@example.com`, password: PASSWORD });
  }
}

async function main() {
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: { rules: fs.readFileSync(RULES_PATH, "utf8") },
  });
  await testEnv.clearFirestore();

  admin.initializeApp({ projectId: PROJECT_ID });
  db = admin.firestore();
  auth = admin.auth();

  // Clean Auth emulator state from earlier runs.
  const existing = await auth.listUsers();
  if (existing.users.length) {
    await auth.deleteUsers(existing.users.map((u) => u.uid));
  }

  await seed();

  console.log("\n=== Baseline ===");
  await check("Active teacher can read a student in an assigned class", () =>
    assertSucceeds(clientDb(TEACHER_UID).collection("students").doc(STUDENT_ID).get()));
  await check("Active student can read own profile", () =>
    assertSucceeds(clientDb(STUDENT_UID).collection("students").doc(STUDENT_ID).get()));
  await check("Active teacher can write attendance for an assigned class", () =>
    assertSucceeds(clientDb(TEACHER_UID).collection("attendance").doc("attendance_new_1").set(newAttendance())));
  await check("Active teacher can sign in", async () => {
    const r = await signIn(`${TEACHER_UID}@example.com`);
    assert(r.ok, `sign-in failed: ${r.error}`);
  });

  console.log("\n=== Caller authorization ===");
  await check("Unauthenticated caller is rejected", () =>
    expectHttpsError(call(setAccountStatus, null, { targetType: "teacher", targetId: TEACHER_ID, isActive: false }), "unauthenticated"));
  await check("Teacher cannot change account status", () =>
    expectHttpsError(call(setAccountStatus, TEACHER_UID, { targetType: "student", targetId: STUDENT_ID, isActive: false }), "permission-denied"));
  await check("Inactive admin cannot change account status", () =>
    expectHttpsError(call(setAccountStatus, ADMIN_A_INACTIVE, { targetType: "teacher", targetId: TEACHER_ID, isActive: false }), "permission-denied"));
  await check("Invalid targetType is rejected", () =>
    expectHttpsError(call(setAccountStatus, ADMIN_A, { targetType: "admin", targetId: ADMIN_B, isActive: false }), "invalid-argument"));
  await check("Non-boolean isActive is rejected", () =>
    expectHttpsError(call(setAccountStatus, ADMIN_A, { targetType: "teacher", targetId: TEACHER_ID, isActive: "no" }), "invalid-argument"));

  console.log("\n=== Cross-institution protection ===");
  await check("Admin B cannot deactivate a teacher of institution A (not-found, no leak)", () =>
    expectHttpsError(call(setAccountStatus, ADMIN_B, { targetType: "teacher", targetId: TEACHER_ID, isActive: false }), "not-found"));
  await check("Admin B cannot deactivate a student of institution A", () =>
    expectHttpsError(call(setAccountStatus, ADMIN_B, { targetType: "student", targetId: STUDENT_ID, isActive: false }), "not-found"));
  await check("Teacher A is still active after the cross-tenant attempts", async () => {
    assert((await data("users", TEACHER_UID)).isActive === true, "users doc was changed");
    assert((await auth.getUser(TEACHER_UID)).disabled === false, "Auth account was disabled");
  });
  await check("Admin A cannot permanently delete a student of institution B", () =>
    expectHttpsError(call(permanentlyDeleteAccount, ADMIN_A, { targetType: "student", targetId: STUDENT_B_ID, confirmTargetId: STUDENT_B_ID }), "not-found"));
  await check("Institution B student still exists", async () =>
    assert(await exists("students", STUDENT_B_ID), "student was deleted"));

  console.log("\n=== Teacher deactivation ===");
  let result;
  await check("Admin A deactivates the teacher", async () => {
    result = await call(setAccountStatus, ADMIN_A, { targetType: "teacher", targetId: TEACHER_ID, isActive: false });
    assert(result.success === true, "success flag missing");
    assert(result.authAccountsUpdated === 1, `expected 1 Auth account updated, got ${result.authAccountsUpdated}`);
  });
  await check("Teacher profile, users doc and class access are all inactive", async () => {
    assert((await data("teachers", TEACHER_ID)).isActive === false, "teacher profile still active");
    assert((await data("users", TEACHER_UID)).isActive === false, "users doc still active");
    assert((await data("teacherClassAccess", `${TEACHER_ID}_${CLASS_1}`)).isActive === false, "class access still active");
  });
  await check("Teaching assignments are kept for reactivation", async () =>
    assert(await exists("teachingAssignments", `assign_${TEACHER_ID}`), "assignment was deleted"));
  await check("Auth account is disabled and refresh tokens revoked", async () => {
    const user = await auth.getUser(TEACHER_UID);
    assert(user.disabled === true, "Auth account not disabled");
    assert(user.tokensValidAfterTime, "tokensValidAfterTime not set");
  });
  await check("Deactivated teacher cannot sign in", async () => {
    const r = await signIn(`${TEACHER_UID}@example.com`);
    assert(!r.ok && r.error === "USER_DISABLED", `expected USER_DISABLED, got ${r.ok ? "success" : r.error}`);
  });
  await check("Rules deny the deactivated teacher reading students", () =>
    assertFails(clientDb(TEACHER_UID).collection("students").doc(STUDENT_ID).get()));
  await check("Rules deny the deactivated teacher reading attendance", () =>
    assertFails(clientDb(TEACHER_UID).collection("attendance").doc(ATTENDANCE_ID).get()));
  await check("Rules deny the deactivated teacher writing attendance", () =>
    assertFails(clientDb(TEACHER_UID).collection("attendance").doc("attendance_new_2").set(newAttendance())));
  await check("Rules deny the deactivated teacher reading their own teacher profile", () =>
    assertFails(clientDb(TEACHER_UID).collection("teachers").doc(TEACHER_ID).get()));
  await check("Rules deny the deactivated teacher reading classes", () =>
    assertFails(clientDb(TEACHER_UID).collection("classes").doc(CLASS_1).get()));
  await check("Deactivated teacher can still read own users doc (app shows 'account disabled')", () =>
    assertSucceeds(clientDb(TEACHER_UID).collection("users").doc(TEACHER_UID).get()));
  await check("Deactivated teacher cannot reactivate themselves", () =>
    assertFails(clientDb(TEACHER_UID).collection("users").doc(TEACHER_UID).update({ isActive: true })));
  await check("Attendance history is preserved", async () =>
    assert(await exists("attendance", ATTENDANCE_ID), "attendance record missing"));

  console.log("\n=== Teacher reactivation ===");
  await check("Admin A reactivates the teacher", async () => {
    result = await call(setAccountStatus, ADMIN_A, { targetType: "teacher", targetId: TEACHER_ID, isActive: true });
    assert(result.success === true, "success flag missing");
  });
  await check("Profile, users doc, class access and Auth are active again", async () => {
    assert((await data("teachers", TEACHER_ID)).isActive === true, "teacher profile inactive");
    assert((await data("users", TEACHER_UID)).isActive === true, "users doc inactive");
    assert((await data("teacherClassAccess", `${TEACHER_ID}_${CLASS_1}`)).isActive === true, "class access inactive");
    assert((await auth.getUser(TEACHER_UID)).disabled === false, "Auth account still disabled");
  });
  await check("Reactivated teacher can sign in", async () => {
    const r = await signIn(`${TEACHER_UID}@example.com`);
    assert(r.ok, `sign-in failed: ${r.error}`);
  });
  await check("Reactivated teacher can read assigned students again", () =>
    assertSucceeds(clientDb(TEACHER_UID).collection("students").doc(STUDENT_ID).get()));
  await check("Reactivation does not restore class access without an assignment", async () => {
    await db.collection("teachingAssignments").doc(`assign_${TEACHER_ID}`).update({ isActive: false });
    await call(setAccountStatus, ADMIN_A, { targetType: "teacher", targetId: TEACHER_ID, isActive: false });
    await call(setAccountStatus, ADMIN_A, { targetType: "teacher", targetId: TEACHER_ID, isActive: true });
    assert((await data("teacherClassAccess", `${TEACHER_ID}_${CLASS_1}`)).isActive === false, "access restored without assignment");
    await db.collection("teachingAssignments").doc(`assign_${TEACHER_ID}`).update({ isActive: true });
    await call(setAccountStatus, ADMIN_A, { targetType: "teacher", targetId: TEACHER_ID, isActive: true });
    assert((await data("teacherClassAccess", `${TEACHER_ID}_${CLASS_1}`)).isActive === true, "access not restored with assignment");
  });

  console.log("\n=== Student deactivation and reactivation ===");
  await check("Admin A deactivates the student", async () => {
    result = await call(setAccountStatus, ADMIN_A, { targetType: "student", targetId: STUDENT_ID, isActive: false });
    assert(result.success === true && result.userDocsUpdated === 1, "unexpected result");
  });
  await check("Student profile, users doc and Auth are inactive", async () => {
    assert((await data("students", STUDENT_ID)).isActive === false, "student profile active");
    assert((await data("users", STUDENT_UID)).isActive === false, "users doc active");
    assert((await auth.getUser(STUDENT_UID)).disabled === true, "Auth not disabled");
  });
  await check("Rules deny the deactivated student reading own profile", () =>
    assertFails(clientDb(STUDENT_UID).collection("students").doc(STUDENT_ID).get()));
  await check("Rules deny the deactivated student reading own attendance", () =>
    assertFails(clientDb(STUDENT_UID).collection("attendance").doc(ATTENDANCE_ID).get()));
  await check("Deactivated student cannot sign in", async () => {
    const r = await signIn(`${STUDENT_UID}@example.com`);
    assert(r.error === "USER_DISABLED", `expected USER_DISABLED, got ${r.ok ? "success" : r.error}`);
  });
  await check("Admin A reactivates the student; access is restored", async () => {
    await call(setAccountStatus, ADMIN_A, { targetType: "student", targetId: STUDENT_ID, isActive: true });
    await assertSucceeds(clientDb(STUDENT_UID).collection("students").doc(STUDENT_ID).get());
    assert((await signIn(`${STUDENT_UID}@example.com`)).ok, "sign-in failed after reactivation");
  });
  await check("Pending student without a login can be deactivated", async () => {
    await db.collection("students").doc("student_pending").set({
      name: "Pending", fatherName: "F", classId: CLASS_1, rollNumber: "9", isActive: true,
      accountStatus: "pending", institutionId: INST_A, createdAt: admin.firestore.Timestamp.now(),
    });
    result = await call(setAccountStatus, ADMIN_A, { targetType: "student", targetId: "student_pending", isActive: false });
    assert(result.success && result.userDocsUpdated === 0 && result.authAccountsUpdated === 0, "unexpected result");
    assert((await data("students", "student_pending")).isActive === false, "pending student still active");
  });

  console.log("\n=== Permanent deletion guards ===");
  await check("Active account cannot be permanently deleted", () =>
    expectHttpsError(call(permanentlyDeleteAccount, ADMIN_A, { targetType: "student", targetId: STUDENT_NO_HISTORY_ID, confirmTargetId: STUDENT_NO_HISTORY_ID }), "failed-precondition", "account-must-be-deactivated"));
  await check("Missing confirmation is rejected", async () => {
    await call(setAccountStatus, ADMIN_A, { targetType: "student", targetId: STUDENT_NO_HISTORY_ID, isActive: false });
    await expectHttpsError(call(permanentlyDeleteAccount, ADMIN_A, { targetType: "student", targetId: STUDENT_NO_HISTORY_ID, confirmTargetId: "wrong" }), "failed-precondition", "confirmation-mismatch");
  });
  await check("Teacher cannot permanently delete accounts", () =>
    expectHttpsError(call(permanentlyDeleteAccount, TEACHER_UID, { targetType: "student", targetId: STUDENT_NO_HISTORY_ID, confirmTargetId: STUDENT_NO_HISTORY_ID }), "permission-denied"));
  await check("Admin B cannot permanently delete institution A's student", () =>
    expectHttpsError(call(permanentlyDeleteAccount, ADMIN_B, { targetType: "student", targetId: STUDENT_NO_HISTORY_ID, confirmTargetId: STUDENT_NO_HISTORY_ID }), "not-found"));
  await check("Student with attendance history cannot be permanently deleted", async () => {
    await call(setAccountStatus, ADMIN_A, { targetType: "student", targetId: STUDENT_ID, isActive: false });
    await expectHttpsError(call(permanentlyDeleteAccount, ADMIN_A, { targetType: "student", targetId: STUDENT_ID, confirmTargetId: STUDENT_ID }), "failed-precondition", "account-has-history");
    assert(await exists("students", STUDENT_ID), "student profile was deleted");
    assert(await exists("users", STUDENT_UID), "users doc was deleted");
    assert(await exists("attendance", ATTENDANCE_ID), "attendance was deleted");
  });
  await check("Teacher with attendance history cannot be permanently deleted", async () => {
    await call(setAccountStatus, ADMIN_A, { targetType: "teacher", targetId: TEACHER_ID, isActive: false });
    await expectHttpsError(call(permanentlyDeleteAccount, ADMIN_A, { targetType: "teacher", targetId: TEACHER_ID, confirmTargetId: TEACHER_ID }), "failed-precondition", "account-has-history");
    assert(await exists("teachers", TEACHER_ID), "teacher profile was deleted");
  });

  console.log("\n=== Permanent deletion ===");
  await check("Deactivated student without history is permanently deleted", async () => {
    result = await call(permanentlyDeleteAccount, ADMIN_A, { targetType: "student", targetId: STUDENT_NO_HISTORY_ID, confirmTargetId: STUDENT_NO_HISTORY_ID });
    assert(result.success && result.authAccountsDeleted === 1, "unexpected result");
    assert(!(await exists("students", STUDENT_NO_HISTORY_ID)), "student profile remains");
    assert(!(await exists("users", STUDENT_NO_HISTORY_UID)), "users doc remains");
    let authGone = false;
    try { await auth.getUser(STUDENT_NO_HISTORY_UID); } catch (e) { authGone = e.code === "auth/user-not-found"; }
    assert(authGone, "Auth account remains");
  });
  await check("Deactivated teacher without history is permanently deleted with assignments and access", async () => {
    await call(setAccountStatus, ADMIN_A, { targetType: "teacher", targetId: TEACHER_NO_HISTORY_ID, isActive: false });
    result = await call(permanentlyDeleteAccount, ADMIN_A, { targetType: "teacher", targetId: TEACHER_NO_HISTORY_ID, confirmTargetId: TEACHER_NO_HISTORY_ID });
    assert(result.success, "unexpected result");
    assert(!(await exists("teachers", TEACHER_NO_HISTORY_ID)), "teacher profile remains");
    assert(!(await exists("users", TEACHER_NO_HISTORY_UID)), "users doc remains");
    assert(!(await exists("teachingAssignments", `assign_${TEACHER_NO_HISTORY_ID}`)), "assignment remains");
    assert(!(await exists("teacherClassAccess", `${TEACHER_NO_HISTORY_ID}_${CLASS_1}`)), "class access remains");
  });
  await check("Other accounts are untouched by permanent deletion", async () => {
    assert(await exists("teachers", TEACHER_ID), "teacher 1 missing");
    assert(await exists("users", ADMIN_A), "admin missing");
    assert(await exists("students", STUDENT_B_ID), "institution B student missing");
  });

  console.log("\n=== Client-side rules (no bypass of the Cloud Functions) ===");
  await check("Admin client cannot delete a student profile directly", () =>
    assertFails(clientDb(ADMIN_A).collection("students").doc(STUDENT_ID).delete()));
  await check("Admin client cannot delete a teacher profile directly", () =>
    assertFails(clientDb(ADMIN_A).collection("teachers").doc(TEACHER_ID).delete()));
  await check("Admin client cannot delete a users document directly", () =>
    assertFails(clientDb(ADMIN_A).collection("users").doc(STUDENT_UID).delete()));
  await check("Active teacher cannot change a student's isActive", async () => {
    await call(setAccountStatus, ADMIN_A, { targetType: "teacher", targetId: TEACHER_ID, isActive: true });
    await call(setAccountStatus, ADMIN_A, { targetType: "student", targetId: STUDENT_ID, isActive: true });
    await assertFails(clientDb(TEACHER_UID).collection("students").doc(STUDENT_ID).update({ isActive: false }));
  });
  await check("Active teacher can still edit a student's basic information", () =>
    assertSucceeds(clientDb(TEACHER_UID).collection("students").doc(STUDENT_ID).update({ phone: "0300" })));
  await check("Admin client can still update a student profile (non-delete)", () =>
    assertSucceeds(clientDb(ADMIN_A).collection("students").doc(STUDENT_ID).update({ address: "Main Road" })));

  console.log(`\n=== Results: ${passed} passed, ${failed} failed ===`);
  await testEnv.cleanup();
  await admin.app().delete();
  process.exit(failed === 0 ? 0 : 1);
}

main().catch((err) => {
  console.error("Fatal test error:", err);
  process.exit(1);
});
