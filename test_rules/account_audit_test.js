/**
 * Emulator test for scripts/audit_account_lifecycle.js (read-only audit).
 *
 * Seeds every state the old deletion/status flows could leave behind, plus
 * healthy accounts, then verifies that:
 *  - each problem is reported with the right code and severity,
 *  - healthy accounts produce no findings,
 *  - the institution filter and email masking work,
 *  - the read-only guard blocks every write, and
 *  - no Firestore document or Auth account changed during the audit.
 *
 * Run (demo project only, no production connection):
 *   npx firebase emulators:exec --only firestore,auth \
 *     --project demo-account-audit --config test_rules/firebase.json \
 *     "node test_rules/account_audit_test.js"
 */

const admin = require("firebase-admin");
const { runAudit, enableReadOnlyGuard } = require("../scripts/audit_account_lifecycle");

const PROJECT_ID = "demo-account-audit";

if (!process.env.FIRESTORE_EMULATOR_HOST || !process.env.FIREBASE_AUTH_EMULATOR_HOST) {
  console.error("Run through `firebase emulators:exec --only firestore,auth`.");
  process.exit(2);
}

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

const A = "inst_a";
const B = "inst_b";

async function seed(db, auth) {
  const now = admin.firestore.Timestamp.now();
  const batch = db.batch();
  const set = (c, id, d) => batch.set(db.collection(c).doc(id), d);

  set("institutions", A, { name: "A", isActive: true });
  set("institutions", B, { name: "B", isActive: true });

  // Healthy accounts (must produce no findings)
  set("users", "uid_admin", { role: "admin", isActive: true, institutionId: A, email: "admin@a.test" });
  set("teachers", "t_ok", { name: "OK", isActive: true, authUid: "uid_t_ok", institutionId: A, createdAt: now });
  set("users", "uid_t_ok", { role: "teacher", isActive: true, teacherId: "t_ok", institutionId: A, email: "ok.teacher@a.test" });
  set("teacherClassAccess", "t_ok_class_1", { teacherId: "t_ok", classId: "class_1", isActive: true, institutionId: A });
  set("teachingAssignments", "as_ok", { teacherId: "t_ok", classId: "class_1", subjectId: "s1", institutionId: A });
  set("students", "s_ok", { name: "OK", isActive: true, authUid: "uid_s_ok", classId: "class_1", institutionId: A, createdAt: now });
  set("users", "uid_s_ok", { role: "student", isActive: true, studentId: "s_ok", institutionId: A, email: "ok.student@a.test" });

  // 1. Teacher deleted with the old flow: login, access, assignment and history left
  set("users", "uid_t_deleted", { role: "teacher", isActive: true, teacherId: "t_deleted", institutionId: A, email: "deleted.teacher@a.test" });
  set("teacherClassAccess", "t_deleted_class_1", { teacherId: "t_deleted", classId: "class_1", isActive: true, institutionId: A });
  set("teachingAssignments", "as_deleted", { teacherId: "t_deleted", classId: "class_1", subjectId: "s1", institutionId: A });
  set("attendance", "att_by_deleted", { studentId: "s_ok", teacherId: "t_deleted", classId: "class_1", institutionId: A, dateKey: "2026-11-01", status: "present" });

  // 2. Student deleted with the old flow, with fee history
  set("users", "uid_s_deleted", { role: "student", isActive: true, studentId: "s_deleted", institutionId: A, email: "deleted.student@a.test" });
  set("feePayments", "fee_deleted", { studentId: "s_deleted", classId: "class_1", amount: 500, institutionId: A });

  // 3. Teacher switched to inactive with the old flow (login and access left on)
  set("teachers", "t_toggled", { name: "Toggled", isActive: false, authUid: "uid_t_toggled", institutionId: A, createdAt: now });
  set("users", "uid_t_toggled", { role: "teacher", isActive: true, teacherId: "t_toggled", institutionId: A });
  set("teacherClassAccess", "t_toggled_class_1", { teacherId: "t_toggled", classId: "class_1", isActive: true, institutionId: A });

  // 4. Inactive student whose Auth login is still enabled
  set("students", "s_inactive", { name: "Inactive", isActive: false, authUid: "uid_s_inactive", classId: "class_1", institutionId: A, createdAt: now });
  set("users", "uid_s_inactive", { role: "student", isActive: false, studentId: "s_inactive", institutionId: A });

  // 6. Tenant mismatch
  set("teachers", "t_mismatch", { name: "Mismatch", isActive: true, authUid: "uid_t_mismatch", institutionId: A, createdAt: now });
  set("users", "uid_t_mismatch", { role: "teacher", isActive: true, teacherId: "t_mismatch", institutionId: B });

  // 7. Profile active but login inactive
  set("students", "s_login_off", { name: "LoginOff", isActive: true, authUid: "uid_s_login_off", classId: "class_1", institutionId: A, createdAt: now });
  set("users", "uid_s_login_off", { role: "student", isActive: false, studentId: "s_login_off", institutionId: A });

  // 8. Profile authUid points to nothing
  set("students", "s_broken_link", { name: "Broken", isActive: true, authUid: "uid_missing", classId: "class_1", institutionId: A, createdAt: now });

  // 9. Deleted profile already cleaned up (inactive users record, login disabled)
  set("users", "uid_s_cleaned", { role: "student", isActive: false, studentId: "s_cleaned", institutionId: A });

  // 10. Institution B: deleted teacher with active login
  set("users", "uid_b_deleted", { role: "teacher", isActive: true, teacherId: "t_b_deleted", institutionId: B, email: "b@b.test" });

  // 11. Legacy student without institutionId
  set("students", "s_legacy", { name: "Legacy", isActive: true, classId: "class_1", createdAt: now });

  await batch.commit();

  const create = (uid, disabled = false) =>
    auth.createUser({ uid, email: `${uid}@example.com`, password: "secret123", disabled });
  await create("uid_admin");
  await create("uid_t_ok");
  await create("uid_s_ok");
  await create("uid_t_deleted");
  await create("uid_s_deleted");
  await create("uid_t_toggled");
  await create("uid_s_inactive"); // enabled on purpose (finding 4)
  await create("uid_ghost"); // 5. Auth login without users record
  await create("uid_t_mismatch");
  await create("uid_s_login_off", true);
  await create("uid_s_cleaned", true);
  await create("uid_b_deleted");
}

async function snapshotState(db, auth) {
  const collections = await db.listCollections();
  const state = {};
  for (const c of collections) {
    const snap = await c.get();
    for (const d of snap.docs) {
      state[`${c.id}/${d.id}`] = JSON.stringify(d.data());
    }
  }
  const users = await auth.listUsers();
  for (const u of users.users) {
    state[`auth/${u.uid}`] = JSON.stringify({ disabled: u.disabled, tokensValidAfterTime: u.tokensValidAfterTime });
  }
  return state;
}

function find(report, code, predicate = () => true) {
  return report.findings.filter((f) => f.code === code && predicate(f));
}

async function main() {
  admin.initializeApp({ projectId: PROJECT_ID });
  const db = admin.firestore();
  const auth = admin.auth();

  // Clean state from earlier runs, then seed.
  const existing = await auth.listUsers();
  if (existing.users.length) await auth.deleteUsers(existing.users.map((u) => u.uid));
  for (const c of await db.listCollections()) {
    const snap = await c.get();
    const b = db.batch();
    snap.docs.forEach((d) => b.delete(d.ref));
    if (!snap.empty) await b.commit();
  }
  await seed(db, auth);

  const before = await snapshotState(db, auth);

  // From here on, every write is blocked.
  enableReadOnlyGuard(db, auth);

  const report = await runAudit({ db, auth });
  const scoped = await runAudit({ db, auth, institutionId: B });
  const withEmails = await runAudit({ db, auth, showEmails: true });

  console.log("\n=== Findings ===");
  await check("Deleted teacher with an active login is HIGH", () => {
    const f = find(report, "ORPHAN_USER_ACTIVE", (x) => x.uid === "uid_t_deleted");
    assert(f.length === 1 && f[0].severity === "HIGH" && f[0].authState === "enabled", JSON.stringify(f));
    assert(f[0].history.attendance === 1, "attendance history not counted");
  });
  await check("Deleted student with an active login is HIGH and fee history is counted", () => {
    const f = find(report, "ORPHAN_USER_ACTIVE", (x) => x.uid === "uid_s_deleted");
    assert(f.length === 1 && f[0].history.feePayments === 1, JSON.stringify(f));
  });
  await check("Active class access of a deleted teacher is HIGH", () =>
    assert(find(report, "ORPHAN_CLASS_ACCESS_ACTIVE", (x) => x.accessId === "t_deleted_class_1" && x.teacherProfile === "missing").length === 1, "not reported"));
  await check("Active class access of an inactive teacher is HIGH", () =>
    assert(find(report, "ORPHAN_CLASS_ACCESS_ACTIVE", (x) => x.accessId === "t_toggled_class_1" && x.teacherProfile === "inactive").length === 1, "not reported"));
  await check("Inactive profile with an active login is HIGH", () =>
    assert(find(report, "STATUS_MISMATCH_LOGIN_ACTIVE", (x) => x.profileId === "t_toggled").length === 1, "not reported"));
  await check("Inactive account with an enabled Auth login is MEDIUM", () =>
    assert(find(report, "AUTH_ENABLED_FOR_INACTIVE_USER", (x) => x.uid === "uid_s_inactive" && x.severity === "MEDIUM").length === 1, "not reported"));
  await check("Auth login without a users record is MEDIUM", () =>
    assert(find(report, "AUTH_WITHOUT_USER_DOC", (x) => x.uid === "uid_ghost").length === 1, "not reported"));
  await check("Institution mismatch is MEDIUM", () =>
    assert(find(report, "TENANT_MISMATCH", (x) => x.uid === "uid_t_mismatch").length === 1, "not reported"));
  await check("Assignment of a deleted teacher is MEDIUM", () =>
    assert(find(report, "ORPHAN_ASSIGNMENT", (x) => x.assignmentId === "as_deleted").length === 1, "not reported"));
  await check("Active profile with an inactive login is LOW", () =>
    assert(find(report, "PROFILE_ACTIVE_LOGIN_INACTIVE", (x) => x.profileId === "s_login_off").length === 1, "not reported"));
  await check("Broken profile login link is LOW", () =>
    assert(find(report, "PROFILE_LOGIN_LINK_BROKEN", (x) => x.profileId === "s_broken_link" && x.usersRecordMissing && x.authAccountMissing).length === 1, "not reported"));
  await check("Already cleaned-up deleted profile is LOW only", () => {
    assert(find(report, "ORPHAN_USER_INACTIVE", (x) => x.uid === "uid_s_cleaned").length === 1, "not reported");
    assert(find(report, "AUTH_ENABLED_FOR_INACTIVE_USER", (x) => x.uid === "uid_s_cleaned").length === 0, "wrongly flagged");
  });
  await check("History of deleted profiles is INFO", () =>
    assert(find(report, "HISTORY_WITHOUT_PROFILE").length === 2, `found ${find(report, "HISTORY_WITHOUT_PROFILE").length}`));
  await check("Legacy record without institutionId is INFO", () =>
    assert(find(report, "MISSING_INSTITUTION_ID", (x) => x.profileId === "s_legacy").length === 1, "not reported"));
  await check("Healthy accounts and admins produce no findings", () => {
    const healthy = new Set(["uid_admin", "uid_t_ok", "uid_s_ok", "t_ok", "s_ok", "t_ok_class_1", "as_ok"]);
    const hits = report.findings.filter((f) => [f.uid, f.profileId, f.accessId, f.assignmentId].some((v) => healthy.has(v)));
    assert(hits.length === 0, JSON.stringify(hits));
  });
  await check("Findings are sorted by severity (HIGH first)", () =>
    assert(report.findings[0].severity === "HIGH" && report.findings[report.findings.length - 1].severity === "INFO", "wrong order"));

  console.log("\n=== Scope and privacy ===");
  await check("Institution filter returns only that institution's accounts", () => {
    const ids = scoped.findings.map((f) => f.uid || f.accessId || f.profileId || f.assignmentId);
    assert(ids.includes("uid_b_deleted"), "institution B finding missing");
    assert(ids.includes("uid_t_mismatch"), "mismatch user of institution B missing");
    assert(!ids.includes("uid_t_deleted") && !ids.includes("uid_ghost"), `leaked: ${ids}`);
  });
  await check("Emails are masked by default", () => {
    const f = find(report, "ORPHAN_USER_ACTIVE", (x) => x.uid === "uid_t_deleted")[0];
    assert(f.email === "d***@a.test", `got ${f.email}`);
  });
  await check("--show-emails returns full emails", () => {
    const f = find(withEmails, "ORPHAN_USER_ACTIVE", (x) => x.uid === "uid_t_deleted")[0];
    assert(f.email === "deleted.teacher@a.test", `got ${f.email}`);
  });

  console.log("\n=== Read-only guarantees ===");
  const blocked = async (label, fn) =>
    check(`${label} is blocked`, async () => {
      let threw = false;
      try {
        await fn();
      } catch (e) {
        threw = /Read-only audit/.test(e.message);
      }
      assert(threw, "write was not blocked");
    });
  await blocked("DocumentReference.set", () => db.collection("users").doc("x").set({ a: 1 }));
  await blocked("DocumentReference.update", () => db.collection("users").doc("uid_t_deleted").update({ isActive: false }));
  await blocked("DocumentReference.delete", () => db.collection("users").doc("uid_t_deleted").delete());
  await blocked("CollectionReference.add", () => db.collection("users").add({ a: 1 }));
  await blocked("Firestore.batch", () => db.batch());
  await blocked("Firestore.runTransaction", () => db.runTransaction(async () => {}));
  await blocked("Auth.updateUser", () => auth.updateUser("uid_t_deleted", { disabled: true }));
  await blocked("Auth.deleteUser", () => auth.deleteUser("uid_t_deleted"));
  await blocked("Auth.revokeRefreshTokens", () => auth.revokeRefreshTokens("uid_t_deleted"));

  await check("No Firestore document or Auth account changed during the audit", async () => {
    const after = await snapshotState(db, auth);
    const keys = new Set([...Object.keys(before), ...Object.keys(after)]);
    const changed = [...keys].filter((k) => before[k] !== after[k]);
    assert(changed.length === 0, `changed: ${changed.join(", ")}`);
  });

  console.log("\nSummary:", JSON.stringify(report.summary.bySeverity), JSON.stringify(report.summary.byCode));
  console.log(`\n=== Results: ${passed} passed, ${failed} failed ===`);
  process.exit(failed === 0 ? 0 : 1);
}

main().catch((err) => {
  console.error("Fatal test error:", err);
  process.exit(1);
});
