const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const DEMO_PROJECT_ID = "demo-madrasa-soffa-teacher-add-student";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

const INST_ID = "inst_madrasa_1";
const ADMIN_UID = "admin_uid_1";
const TEACHER_UID = "teacher_uid_1";
const TEACHER_ID = "teacher_doc_1";
const CLASS_ID = "class_1";
const OTHER_CLASS_ID = "class_2";
const OTHER_INST_ID = "inst_other";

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

    // 1. Institution
    await db.collection("institutions").doc(INST_ID).set({
      name: "Madrasa 1",
      isActive: true,
      status: "approved",
      createdAt: new Date(),
    });

    // 2. Admin User
    await db.collection("users").doc(ADMIN_UID).set({
      role: "admin",
      isActive: true,
      institutionId: INST_ID,
    });

    // 3. Teacher User & Profile
    await db.collection("users").doc(TEACHER_UID).set({
      role: "teacher",
      isActive: true,
      institutionId: INST_ID,
      teacherId: TEACHER_ID,
    });

    await db.collection("teachers").doc(TEACHER_ID).set({
      name: "Teacher One",
      isActive: true,
      institutionId: INST_ID,
    });

    // 4. Classes
    await db.collection("classes").doc(CLASS_ID).set({
      name: "Class 1",
      institutionId: INST_ID,
      isActive: true,
    });

    await db.collection("classes").doc(OTHER_CLASS_ID).set({
      name: "Class 2",
      institutionId: INST_ID,
      isActive: true,
    });

    // 5. Teacher Class Access for CLASS_ID only
    await db.collection("teacherClassAccess").doc(`${TEACHER_ID}_${CLASS_ID}`).set({
      teacherId: TEACHER_ID,
      classId: CLASS_ID,
      isActive: true,
      institutionId: INST_ID,
    });
  });
}

async function run() {
  await setup();
  const teacherDb = testEnv.authenticatedContext(TEACHER_UID).firestore();

  console.log("\n--- TEST 1: Exact current Flutter payload (with customMonthlyFee: null) ---");
  try {
    await teacherDb.collection("students").doc("student_flutter_exact").set({
      name: "Student A",
      fatherName: "Father A",
      classId: CLASS_ID,
      rollNumber: "101",
      phone: null,
      address: null,
      isActive: true,
      createdAt: new Date(),
      accountStatus: "pending",
      customMonthlyFee: null,
      requestedByTeacherId: TEACHER_ID,
      institutionId: INST_ID,
    });
    console.log("TEST 1 SUCCEEDED");
  } catch (e) {
    console.log("TEST 1 FAILED:", e.message);
  }

  console.log("\n--- TEST 2: Payload WITHOUT customMonthlyFee ---");
  try {
    await teacherDb.collection("students").doc("student_no_custom_fee").set({
      name: "Student B",
      fatherName: "Father B",
      classId: CLASS_ID,
      rollNumber: "102",
      phone: null,
      address: null,
      isActive: true,
      createdAt: new Date(),
      accountStatus: "pending",
      requestedByTeacherId: TEACHER_ID,
      institutionId: INST_ID,
    });
    console.log("TEST 2 SUCCEEDED");
  } catch (e) {
    console.log("TEST 2 FAILED:", e.message);
  }

  console.log("\n--- TEST 3: Teacher adding to UNAUTHORIZED class (OTHER_CLASS_ID) ---");
  try {
    await teacherDb.collection("students").doc("student_unauth_class").set({
      name: "Student C",
      fatherName: "Father C",
      classId: OTHER_CLASS_ID,
      rollNumber: "103",
      isActive: true,
      createdAt: new Date(),
      accountStatus: "pending",
      requestedByTeacherId: TEACHER_ID,
      institutionId: INST_ID,
    });
    console.log("TEST 3 UNEXPECTED SUCCESS (Should Fail)");
  } catch (e) {
    console.log("TEST 3 PROPERLY FAILED (Denied):", e.message);
  }

  console.log("\n--- TEST 4: Teacher setting NON-NULL customMonthlyFee (e.g. 500) ---");
  try {
    await teacherDb.collection("students").doc("student_non_null_fee").set({
      name: "Student D",
      fatherName: "Father D",
      classId: CLASS_ID,
      rollNumber: "104",
      phone: null,
      address: null,
      isActive: true,
      createdAt: new Date(),
      accountStatus: "pending",
      customMonthlyFee: 500,
      requestedByTeacherId: TEACHER_ID,
      institutionId: INST_ID,
    });
    console.log("TEST 4 UNEXPECTED SUCCESS (Should Fail)");
  } catch (e) {
    console.log("TEST 4 PROPERLY FAILED (Denied - Fee privilege escalation prevented):", e.message);
  }

  console.log("\n--- TEST 5: Teacher attempting to UPDATE customMonthlyFee on existing student ---");
  try {
    await teacherDb.collection("students").doc("student_flutter_exact").update({
      customMonthlyFee: 1000,
    });
    console.log("TEST 5 UNEXPECTED SUCCESS (Should Fail)");
  } catch (e) {
    console.log("TEST 5 PROPERLY FAILED (Denied - Teacher cannot update fee):", e.message);
  }

  console.log("\n--- TEST 6: Teacher updating allowed field (phone) on authorized student ---");
  try {
    await teacherDb.collection("students").doc("student_flutter_exact").update({
      phone: "03001234567",
    });
    console.log("TEST 6 SUCCEEDED");
  } catch (e) {
    console.log("TEST 6 FAILED:", e.message);
  }

  await testEnv.cleanup();
  process.exit(0);
}

run().catch((err) => {
  console.error("FATAL:", err);
  process.exit(1);
});
const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const DEMO_PROJECT_ID = "demo-madrasa-soffa-teacher-add-student";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

const INST_ID = "inst_madrasa_1";
const ADMIN_UID = "admin_uid_1";
const TEACHER_UID = "teacher_uid_1";
const TEACHER_ID = "teacher_doc_1";
const CLASS_ID = "class_1";
const OTHER_CLASS_ID = "class_2";
const OTHER_INST_ID = "inst_other";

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

    // 1. Institution
    await db.collection("institutions").doc(INST_ID).set({
      name: "Madrasa 1",
      isActive: true,
      status: "approved",
      createdAt: new Date(),
    });

    // 2. Admin User
    await db.collection("users").doc(ADMIN_UID).set({
      role: "admin",
      isActive: true,
      institutionId: INST_ID,
    });

    // 3. Teacher User & Profile
    await db.collection("users").doc(TEACHER_UID).set({
      role: "teacher",
      isActive: true,
      institutionId: INST_ID,
      teacherId: TEACHER_ID,
    });

    await db.collection("teachers").doc(TEACHER_ID).set({
      name: "Teacher One",
      isActive: true,
      institutionId: INST_ID,
    });

    // 4. Classes
    await db.collection("classes").doc(CLASS_ID).set({
      name: "Class 1",
      institutionId: INST_ID,
      isActive: true,
    });

    await db.collection("classes").doc(OTHER_CLASS_ID).set({
      name: "Class 2",
      institutionId: INST_ID,
      isActive: true,
    });

    // 5. Teacher Class Access for CLASS_ID only
    await db.collection("teacherClassAccess").doc(`${TEACHER_ID}_${CLASS_ID}`).set({
      teacherId: TEACHER_ID,
      classId: CLASS_ID,
      isActive: true,
      institutionId: INST_ID,
    });
  });
}

async function run() {
  await setup();
  const teacherDb = testEnv.authenticatedContext(TEACHER_UID).firestore();

  console.log("\n--- TEST 1: Exact current Flutter payload (with customMonthlyFee: null) ---");
  try {
    await teacherDb.collection("students").doc("student_flutter_exact").set({
      name: "Student A",
      fatherName: "Father A",
      classId: CLASS_ID,
      rollNumber: "101",
      phone: null,
      address: null,
      isActive: true,
      createdAt: new Date(),
      accountStatus: "pending",
      customMonthlyFee: null,
      requestedByTeacherId: TEACHER_ID,
      institutionId: INST_ID,
    });
    console.log("TEST 1 SUCCEEDED");
  } catch (e) {
    console.log("TEST 1 FAILED:", e.message);
  }

  console.log("\n--- TEST 2: Payload WITHOUT customMonthlyFee ---");
  try {
    await teacherDb.collection("students").doc("student_no_custom_fee").set({
      name: "Student B",
      fatherName: "Father B",
      classId: CLASS_ID,
      rollNumber: "102",
      phone: null,
      address: null,
      isActive: true,
      createdAt: new Date(),
      accountStatus: "pending",
      requestedByTeacherId: TEACHER_ID,
      institutionId: INST_ID,
    });
    console.log("TEST 2 SUCCEEDED");
  } catch (e) {
    console.log("TEST 2 FAILED:", e.message);
  }

  console.log("\n--- TEST 3: Teacher adding to UNAUTHORIZED class (OTHER_CLASS_ID) ---");
  try {
    await teacherDb.collection("students").doc("student_unauth_class").set({
      name: "Student C",
      fatherName: "Father C",
      classId: OTHER_CLASS_ID,
      rollNumber: "103",
      isActive: true,
      createdAt: new Date(),
      accountStatus: "pending",
      requestedByTeacherId: TEACHER_ID,
      institutionId: INST_ID,
    });
    console.log("TEST 3 UNEXPECTED SUCCESS (Should Fail)");
  } catch (e) {
    console.log("TEST 3 PROPERLY FAILED (Denied):", e.message);
  }

  await testEnv.cleanup();
  process.exit(0);
}

run().catch((err) => {
  console.error("FATAL:", err);
  process.exit(1);
});

