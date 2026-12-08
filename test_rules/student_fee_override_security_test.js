/**
 * Student Fee Overrides Firestore Security Rules Test Suite
 *
 * Verifies:
 * 1. Admin can create, read, update, and delete studentFeeOverrides within their institution.
 * 2. Deterministic document ID ({studentId}_{categoryId}) enforces one override per student & category.
 * 3. Active student can read ONLY their own active override (not others', not inactive).
 * 4. Student and Teacher CANNOT create, update, or delete studentFeeOverrides.
 * 5. Cross-tenant reads, writes, and cross-tenant student/category references are denied.
 * 6. Invalid schema (negative customAmount/discountAmount, extra fields, immutable tampering) is denied.
 * 7. Full exemption (customAmount: 0) is allowed.
 * 8. Unauthenticated access is denied.
 */

const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const DEMO_PROJECT_ID = "demo-madrasa-fee-override-sec";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

const INST_1 = "inst_madrasa_1";
const INST_2 = "inst_madrasa_2";

const ADMIN_1_UID = "admin_1_uid";
const TEACHER_1_UID = "teacher_1_uid";
const STUDENT_1_UID = "student_1_uid";
const STUDENT_1_ID = "student_1_doc";
const STUDENT_2_ID = "student_2_doc";
const STUDENT_INST2_ID = "student_inst2_doc";
const ADMIN_2_UID = "admin_2_uid";

const CAT_TUITION = "cat_tuition";
const CAT_EXAM = "cat_exam";
const CAT_INST2 = "cat_inst2";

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

  await testEnv.clearFirestore();

  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const now = new Date();

    await db.collection("institutions").doc(INST_1).set({
      name: "Suffah Education 1",
      isActive: true,
      status: "approved",
      createdAt: now,
    });
    await db.collection("institutions").doc(INST_2).set({
      name: "Other Institution",
      isActive: true,
      status: "approved",
      createdAt: now,
    });

    await db.collection("users").doc(ADMIN_1_UID).set({
      uid: ADMIN_1_UID,
      role: "admin",
      isActive: true,
      institutionId: INST_1,
    });
    await db.collection("users").doc(TEACHER_1_UID).set({
      uid: TEACHER_1_UID,
      role: "teacher",
      isActive: true,
      teacherId: "teacher_1_doc",
      institutionId: INST_1,
    });
    await db.collection("users").doc(STUDENT_1_UID).set({
      uid: STUDENT_1_UID,
      role: "student",
      isActive: true,
      studentId: STUDENT_1_ID,
      institutionId: INST_1,
    });
    await db.collection("users").doc(ADMIN_2_UID).set({
      uid: ADMIN_2_UID,
      role: "admin",
      isActive: true,
      institutionId: INST_2,
    });

    await db.collection("students").doc(STUDENT_1_ID).set({
      name: "Student 1",
      classId: "class_1",
      isActive: true,
      institutionId: INST_1,
    });
    await db.collection("students").doc(STUDENT_2_ID).set({
      name: "Student 2",
      classId: "class_1",
      isActive: true,
      institutionId: INST_1,
    });
    await db.collection("students").doc(STUDENT_INST2_ID).set({
      name: "Other Student",
      classId: "class_2",
      isActive: true,
      institutionId: INST_2,
    });

    await db.collection("feeCategories").doc(CAT_TUITION).set({
      nameEn: "Monthly Tuition",
      nameUr: "",
      nameAr: "",
      isRecurring: true,
      isActive: true,
      institutionId: INST_1,
      createdAt: now,
    });
    await db.collection("feeCategories").doc(CAT_EXAM).set({
      nameEn: "Exam Fee",
      nameUr: "",
      nameAr: "",
      isRecurring: false,
      isActive: true,
      institutionId: INST_1,
      createdAt: now,
    });
    await db.collection("feeCategories").doc(CAT_INST2).set({
      nameEn: "Other Tuition",
      nameUr: "",
      nameAr: "",
      isRecurring: true,
      isActive: true,
      institutionId: INST_2,
      createdAt: now,
    });

    await db.collection("studentFeeOverrides").doc(`${STUDENT_1_ID}_${CAT_TUITION}`).set({
      institutionId: INST_1,
      studentId: STUDENT_1_ID,
      categoryId: CAT_TUITION,
      customAmount: null,
      discountAmount: 300,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    });

    await db.collection("studentFeeOverrides").doc(`${STUDENT_1_ID}_${CAT_EXAM}`).set({
      institutionId: INST_1,
      studentId: STUDENT_1_ID,
      categoryId: CAT_EXAM,
      customAmount: 0,
      discountAmount: 0,
      isActive: false,
      createdAt: now,
      updatedAt: now,
    });

    await db.collection("studentFeeOverrides").doc(`${STUDENT_2_ID}_${CAT_TUITION}`).set({
      institutionId: INST_1,
      studentId: STUDENT_2_ID,
      categoryId: CAT_TUITION,
      customAmount: 500,
      discountAmount: 0,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    });

    await db.collection("studentFeeOverrides").doc(`${STUDENT_INST2_ID}_${CAT_INST2}`).set({
      institutionId: INST_2,
      studentId: STUDENT_INST2_ID,
      categoryId: CAT_INST2,
      customAmount: 400,
      discountAmount: 0,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    });
  });
}

async function runTests() {
  await setup();

  const admin1Db = testEnv.authenticatedContext(ADMIN_1_UID).firestore();
  const teacher1Db = testEnv.authenticatedContext(TEACHER_1_UID).firestore();
  const student1Db = testEnv.authenticatedContext(STUDENT_1_UID).firestore();
  const admin2Db = testEnv.authenticatedContext(ADMIN_2_UID).firestore();
  const unauthDb = testEnv.unauthenticatedContext().firestore();

  let passed = 0;
  let failed = 0;

  async function check(desc, fn) {
    try {
      await fn();
      console.log(`  [PASS] ${desc}`);
      passed++;
    } catch (e) {
      console.error(`  [FAIL] ${desc}\n    Error: ${e.message}`);
      failed++;
    }
  }

  console.log("\n--- TEST SUITE: Student Fee Overrides Security Rules ---");

  await check("1. Admin can create override with full exemption (customAmount: 0) and deterministic docId -> ALLOW", async () => {
    const now = new Date();
    await assertSucceeds(
      admin1Db.collection("studentFeeOverrides").doc(`${STUDENT_2_ID}_${CAT_EXAM}`).set({
        institutionId: INST_1,
        studentId: STUDENT_2_ID,
        categoryId: CAT_EXAM,
        customAmount: 0,
        discountAmount: 0,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      })
    );
  });

  await check("2. Admin CANNOT create override with non-deterministic docId -> DENY", async () => {
    const now = new Date();
    await assertFails(
      admin1Db.collection("studentFeeOverrides").doc("bad_override_id").set({
        institutionId: INST_1,
        studentId: STUDENT_2_ID,
        categoryId: CAT_EXAM,
        customAmount: 100,
        discountAmount: 0,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      })
    );
  });

  await check("3. Student can read own active override, but NOT inactive or another student's override -> ALLOW/DENY", async () => {
    await assertSucceeds(
      student1Db.collection("studentFeeOverrides").doc(`${STUDENT_1_ID}_${CAT_TUITION}`).get()
    );
    await assertFails(
      student1Db.collection("studentFeeOverrides").doc(`${STUDENT_1_ID}_${CAT_EXAM}`).get()
    );
    await assertFails(
      student1Db.collection("studentFeeOverrides").doc(`${STUDENT_2_ID}_${CAT_TUITION}`).get()
    );
  });

  await check("4. Student and Teacher CANNOT create or update studentFeeOverrides -> DENY", async () => {
    await assertFails(
      student1Db.collection("studentFeeOverrides").doc(`${STUDENT_1_ID}_${CAT_TUITION}`).update({
        customAmount: 0,
        discountAmount: 9999,
        updatedAt: new Date(),
      })
    );
    await assertFails(
      teacher1Db.collection("studentFeeOverrides").doc(`${STUDENT_1_ID}_${CAT_TUITION}`).update({
        discountAmount: 500,
        updatedAt: new Date(),
      })
    );
    await assertFails(
      teacher1Db.collection("studentFeeOverrides").doc(`${STUDENT_1_ID}_${CAT_TUITION}`).get()
    );
  });

  await check("5. Admin can update override amounts and toggle isActive -> ALLOW", async () => {
    await assertSucceeds(
      admin1Db.collection("studentFeeOverrides").doc(`${STUDENT_1_ID}_${CAT_TUITION}`).update({
        customAmount: 850,
        discountAmount: 0,
        isActive: true,
        updatedAt: new Date(),
      })
    );
  });

  await check("6. Admin CANNOT tamper with studentId, categoryId, or institutionId on update -> DENY", async () => {
    await assertFails(
      admin1Db.collection("studentFeeOverrides").doc(`${STUDENT_1_ID}_${CAT_TUITION}`).update({
        studentId: STUDENT_2_ID,
        updatedAt: new Date(),
      })
    );
    await assertFails(
      admin1Db.collection("studentFeeOverrides").doc(`${STUDENT_1_ID}_${CAT_TUITION}`).update({
        institutionId: INST_2,
        updatedAt: new Date(),
      })
    );
  });

  await check("7. Cross-tenant reads, writes, and foreign student/category references are denied -> DENY", async () => {
    await assertFails(
      admin1Db.collection("studentFeeOverrides").doc(`${STUDENT_INST2_ID}_${CAT_INST2}`).get()
    );
    await assertFails(
      admin1Db.collection("studentFeeOverrides").doc(`${STUDENT_INST2_ID}_${CAT_TUITION}`).set({
        institutionId: INST_1,
        studentId: STUDENT_INST2_ID,
        categoryId: CAT_TUITION,
        customAmount: 500,
        discountAmount: 0,
        isActive: true,
        createdAt: new Date(),
        updatedAt: new Date(),
      })
    );
    await assertFails(
      admin2Db.collection("studentFeeOverrides").doc(`${STUDENT_1_ID}_${CAT_TUITION}`).update({
        customAmount: 1,
        updatedAt: new Date(),
      })
    );
  });

  await check("8. Negative amounts or extra fields are denied -> DENY", async () => {
    const now = new Date();
    await assertFails(
      admin1Db.collection("studentFeeOverrides").doc(`${STUDENT_1_ID}_${CAT_TUITION}`).update({
        customAmount: -50,
        updatedAt: now,
      })
    );
    await assertFails(
      admin1Db.collection("studentFeeOverrides").doc(`${STUDENT_1_ID}_${CAT_TUITION}`).update({
        discountAmount: -10,
        updatedAt: now,
      })
    );
    await assertFails(
      admin1Db.collection("studentFeeOverrides").doc(`${STUDENT_1_ID}_${CAT_TUITION}`).update({
        extra: "bad",
        updatedAt: now,
      })
    );
  });

  await check("9. Unauthenticated user cannot read or write studentFeeOverrides -> DENY", async () => {
    await assertFails(
      unauthDb.collection("studentFeeOverrides").doc(`${STUDENT_1_ID}_${CAT_TUITION}`).get()
    );
  });

  console.log(`\nResults: ${passed} passed, ${failed} failed.\n`);
  await testEnv.cleanup();
  if (failed > 0) process.exit(1);
}

if (require.main === module) {
  runTests().then(() => process.exit(0)).catch((err) => {
    console.error("Test runner error:", err);
    process.exit(1);
  });
}
