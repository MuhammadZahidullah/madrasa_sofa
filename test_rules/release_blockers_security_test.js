/**
 * Firebase Firestore Security Rules Test Suite:
 * Release Blockers Security Verification (Attendance Temporal Rules & Cross-Tenant Non-Leakage)
 *
 * Verifies:
 * 1. Probing non-existent or cross-tenant attendance records is denied without leaking existence.
 * 2. Probing non-existent or cross-tenant marks records is denied without leaking existence.
 * 3. Teacher cannot create attendance with future createdAt (> request.time + 5m).
 * 4. Teacher cannot create attendance with invalid dateKey format (must match YYYY-MM-DD).
 * 5. Teacher can create attendance created recently (offline sync within 7 days).
 * 6. Teacher cannot create attendance with offline createdAt older than 7 days.
 * 7. Teacher can update recent attendance (<= 3 days).
 * 8. Teacher CANNOT update historical attendance (> 3 days).
 * 9. Teacher CANNOT modify createdAt or dateKey on attendance update.
 * 10. Admin CAN update historical attendance of any age (Admin correction workflow).
 */

const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const DEMO_PROJECT_ID = "demo-madrasa-release-blockers-sec";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

const INST_ID_1 = "inst_madrasa_1";
const INST_ID_2 = "inst_madrasa_2";

const ADMIN_UID = "admin_auth_uid";
const TEACHER_UID = "teacher_auth_uid";
const TEACHER_DOC_ID = "teacher_doc_1";
const STUDENT_UID = "student_auth_uid";
const STUDENT_DOC_ID = "student_doc_1";

const OTHER_TENANT_USER_UID = "other_user_auth_uid";

const CLASS_1_ID = "class_1";
const SUBJECT_1_ID = "subject_1";
const EXAM_1_ID = "exam_1";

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

  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();

    // 1. Institutions
    await db.collection("institutions").doc(INST_ID_1).set({
      name: "Suffah Education 1",
      isActive: true,
      status: "approved",
      createdAt: new Date(),
    });
    await db.collection("institutions").doc(INST_ID_2).set({
      name: "Other Institution",
      isActive: true,
      status: "approved",
      createdAt: new Date(),
    });

    // 2. Users
    await db.collection("users").doc(ADMIN_UID).set({
      uid: ADMIN_UID,
      name: "Admin Mohtamim",
      role: "admin",
      isActive: true,
      institutionId: INST_ID_1,
    });
    await db.collection("users").doc(TEACHER_UID).set({
      uid: TEACHER_UID,
      name: "Ustad Teacher",
      role: "teacher",
      isActive: true,
      teacherId: TEACHER_DOC_ID,
      institutionId: INST_ID_1,
    });
    await db.collection("users").doc(STUDENT_UID).set({
      uid: STUDENT_UID,
      name: "Talib Student",
      role: "student",
      isActive: true,
      studentId: STUDENT_DOC_ID,
      institutionId: INST_ID_1,
    });
    await db.collection("users").doc(OTHER_TENANT_USER_UID).set({
      uid: OTHER_TENANT_USER_UID,
      name: "Other Student",
      role: "student",
      isActive: true,
      studentId: "other_student_doc",
      institutionId: INST_ID_2,
    });

    // 3. Class & Enrollment
    await db.collection("classes").doc(CLASS_1_ID).set({
      name: "Class 1",
      institutionId: INST_ID_1,
    });
    await db.collection("students").doc(STUDENT_DOC_ID).set({
      name: "Talib Student",
      fatherName: "Father",
      classId: CLASS_1_ID,
      rollNumber: "101",
      isActive: true,
      accountStatus: "active",
      institutionId: INST_ID_1,
    });
    await db.collection("teacherClassAccess").doc(`${TEACHER_DOC_ID}_${CLASS_1_ID}`).set({
      teacherId: TEACHER_DOC_ID,
      classId: CLASS_1_ID,
      subjectIds: [SUBJECT_1_ID],
      isActive: true,
      institutionId: INST_ID_1,
    });

    // 4. Existing Attendance Records
    const now = new Date();
    const oneDayAgo = new Date(now.getTime() - 24 * 60 * 60 * 1000);
    const fiveDaysAgo = new Date(now.getTime() - 5 * 24 * 60 * 60 * 1000);
    const tenDaysAgo = new Date(now.getTime() - 10 * 24 * 60 * 60 * 1000);

    // Recent attendance (1 day old)
    await db.collection("attendance").doc("att_recent").set({
      studentId: STUDENT_DOC_ID,
      classId: CLASS_1_ID,
      teacherId: TEACHER_DOC_ID,
      dateKey: "2026-11-22",
      status: "present",
      createdAt: oneDayAgo,
      updatedAt: oneDayAgo,
      institutionId: INST_ID_1,
    });

    // Older attendance (5 days old)
    await db.collection("attendance").doc("att_historical_5d").set({
      studentId: STUDENT_DOC_ID,
      classId: CLASS_1_ID,
      teacherId: TEACHER_DOC_ID,
      dateKey: "2026-11-18",
      status: "present",
      createdAt: fiveDaysAgo,
      updatedAt: fiveDaysAgo,
      institutionId: INST_ID_1,
    });

    // Very old attendance (10 days old)
    await db.collection("attendance").doc("att_historical_10d").set({
      studentId: STUDENT_DOC_ID,
      classId: CLASS_1_ID,
      teacherId: TEACHER_DOC_ID,
      dateKey: "2026-11-13",
      status: "absent",
      createdAt: tenDaysAgo,
      updatedAt: tenDaysAgo,
      institutionId: INST_ID_1,
    });

    // Other institution attendance
    await db.collection("attendance").doc("att_other_inst").set({
      studentId: "other_student_doc",
      classId: "other_class",
      teacherId: "other_teacher",
      dateKey: "2026-11-22",
      status: "present",
      createdAt: oneDayAgo,
      updatedAt: oneDayAgo,
      institutionId: INST_ID_2,
    });

    // Other institution marks
    await db.collection("marks").doc("marks_other_inst").set({
      studentId: "other_student_doc",
      classId: "other_class",
      subjectId: "other_subject",
      examId: "other_exam",
      obtainedMarks: 85,
      totalMarks: 100,
      institutionId: INST_ID_2,
    });
  });
}

async function runTests() {
  await setup();

  const teacherDb = testEnv.authenticatedContext(TEACHER_UID).firestore();
  const adminDb = testEnv.authenticatedContext(ADMIN_UID).firestore();
  const studentDb = testEnv.authenticatedContext(STUDENT_UID).firestore();
  const otherDb = testEnv.authenticatedContext(OTHER_TENANT_USER_UID).firestore();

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

  console.log("\n--- TEST SUITE: Cross-Tenant Existence Leakage ---");
  await check("Cross-tenant attendance get probe is DENIED", async () => {
    await assertFails(teacherDb.collection("attendance").doc("att_other_inst").get());
  });
  await check("Non-existent attendance get probe is DENIED", async () => {
    await assertFails(teacherDb.collection("attendance").doc("att_non_existent").get());
  });
  await check("Cross-tenant marks get probe is DENIED", async () => {
    await assertFails(teacherDb.collection("marks").doc("marks_other_inst").get());
  });
  await check("Non-existent marks get probe is DENIED", async () => {
    await assertFails(teacherDb.collection("marks").doc("marks_non_existent").get());
  });

  console.log("\n--- TEST SUITE: Attendance Creation Temporal Validation ---");
  await check("Teacher creating attendance with future createdAt (> request.time + 5m) is DENIED", async () => {
    const futureTime = new Date(Date.now() + 60 * 60 * 1000); // 1 hour in future
    await assertFails(teacherDb.collection("attendance").doc("att_future").set({
      studentId: STUDENT_DOC_ID,
      classId: CLASS_1_ID,
      teacherId: TEACHER_DOC_ID,
      dateKey: "2026-11-23",
      status: "present",
      createdAt: futureTime,
      updatedAt: futureTime,
      institutionId: INST_ID_1,
    }));
  });

  await check("Teacher creating attendance with malformed dateKey format is DENIED", async () => {
    const now = new Date();
    await assertFails(teacherDb.collection("attendance").doc("att_bad_date").set({
      studentId: STUDENT_DOC_ID,
      classId: CLASS_1_ID,
      teacherId: TEACHER_DOC_ID,
      dateKey: "2026/11/23", // invalid format
      status: "present",
      createdAt: now,
      updatedAt: now,
      institutionId: INST_ID_1,
    }));
  });

  await check("Teacher creating attendance with valid offline createdAt (1 day old) is ALLOWED", async () => {
    const yesterday = new Date(Date.now() - 24 * 60 * 60 * 1000);
    await assertSucceeds(teacherDb.collection("attendance").doc("att_offline_1d").set({
      studentId: STUDENT_DOC_ID,
      classId: CLASS_1_ID,
      teacherId: TEACHER_DOC_ID,
      dateKey: "2026-11-22",
      status: "present",
      createdAt: yesterday,
      updatedAt: yesterday,
      institutionId: INST_ID_1,
    }));
  });

  await check("Teacher creating attendance with offline createdAt older than 7 days is DENIED", async () => {
    const eightDaysAgo = new Date(Date.now() - 8 * 24 * 60 * 60 * 1000);
    await assertFails(teacherDb.collection("attendance").doc("att_offline_8d").set({
      studentId: STUDENT_DOC_ID,
      classId: CLASS_1_ID,
      teacherId: TEACHER_DOC_ID,
      dateKey: "2026-11-15",
      status: "present",
      createdAt: eightDaysAgo,
      updatedAt: eightDaysAgo,
      institutionId: INST_ID_1,
    }));
  });

  console.log("\n--- TEST SUITE: Attendance Historical Update & Immutability ---");
  await check("Teacher updating recent attendance (1 day old, <= 3 days) is ALLOWED", async () => {
    const docRef = teacherDb.collection("attendance").doc("att_recent");
    await assertSucceeds(docRef.update({
      status: "absent",
      updatedAt: new Date(),
    }));
  });

  await check("Teacher updating historical attendance (5 days old, > 3 days) is DENIED", async () => {
    const docRef = teacherDb.collection("attendance").doc("att_historical_5d");
    await assertFails(docRef.update({
      status: "leave",
      updatedAt: new Date(),
    }));
  });

  await check("Teacher modifying dateKey or createdAt on update is DENIED", async () => {
    const docRef = teacherDb.collection("attendance").doc("att_recent");
    await assertFails(docRef.update({
      dateKey: "2026-11-20",
      updatedAt: new Date(),
    }));
  });

  await check("Admin updating historical attendance (10 days old) for correction is ALLOWED", async () => {
    const docRef = adminDb.collection("attendance").doc("att_historical_10d");
    await assertSucceeds(docRef.update({
      status: "present",
      updatedAt: new Date(),
    }));
  });

  console.log(`\nResults: ${passed} passed, ${failed} failed.\n`);
  if (testEnv) await testEnv.cleanup();
  if (failed > 0) process.exit(1);
}

if (require.main === module) {
  runTests().then(() => process.exit(0)).catch(err => {
    console.error("Test runner error:", err);
    process.exit(1);
  });
}
