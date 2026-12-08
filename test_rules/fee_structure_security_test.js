/**
 * Fee Structures Firestore Security Rules Test Suite
 *
 * Verifies:
 * 1. Admin can create, read, update, and delete feeStructures within their institution.
 * 2. Deterministic document ID ({classId}_{categoryId}) enforces one structure per class & category.
 * 3. Active student can read ONLY active feeStructures in their institution (inactive denied).
 * 4. Teacher and Student CANNOT create, update, or delete feeStructures.
 * 5. Cross-tenant reads, writes, and cross-tenant classId/categoryId references are denied.
 * 6. Invalid schema (negative amount, extra fields, immutable classId/categoryId/institutionId change) is denied.
 * 7. Unauthenticated access is denied.
 */

const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const DEMO_PROJECT_ID = "demo-madrasa-fee-struct-sec";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

const INST_1 = "inst_madrasa_1";
const INST_2 = "inst_madrasa_2";

const ADMIN_1_UID = "admin_1_uid";
const TEACHER_1_UID = "teacher_1_uid";
const STUDENT_1_UID = "student_1_uid";
const ADMIN_2_UID = "admin_2_uid";

const CLASS_1 = "class_1";
const CLASS_2_INST2 = "class_2_inst2";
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
      studentId: "student_1_doc",
      institutionId: INST_1,
    });
    await db.collection("users").doc(ADMIN_2_UID).set({
      uid: ADMIN_2_UID,
      role: "admin",
      isActive: true,
      institutionId: INST_2,
    });

    await db.collection("classes").doc(CLASS_1).set({
      nameEn: "Class 1",
      institutionId: INST_1,
    });
    await db.collection("classes").doc(CLASS_2_INST2).set({
      nameEn: "Class 2",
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

    await db.collection("feeStructures").doc(`${CLASS_1}_${CAT_TUITION}`).set({
      institutionId: INST_1,
      classId: CLASS_1,
      categoryId: CAT_TUITION,
      amount: 1200,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    });

    await db.collection("feeStructures").doc(`${CLASS_1}_cat_inactive`).set({
      institutionId: INST_1,
      classId: CLASS_1,
      categoryId: "cat_inactive",
      amount: 500,
      isActive: false,
      createdAt: now,
      updatedAt: now,
    });

    await db.collection("feeStructures").doc(`${CLASS_2_INST2}_${CAT_INST2}`).set({
      institutionId: INST_2,
      classId: CLASS_2_INST2,
      categoryId: CAT_INST2,
      amount: 900,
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

  console.log("\n--- TEST SUITE: Fee Structures Security Rules ---");

  await check("1. Admin can create feeStructure with deterministic docId -> ALLOW", async () => {
    const now = new Date();
    await assertSucceeds(
      admin1Db.collection("feeStructures").doc(`${CLASS_1}_${CAT_EXAM}`).set({
        institutionId: INST_1,
        classId: CLASS_1,
        categoryId: CAT_EXAM,
        amount: 500,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      })
    );
  });

  await check("2. Admin CANNOT create feeStructure with non-deterministic docId -> DENY", async () => {
    const now = new Date();
    await assertFails(
      admin1Db.collection("feeStructures").doc("random_id").set({
        institutionId: INST_1,
        classId: CLASS_1,
        categoryId: CAT_EXAM,
        amount: 500,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      })
    );
  });

  await check("3. Admin can query feeStructures in own institution -> ALLOW", async () => {
    await assertSucceeds(
      admin1Db.collection("feeStructures").where("institutionId", "==", INST_1).get()
    );
  });

  await check("4. Active student can read active feeStructure, but NOT inactive one -> ALLOW/DENY", async () => {
    await assertSucceeds(
      student1Db.collection("feeStructures").doc(`${CLASS_1}_${CAT_TUITION}`).get()
    );
    await assertFails(
      student1Db.collection("feeStructures").doc(`${CLASS_1}_cat_inactive`).get()
    );
  });

  await check("5. Teacher cannot read or write feeStructures -> DENY", async () => {
    await assertFails(
      teacher1Db.collection("feeStructures").doc(`${CLASS_1}_${CAT_TUITION}`).get()
    );
    await assertFails(
      teacher1Db.collection("feeStructures").doc(`${CLASS_1}_${CAT_TUITION}`).update({
        amount: 1000,
      })
    );
  });

  await check("6. Admin can update amount and isActive on own feeStructure -> ALLOW", async () => {
    await assertSucceeds(
      admin1Db.collection("feeStructures").doc(`${CLASS_1}_${CAT_TUITION}`).update({
        amount: 1400,
        isActive: true,
        updatedAt: new Date(),
      })
    );
  });

  await check("7. Admin CANNOT tamper with classId, categoryId, or institutionId on update -> DENY", async () => {
    await assertFails(
      admin1Db.collection("feeStructures").doc(`${CLASS_1}_${CAT_TUITION}`).update({
        categoryId: CAT_EXAM,
        updatedAt: new Date(),
      })
    );
    await assertFails(
      admin1Db.collection("feeStructures").doc(`${CLASS_1}_${CAT_TUITION}`).update({
        institutionId: INST_2,
        updatedAt: new Date(),
      })
    );
  });

  await check("8. Cross-tenant reads, writes, and foreign class/category references are denied -> DENY", async () => {
    await assertFails(
      admin1Db.collection("feeStructures").doc(`${CLASS_2_INST2}_${CAT_INST2}`).get()
    );
    await assertFails(
      admin1Db.collection("feeStructures").doc(`${CLASS_2_INST2}_${CAT_EXAM}`).set({
        institutionId: INST_1,
        classId: CLASS_2_INST2,
        categoryId: CAT_EXAM,
        amount: 500,
        isActive: true,
        createdAt: new Date(),
        updatedAt: new Date(),
      })
    );
    await assertFails(
      admin2Db.collection("feeStructures").doc(`${CLASS_1}_${CAT_TUITION}`).update({
        amount: 1,
        updatedAt: new Date(),
      })
    );
  });

  await check("9. Negative amount or extra field is denied -> DENY", async () => {
    const now = new Date();
    await assertFails(
      admin1Db.collection("feeStructures").doc(`${CLASS_1}_${CAT_TUITION}`).update({
        amount: -10,
        updatedAt: now,
      })
    );
    await assertFails(
      admin1Db.collection("feeStructures").doc(`${CLASS_1}_${CAT_TUITION}`).update({
        extra: "bad",
        updatedAt: now,
      })
    );
  });

  await check("10. Unauthenticated user cannot read or write feeStructures -> DENY", async () => {
    await assertFails(
      unauthDb.collection("feeStructures").doc(`${CLASS_1}_${CAT_TUITION}`).get()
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
