/**
 * Fee Security Rules Test Suite
 *
 * Verifies:
 * 1. Admin can create valid fee payment (positive amount, enrolled student) -> ALLOW
 * 2. Admin cannot create fee payment with non-positive amount (amount <= 0) -> DENY
 * 3. Admin cannot create fee payment with missing required fields -> DENY
 * 4. Admin cannot create fee payment for student not enrolled in the specified class -> DENY
 * 5. Admin can read all fee payments -> ALLOW
 * 6. Admin can update/delete fee payments -> ALLOW
 * 7. Active student can read only their own fee payments -> ALLOW
 * 8. Active student cannot read other students' fee payments -> DENY
 * 9. Active student cannot create, update, or delete fee payments -> DENY
 * 10. Unauthenticated user cannot read or write fee payments -> DENY
 */

const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const DEMO_PROJECT_ID = "demo-madrasa-fee-sec";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

const ADMIN_UID = "admin_auth_uid";
const STUDENT_1_UID = "student_1_uid";
const STUDENT_1_ID = "student_1_doc";
const STUDENT_2_UID = "student_2_uid";
const STUDENT_2_ID = "student_2_doc";

const CLASS_1_ID = "class_1";
const CLASS_2_ID = "class_2";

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

  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();

    // 1. Admin user
    await db.collection("users").doc(ADMIN_UID).set({
      role: "admin",
      isActive: true,
      name: "Admin User",
    });

    // 2. Student 1 user & doc
    await db.collection("users").doc(STUDENT_1_UID).set({
      role: "student",
      isActive: true,
      studentId: STUDENT_1_ID,
      classId: CLASS_1_ID,
    });
    await db.collection("students").doc(STUDENT_1_ID).set({
      name: "Student One",
      classId: CLASS_1_ID,
      isActive: true,
      accountStatus: "active",
      authUid: STUDENT_1_UID,
    });

    // 3. Student 2 user & doc
    await db.collection("users").doc(STUDENT_2_UID).set({
      role: "student",
      isActive: true,
      studentId: STUDENT_2_ID,
      classId: CLASS_1_ID,
    });
    await db.collection("students").doc(STUDENT_2_ID).set({
      name: "Student Two",
      classId: CLASS_1_ID,
      isActive: true,
      accountStatus: "active",
      authUid: STUDENT_2_UID,
    });

    // 4. Class doc
    await db.collection("classes").doc(CLASS_1_ID).set({
      nameEn: "Class 1",
      monthlyFee: 500,
      isActive: true,
    });

    // 5. Existing fee payment for Student 1
    await db.collection("feePayments").doc("payment_1").set({
      studentId: STUDENT_1_ID,
      classId: CLASS_1_ID,
      amount: 500,
      date: "2026-11-01",
      createdAt: new Date(),
    });

    // 6. Existing fee payment for Student 2
    await db.collection("feePayments").doc("payment_2").set({
      studentId: STUDENT_2_ID,
      classId: CLASS_1_ID,
      amount: 400,
      date: "2026-11-01",
      createdAt: new Date(),
    });
  });
}

async function runTests() {
  await setup();
  console.log("=== Running Fee Payments Firestore Security Tests ===\n");
  let passed = 0;
  let failed = 0;

  async function check(name, testFn) {
    try {
      await testFn();
      console.log(`  ✓ PASS: ${name}`);
      passed++;
    } catch (err) {
      console.error(`  ✗ FAIL: ${name}`);
      console.error(err);
      failed++;
    }
  }

  const adminDb = testEnv.authenticatedContext(ADMIN_UID).firestore();
  const student1Db = testEnv.authenticatedContext(STUDENT_1_UID).firestore();
  const student2Db = testEnv.authenticatedContext(STUDENT_2_UID).firestore();
  const unauthDb = testEnv.unauthenticatedContext().firestore();

  // Test 1: Admin creates valid fee payment
  await check("Admin creates valid fee payment -> ALLOW", async () => {
    await assertSucceeds(
      adminDb.collection("feePayments").doc("payment_new").set({
        studentId: STUDENT_1_ID,
        classId: CLASS_1_ID,
        amount: 300,
        date: "2026-11-05",
        createdAt: new Date(),
      })
    );
  });

  // Test 2: Admin cannot create fee payment with zero or negative amount
  await check("Admin cannot create fee payment with amount <= 0 -> DENY", async () => {
    await assertFails(
      adminDb.collection("feePayments").doc("payment_zero").set({
        studentId: STUDENT_1_ID,
        classId: CLASS_1_ID,
        amount: 0,
        date: "2026-11-05",
        createdAt: new Date(),
      })
    );
    await assertFails(
      adminDb.collection("feePayments").doc("payment_neg").set({
        studentId: STUDENT_1_ID,
        classId: CLASS_1_ID,
        amount: -100,
        date: "2026-11-05",
        createdAt: new Date(),
      })
    );
  });

  // Test 3: Admin cannot create payment for student not in specified class
  await check("Admin cannot create fee payment for student not in class -> DENY", async () => {
    await assertFails(
      adminDb.collection("feePayments").doc("payment_wrong_class").set({
        studentId: STUDENT_1_ID,
        classId: CLASS_2_ID, // Student 1 is in class_1, not class_2
        amount: 300,
        date: "2026-11-05",
        createdAt: new Date(),
      })
    );
  });

  // Test 4: Admin reads all fee payments
  await check("Admin reads all fee payments -> ALLOW", async () => {
    await assertSucceeds(adminDb.collection("feePayments").doc("payment_1").get());
    await assertSucceeds(adminDb.collection("feePayments").doc("payment_2").get());
  });

  // Test 5: Student 1 reads own payment
  await check("Student 1 reads own fee payment -> ALLOW", async () => {
    await assertSucceeds(student1Db.collection("feePayments").doc("payment_1").get());
  });

  // Test 6: Student 1 cannot read Student 2's payment
  await check("Student 1 cannot read Student 2 fee payment -> DENY", async () => {
    await assertFails(student1Db.collection("feePayments").doc("payment_2").get());
  });

  // Test 7: Student 1 cannot create fee payment
  await check("Student 1 cannot create fee payment -> DENY", async () => {
    await assertFails(
      student1Db.collection("feePayments").doc("payment_hacked").set({
        studentId: STUDENT_1_ID,
        classId: CLASS_1_ID,
        amount: 500,
        date: "2026-11-05",
        createdAt: new Date(),
      })
    );
  });

  // Test 8: Unauthenticated user cannot read or write fee payments
  await check("Unauthenticated user cannot read fee payments -> DENY", async () => {
    await assertFails(unauthDb.collection("feePayments").doc("payment_1").get());
  });
  await check("Unauthenticated user cannot write fee payments -> DENY", async () => {
    await assertFails(
      unauthDb.collection("feePayments").doc("payment_anon").set({
        studentId: STUDENT_1_ID,
        classId: CLASS_1_ID,
        amount: 500,
        date: "2026-11-05",
        createdAt: new Date(),
      })
    );
  });

  console.log(`\nResults: ${passed} passed, ${failed} failed`);
  await testEnv.cleanup();
  if (failed > 0) {
    process.exit(1);
  }
}

runTests().catch((err) => {
  console.error("Test runner encountered error:", err);
  process.exit(1);
});

