/**
 * User-initiated account deletion tests (Google Play requirement).
 *
 * Runs the requestAccountDeletion, processAccountDeletion and
 * processOverdueAccountDeletions logic (functions/account_deletion.js)
 * against the Firestore AND Auth emulators, and checks the
 * accountDeletionRequests security rules with the real rules file.
 *
 * Run (no production connection; demo project only):
 *   npx firebase-tools@13 emulators:exec --only firestore,auth \
 *     --project demo-account-deletion --config test_rules/firebase.json \
 *     "node test_rules/account_deletion_request_test.js"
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
  requestAccountDeletion,
  processAccountDeletion,
  processOverdueAccountDeletions,
  DELETION_GRACE_DAYS,
} = require("../functions/account_deletion");
const { setAccountStatus } = require("../functions/account_management");

const PROJECT_ID = "demo-account-deletion";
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
const PASSWORD = "secret123";

const SUPER = "uid_super";
const ADMIN_A = "uid_admin_a";
const ADMIN_A2 = "uid_admin_a2";
const ADMIN_B = "uid_admin_b";

const T_HIST_UID = "uid_teacher_hist";
const T_HIST = "teacher_hist";
const T_CLEAN_UID = "uid_teacher_clean";
const T_CLEAN = "teacher_clean";
const S_HIST_UID = "uid_student_hist";
const S_HIST = "student_hist";
const S_CLEAN_UID = "uid_student_clean";
const S_CLEAN = "student_clean";
const S_LATE_UID = "uid_student_late";
const S_LATE = "student_late";

const DAY_MS = 24 * 60 * 60 * 1000;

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

function call(fn, callerUid, data, now) {
  return fn({ db, auth, callerUid, data, now });
}

async function signIn(uid) {
  const res = await fetch(
    `http://${AUTH_HOST}/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=demo-key`,
    {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ email: `${uid}@example.com`, password: PASSWORD, returnSecureToken: true }),
    }
  );
  return res.ok;
}

async function authExists(uid) {
  try {
    await auth.getUser(uid);
    return true;
  } catch (err) {
    if (err.code === "auth/user-not-found") return false;
    throw err;
  }
}

function clientDb(uid) {
  return testEnv.authenticatedContext(uid).firestore();
}

async function doc(collection, id) {
  return db.collection(collection).doc(id).get();
}

async function seed() {
  const now = admin.firestore.Timestamp.now();
  const batch = db.batch();
  const set = (c, id, d) => batch.set(db.collection(c).doc(id), d);

  set("institutions", INST_A, { name: "Inst A", isActive: true, status: "approved", createdAt: now });
  set("institutions", INST_B, { name: "Inst B", isActive: true, status: "approved", createdAt: now });

  set("users", SUPER, { role: "superAdmin", isActive: true });
  set("users", ADMIN_A, { role: "admin", isActive: true, institutionId: INST_A, name: "Admin A" });
  set("users", ADMIN_A2, { role: "admin", isActive: true, institutionId: INST_A, name: "Admin A2" });
  set("users", ADMIN_B, { role: "admin", isActive: true, institutionId: INST_B, name: "Admin B" });

  for (const [id, uid] of [[T_HIST, T_HIST_UID], [T_CLEAN, T_CLEAN_UID]]) {
    set("teachers", id, {
      name: `Name ${id}`, fatherName: "Father", phone: "0300", address: "Street", qualification: "MA",
      email: `${uid}@example.com`, assignedClassIds: [CLASS_1], isActive: true, authUid: uid,
      institutionId: INST_A, createdAt: now,
    });
    set("users", uid, { role: "teacher", isActive: true, teacherId: id, institutionId: INST_A, name: `Name ${id}` });
    set("teachingAssignments", `assign_${id}`, { teacherId: id, classId: CLASS_1, subjectId: SUBJECT_1, isActive: true, institutionId: INST_A, createdAt: now });
    set("teacherClassAccess", `${id}_${CLASS_1}`, { teacherId: id, classId: CLASS_1, subjectIds: [SUBJECT_1], isActive: true, institutionId: INST_A, updatedAt: now });
  }

  for (const [id, uid] of [[S_HIST, S_HIST_UID], [S_CLEAN, S_CLEAN_UID], [S_LATE, S_LATE_UID]]) {
    set("students", id, {
      name: `Name ${id}`, fatherName: "Father", phone: "0311", address: "Street", email: `${uid}@example.com`,
      classId: CLASS_1, rollNumber: "7", isActive: true, accountStatus: "active", authUid: uid,
      institutionId: INST_A, createdAt: now,
    });
    set("users", uid, { role: "student", isActive: true, studentId: id, classId: CLASS_1, institutionId: INST_A, name: `Name ${id}` });
  }

  set("attendance", "att_1", {
    studentId: S_HIST, classId: CLASS_1, teacherId: T_HIST, dateKey: "2026-12-01",
    status: "present", institutionId: INST_A, createdAt: now, updatedAt: now,
  });

  await batch.commit();

  for (const uid of [ADMIN_A, ADMIN_A2, ADMIN_B, T_HIST_UID, T_CLEAN_UID, S_HIST_UID, S_CLEAN_UID, S_LATE_UID]) {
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
  await seed();

  console.log("\n=== requestAccountDeletion ===");
  await check("Unauthenticated caller is refused", () =>
    expectHttpsError(call(requestAccountDeletion, null, { confirm: true }), "unauthenticated"));
  await check("Missing confirmation is refused", () =>
    expectHttpsError(call(requestAccountDeletion, S_HIST_UID, {}), "invalid-argument", "confirmation-required"));
  await check("Super Admin cannot use the institution request flow", () =>
    expectHttpsError(call(requestAccountDeletion, SUPER, { confirm: true }), "permission-denied"));

  await check("Student request records a pending request due in 30 days", async () => {
    const now = new Date();
    const res = await call(requestAccountDeletion, S_HIST_UID, { confirm: true }, now);
    assert(res.success && res.alreadyRequested === false, "unexpected result");
    const req = (await doc("accountDeletionRequests", S_HIST_UID)).data();
    assert(req.status === "pending", "status not pending");
    assert(req.institutionId === INST_A && req.role === "student" && req.targetId === S_HIST, "wrong request fields");
    const days = (req.dueAt.toDate().getTime() - now.getTime()) / DAY_MS;
    assert(Math.round(days) === DELETION_GRACE_DAYS, `due in ${days} days`);
  });
  await check("Student request turns sign-in off immediately", async () => {
    assert((await doc("users", S_HIST_UID)).data().isActive === false, "users doc still active");
    assert((await doc("students", S_HIST)).data().isActive === false, "profile still active");
    assert((await auth.getUser(S_HIST_UID)).disabled === true, "Auth not disabled");
    assert(!(await signIn(S_HIST_UID)), "student can still sign in");
  });
  await check("Repeating the request is idempotent", async () => {
    const res = await call(requestAccountDeletion, S_HIST_UID, { confirm: true });
    assert(res.alreadyRequested === true, "expected alreadyRequested");
  });
  await check("Admin cannot reactivate an account with a pending deletion request", () =>
    expectHttpsError(
      call(setAccountStatus, ADMIN_A, { targetType: "student", targetId: S_HIST, isActive: true }),
      "failed-precondition",
      "deletion-requested"
    ));

  await check("Teacher request also turns class access off", async () => {
    await call(requestAccountDeletion, T_HIST_UID, { confirm: true });
    assert((await doc("teacherClassAccess", `${T_HIST}_${CLASS_1}`)).data().isActive === false, "class access still on");
    assert((await doc("teachers", T_HIST)).data().isActive === false, "teacher profile still active");
    assert((await auth.getUser(T_HIST_UID)).disabled === true, "Auth not disabled");
  });

  await check("Admin with another active Admin can request deletion", async () => {
    await call(requestAccountDeletion, ADMIN_A2, { confirm: true });
    assert((await doc("users", ADMIN_A2)).data().isActive === false, "admin still active");
  });
  await check("Last active Admin of an institution is refused", () =>
    expectHttpsError(call(requestAccountDeletion, ADMIN_B, { confirm: true }), "failed-precondition", "last-admin"));
  await check("Admin A (now the only active Admin) is refused as last Admin", () =>
    expectHttpsError(call(requestAccountDeletion, ADMIN_A, { confirm: true }), "failed-precondition", "last-admin"));

  console.log("\n=== Security rules: accountDeletionRequests ===");
  await check("User can read their own request", () =>
    assertSucceeds(clientDb(S_HIST_UID).collection("accountDeletionRequests").doc(S_HIST_UID).get()));
  await check("Same-institution Admin can read a request", () =>
    assertSucceeds(clientDb(ADMIN_A).collection("accountDeletionRequests").doc(S_HIST_UID).get()));
  await check("Admin can list pending requests of their institution", () =>
    assertSucceeds(
      clientDb(ADMIN_A).collection("accountDeletionRequests")
        .where("institutionId", "==", INST_A).where("status", "==", "pending").get()
    ));
  await check("Other-institution Admin cannot read a request", () =>
    assertFails(clientDb(ADMIN_B).collection("accountDeletionRequests").doc(S_HIST_UID).get()));
  await check("Another user cannot read someone else's request", () =>
    assertFails(clientDb(S_CLEAN_UID).collection("accountDeletionRequests").doc(S_HIST_UID).get()));
  await check("Super Admin can read any request", () =>
    assertSucceeds(clientDb(SUPER).collection("accountDeletionRequests").doc(ADMIN_A2).get()));
  await check("Client cannot create a request directly", () =>
    assertFails(clientDb(S_CLEAN_UID).collection("accountDeletionRequests").doc(S_CLEAN_UID).set({
      uid: S_CLEAN_UID, institutionId: INST_A, role: "student", status: "pending",
    })));
  await check("Admin client cannot update a request directly", () =>
    assertFails(clientDb(ADMIN_A).collection("accountDeletionRequests").doc(S_HIST_UID).update({ status: "completed" })));
  await check("Admin client cannot delete a request directly", () =>
    assertFails(clientDb(ADMIN_A).collection("accountDeletionRequests").doc(S_HIST_UID).delete()));

  console.log("\n=== processAccountDeletion: authorization ===");
  await check("Teacher cannot process a request", async () => {
    await call(requestAccountDeletion, S_CLEAN_UID, { confirm: true });
    await expectHttpsError(call(processAccountDeletion, T_CLEAN_UID, { uid: S_CLEAN_UID }), "permission-denied");
  });
  await check("Other-institution Admin sees not-found", () =>
    expectHttpsError(call(processAccountDeletion, ADMIN_B, { uid: S_CLEAN_UID }), "not-found"));
  await check("Institution Admin cannot process another Admin's request", () =>
    expectHttpsError(
      call(processAccountDeletion, ADMIN_A, { uid: ADMIN_A2 }),
      "permission-denied",
      "admin-request-needs-super-admin"
    ));

  console.log("\n=== processAccountDeletion: outcomes ===");
  await check("Student with history is anonymized; history kept", async () => {
    const res = await call(processAccountDeletion, ADMIN_A, { uid: S_HIST_UID });
    assert(res.outcome === "profile-anonymized", `outcome ${res.outcome}`);
    const profile = (await doc("students", S_HIST)).data();
    assert(profile.isDeleted === true && profile.isActive === false, "not marked deleted");
    assert(profile.name === `#${S_HIST.slice(-6)}`, `name is ${profile.name}`);
    for (const field of ["phone", "address", "email", "authUid"]) {
      assert(profile[field] === undefined, `${field} still present`);
    }
    assert(profile.fatherName === "", "father name still present");
    assert(profile.classId === CLASS_1 && profile.rollNumber === "7", "class / roll number lost");
    assert(!(await doc("users", S_HIST_UID)).exists, "users doc remains");
    assert(!(await authExists(S_HIST_UID)), "Auth account remains");
    assert((await doc("attendance", "att_1")).exists, "attendance history was removed");
  });
  await check("Completed request is kept as an audit record without the name", async () => {
    const req = (await doc("accountDeletionRequests", S_HIST_UID)).data();
    assert(req.status === "completed" && req.outcome === "profile-anonymized", "wrong status");
    assert(req.completedBy === ADMIN_A, "completedBy missing");
    assert(req.name === undefined, "name still stored");
  });
  await check("An anonymized profile cannot be reactivated", () =>
    expectHttpsError(
      call(setAccountStatus, ADMIN_A, { targetType: "student", targetId: S_HIST, isActive: true }),
      "failed-precondition",
      "account-deleted"
    ));
  await check("Processing a completed request again is refused", () =>
    expectHttpsError(call(processAccountDeletion, ADMIN_A, { uid: S_HIST_UID }), "failed-precondition", "request-not-pending"));

  await check("Student without history is deleted outright", async () => {
    const res = await call(processAccountDeletion, ADMIN_A, { uid: S_CLEAN_UID });
    assert(res.outcome === "profile-deleted", `outcome ${res.outcome}`);
    assert(!(await doc("students", S_CLEAN)).exists, "profile remains");
    assert(!(await doc("users", S_CLEAN_UID)).exists, "users doc remains");
    assert(!(await authExists(S_CLEAN_UID)), "Auth account remains");
  });

  await check("Teacher with history: anonymized, assignments and access removed", async () => {
    const res = await call(processAccountDeletion, ADMIN_A, { uid: T_HIST_UID });
    assert(res.outcome === "profile-anonymized", `outcome ${res.outcome}`);
    const profile = (await doc("teachers", T_HIST)).data();
    for (const field of ["phone", "address", "email", "qualification", "authUid"]) {
      assert(profile[field] === undefined, `${field} still present`);
    }
    assert(Array.isArray(profile.assignedClassIds) && profile.assignedClassIds.length === 0, "classes kept");
    assert(!(await doc("teachingAssignments", `assign_${T_HIST}`)).exists, "assignment remains");
    assert(!(await doc("teacherClassAccess", `${T_HIST}_${CLASS_1}`)).exists, "class access remains");
    assert(!(await authExists(T_HIST_UID)), "Auth account remains");
  });

  await check("Super Admin completes an Admin's request", async () => {
    const res = await call(processAccountDeletion, SUPER, { uid: ADMIN_A2 });
    assert(res.outcome === "account-deleted", `outcome ${res.outcome}`);
    assert(!(await doc("users", ADMIN_A2)).exists, "admin users doc remains");
    assert(!(await authExists(ADMIN_A2)), "admin Auth account remains");
  });

  console.log("\n=== processOverdueAccountDeletions ===");
  await check("Teacher without history: request not yet due is left alone", async () => {
    await call(requestAccountDeletion, T_CLEAN_UID, { confirm: true });
    const res = await processOverdueAccountDeletions({ db, auth, now: new Date() });
    assert(res.completed === 0, `completed ${res.completed}`);
    assert((await doc("accountDeletionRequests", T_CLEAN_UID)).data().status === "pending", "no longer pending");
  });
  await check("Requests older than 30 days are completed automatically", async () => {
    await call(requestAccountDeletion, S_LATE_UID, { confirm: true });
    const later = new Date(Date.now() + (DELETION_GRACE_DAYS + 1) * DAY_MS);
    const res = await processOverdueAccountDeletions({ db, auth, now: later });
    assert(res.completed === 2 && res.failed === 0, `completed ${res.completed}, failed ${res.failed}`);
    for (const uid of [T_CLEAN_UID, S_LATE_UID]) {
      const req = (await doc("accountDeletionRequests", uid)).data();
      assert(req.status === "completed" && req.completedBy === "scheduler", `${uid} not completed by scheduler`);
      assert(!(await authExists(uid)), `${uid} Auth account remains`);
    }
    assert(!(await doc("teachers", T_CLEAN)).exists, "teacher without history remains");
    assert(!(await doc("students", S_LATE)).exists, "student without history remains");
  });

  console.log("\n=== Unrelated accounts ===");
  await check("Admin A and institution B are untouched", async () => {
    assert((await doc("users", ADMIN_A)).data().isActive === true, "admin A changed");
    assert((await doc("users", ADMIN_B)).data().isActive === true, "admin B changed");
    assert(await signIn(ADMIN_A), "admin A cannot sign in");
  });

  console.log(`\n=== Results: ${passed} passed, ${failed} failed ===`);
  await testEnv.cleanup();
  await admin.app().delete();
  process.exit(failed === 0 ? 0 : 1);
}

main().catch((err) => {
  console.error("Fatal test error:", err);
  process.exit(1);
});
