/**
 * ISOLATED Firestore Security Rules Test
 * Demo project only - NO production connection.
 * 
 * Tests the student read rule:
 *   allow read: if isAdmin() || (isActiveTeacher() && canTeacherAccessClass(resource.data.classId));
 * 
 * Teacher: Naveed  |  teacherId: V2xU2I5M2uc4VVfwSTGK  |  classId: class_1
 */

const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const DEMO_PROJECT_ID = "demo-madrasa-sofa";
//const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");
const RULES_PATH = path.resolve(__dirname, "firestore.rules");

// Synthetic test identities
const TEST_AUTH_UID = "naveed_test_uid_abc123";  // Firebase Auth UID for Naveed's user account
const TEACHER_ID = "V2xU2I5M2uc4VVfwSTGK";   // Teacher document ID in /teachers
const CLASS_ID = "class_1";
const STUDENT_DOC_ID = "uTm6W6fAJDeUx6nifBPF";
const ACCESS_DOC_ID = `${TEACHER_ID}_${CLASS_ID}`;

let testEnv;

async function setup() {
  const rulesContent = fs.readFileSync(RULES_PATH, "utf8");
  testEnv = await initializeTestEnvironment({
    projectId: DEMO_PROJECT_ID,
    firestore: {
      rules: rulesContent,
      host: "127.0.0.1",
      port: 8080,
    },
  });

  // Seed synthetic documents using admin context (bypasses rules)
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();

    // users/{testAuthUid} — the user account Naveed uses to log in
    await db.collection("users").doc(TEST_AUTH_UID).set({
      role: "teacher",
      isActive: true,
      teacherId: TEACHER_ID,
    });
    console.log(`[SEED] users/${TEST_AUTH_UID} created`);

    // teacherClassAccess/V2xU2I5M2uc4VVfwSTGK_class_1
    await db.collection("teacherClassAccess").doc(ACCESS_DOC_ID).set({
      teacherId: TEACHER_ID,
      classId: CLASS_ID,
      isActive: true,
    });
    console.log(`[SEED] teacherClassAccess/${ACCESS_DOC_ID} created`);

    // students/{STUDENT_DOC_ID}
    await db.collection("students").doc(STUDENT_DOC_ID).set({
      name: "Test Student Alpha",
      fatherName: "Test Father",
      classId: CLASS_ID,
      rollNumber: "001",
      isActive: true,
    });
    console.log(`[SEED] students/${STUDENT_DOC_ID} created`);
  });
}

async function runTests() {
  const naveedCtx = testEnv.authenticatedContext(TEST_AUTH_UID);
  const naveedDb = naveedCtx.firestore();

  let passed = 0;
  let failed = 0;

  // ─── Test A: Direct single-document GET ───────────────────────────────
  console.log("\n--- Test A: Single-doc GET /students/" + STUDENT_DOC_ID);
  try {
    await assertSucceeds(naveedDb.collection("students").doc(STUDENT_DOC_ID).get());
    console.log("[PASS] Test A: SINGLE-DOC GET succeeded");
    passed++;
  } catch (e) {
    console.error("[FAIL] Test A: SINGLE-DOC GET denied");
    console.error("       Error:", e.message);
    failed++;
  }

  // ─── Test B: Collection query where classId == class_1 ────────────────
  console.log("\n--- Test B: Collection QUERY /students where classId == " + CLASS_ID);
  try {
    await assertSucceeds(naveedDb.collection("students").where("classId", "==", CLASS_ID).get());
    console.log("[PASS] Test B: COLLECTION QUERY succeeded");
    passed++;
  } catch (e) {
    console.error("[FAIL] Test B: COLLECTION QUERY denied");
    console.error("       Error:", e.message);
    failed++;
  }

  // ─── Variant: Unauthenticated access should always fail ───────────────
  console.log("\n--- Sanity: Unauthenticated GET (must fail)");
  const unauthDb = testEnv.unauthenticatedContext().firestore();
  try {
    await assertFails(unauthDb.collection("students").doc(STUDENT_DOC_ID).get());
    console.log("[PASS] Sanity: Unauthenticated GET correctly denied");
    passed++;
  } catch (e) {
    console.error("[FAIL] Sanity: Unauthenticated GET unexpectedly succeeded");
    failed++;
  }

  console.log(`\n=== RESULTS: ${passed} passed, ${failed} failed ===`);
  return failed;
}

async function teardown() {
  if (testEnv) {
    await testEnv.cleanup();
  }
}

(async () => {
  console.log("=== Madrasa Sofa: Isolated Firestore Rules Test ===");
  console.log(`    Demo project: ${DEMO_PROJECT_ID}`);
  console.log(`    Rules file:   ${RULES_PATH}`);
  console.log(`    Auth UID:     ${TEST_AUTH_UID}`);
  console.log(`    Teacher ID:   ${TEACHER_ID}`);
  console.log(`    Access doc:   teacherClassAccess/${ACCESS_DOC_ID}\n`);

  try {
    await setup();
    const failures = await runTests();
    await teardown();
    process.exit(failures > 0 ? 1 : 0);
  } catch (err) {
    console.error("\n[FATAL] Test runner error:", err.message);
    await teardown();
    process.exit(2);
  }
})();
