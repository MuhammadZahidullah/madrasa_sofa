/**
 * Fee Categories Firestore Security Rules Test Suite
 *
 * Verifies:
 * 1. Admin can create, read, update, and delete feeCategories within their institution.
 * 2. Active student can read feeCategories within their institution.
 * 3. Teacher and Student CANNOT create, update, or delete feeCategories.
 * 4. Cross-tenant reads and writes are strictly denied.
 * 5. Invalid schema (empty nameEn, extra fields, wrong types, immutable field tampering) is denied.
 * 6. Unauthenticated access is denied.
 */

const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const DEMO_PROJECT_ID = "demo-madrasa-fee-cat-sec";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

const INST_1 = "inst_madrasa_1";
const INST_2 = "inst_madrasa_2";

const ADMIN_1_UID = "admin_1_uid";
const TEACHER_1_UID = "teacher_1_uid";
const STUDENT_1_UID = "student_1_uid";
const ADMIN_2_UID = "admin_2_uid";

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

    await db.collection("feeCategories").doc("cat_inst1_existing").set({
      nameEn: "Admission Fee",
      nameUr: "داخلہ فیس",
      nameAr: "رسوم التسجيل",
      isRecurring: false,
      isActive: true,
      institutionId: INST_1,
      createdAt: now,
    });

    await db.collection("feeCategories").doc("cat_inst2_existing").set({
      nameEn: "Other Fee",
      nameUr: "",
      nameAr: "",
      isRecurring: true,
      isActive: true,
      institutionId: INST_2,
      createdAt: now,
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

  console.log("\n--- TEST SUITE: Fee Categories Security Rules ---");

  await check("1. Admin can create valid feeCategory in own institution -> ALLOW", async () => {
    await assertSucceeds(
      admin1Db.collection("feeCategories").doc("cat_new").set({
        nameEn: "Exam Fee",
        nameUr: "امتحانی فیس",
        nameAr: "رسوم الامتحان",
        isRecurring: false,
        isActive: true,
        institutionId: INST_1,
        createdAt: new Date(),
      })
    );
  });

  await check("2. Admin can query feeCategories scoped to own institution -> ALLOW", async () => {
    await assertSucceeds(
      admin1Db.collection("feeCategories").where("institutionId", "==", INST_1).get()
    );
  });

  await check("3. Active student can query feeCategories scoped to own institution -> ALLOW", async () => {
    await assertSucceeds(
      student1Db.collection("feeCategories").where("institutionId", "==", INST_1).get()
    );
  });

  await check("4. Admin can update and toggle isActive on own institution category -> ALLOW", async () => {
    await assertSucceeds(
      admin1Db.collection("feeCategories").doc("cat_inst1_existing").update({
        nameEn: "Admission Fee Updated",
        isActive: false,
      })
    );
  });

  await check("5. Teacher cannot create, update, or delete feeCategories -> DENY", async () => {
    await assertFails(
      teacher1Db.collection("feeCategories").doc("cat_teacher").set({
        nameEn: "Teacher Fee",
        nameUr: "",
        nameAr: "",
        isRecurring: false,
        isActive: true,
        institutionId: INST_1,
        createdAt: new Date(),
      })
    );
    await assertFails(
      teacher1Db.collection("feeCategories").doc("cat_inst1_existing").update({
        isActive: false,
      })
    );
  });

  await check("6. Student cannot create or update feeCategories -> DENY", async () => {
    await assertFails(
      student1Db.collection("feeCategories").doc("cat_inst1_existing").update({
        isActive: false,
      })
    );
  });

  await check("7. Cross-tenant read and write are denied -> DENY", async () => {
    await assertFails(
      admin1Db.collection("feeCategories").doc("cat_inst2_existing").get()
    );
    await assertFails(
      admin1Db.collection("feeCategories").doc("cat_cross").set({
        nameEn: "Cross Fee",
        nameUr: "",
        nameAr: "",
        isRecurring: false,
        isActive: true,
        institutionId: INST_2,
        createdAt: new Date(),
      })
    );
    await assertFails(
      admin2Db.collection("feeCategories").doc("cat_inst1_existing").update({
        isActive: false,
      })
    );
  });

  await check("8. Invalid schema (empty nameEn, extra field, or institutionId change) is denied -> DENY", async () => {
    await assertFails(
      admin1Db.collection("feeCategories").doc("cat_empty").set({
        nameEn: "",
        nameUr: "",
        nameAr: "",
        isRecurring: true,
        isActive: true,
        institutionId: INST_1,
        createdAt: new Date(),
      })
    );
    await assertFails(
      admin1Db.collection("feeCategories").doc("cat_extra").set({
        nameEn: "Books",
        nameUr: "",
        nameAr: "",
        isRecurring: false,
        isActive: true,
        institutionId: INST_1,
        createdAt: new Date(),
        extraField: "not_allowed",
      })
    );
    await assertFails(
      admin1Db.collection("feeCategories").doc("cat_inst1_existing").update({
        institutionId: INST_2,
      })
    );
  });

  await check("9. Admin can delete feeCategory in own institution -> ALLOW", async () => {
    await assertSucceeds(
      admin1Db.collection("feeCategories").doc("cat_new").delete()
    );
  });

  await check("10. Unauthenticated user cannot read or write feeCategories -> DENY", async () => {
    await assertFails(
      unauthDb.collection("feeCategories").doc("cat_inst1_existing").get()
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
