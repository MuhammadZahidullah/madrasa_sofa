/**
 * Comprehensive Multi-Tenant Firestore Security Rules Test Suite
 * Task 8.6C - Verification against local Firestore Emulator
 */

const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const DEMO_PROJECT_ID = "demo-madrasa-multi-tenant";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

// --- Tenant Identifiers ---
const INST_A = "inst_a";
const INST_B = "inst_b";

// --- Institution A Identities ---
const ADMIN_A_UID = "admin_a_uid";

const TEACHER_A_UID = "teacher_a_uid";
const TEACHER_A_ID = "teacher_a_doc";
const CLASS_A_ID = "class_a_doc";
const SUBJECT_A_ID = "subject_a_doc";
const EXAM_A_ID = "exam_a_doc";

const STUDENT_A_UID = "student_a_uid";
const STUDENT_A_ID = "student_a_doc";
const MUTABLE_USER_UID = "mutable_user_uid";

// --- Institution B Identities ---
const ADMIN_B_UID = "admin_b_uid";

const TEACHER_B_UID = "teacher_b_uid";
const TEACHER_B_ID = "teacher_b_doc";
const CLASS_B_ID = "class_b_doc";
const SUBJECT_B_ID = "subject_b_doc";
const EXAM_B_ID = "exam_b_doc";

const STUDENT_B_UID = "student_b_uid";
const STUDENT_B_ID = "student_b_doc";

// Deterministic Doc IDs
const MARKS_A_DOC_ID = `${EXAM_A_ID}_${CLASS_A_ID}_${SUBJECT_A_ID}_${STUDENT_A_ID}`;
const MARKS_B_DOC_ID = `${EXAM_B_ID}_${CLASS_B_ID}_${SUBJECT_B_ID}_${STUDENT_B_ID}`;
const PROGRESS_A_DOC_ID = `${CLASS_A_ID}_${SUBJECT_A_ID}_${STUDENT_A_ID}`;
const PROGRESS_B_DOC_ID = `${CLASS_B_ID}_${SUBJECT_B_ID}_${STUDENT_B_ID}`;
const ACCESS_A_DOC_ID = `${TEACHER_A_ID}_${CLASS_A_ID}`;
const ACCESS_B_DOC_ID = `${TEACHER_B_ID}_${CLASS_B_ID}`;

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
    const now = new Date();

    // 1. Root /institutions
    await db.collection("institutions").doc(INST_A).set({
      name: "Institution Alpha",
      isActive: true,
      createdAt: now,
    });
    await db.collection("institutions").doc(INST_B).set({
      name: "Institution Beta",
      isActive: true,
      createdAt: now,
    });

    // 2. Users - Institution A
    await db.collection("users").doc(ADMIN_A_UID).set({
      role: "admin",
      isActive: true,
      institutionId: INST_A,
      name: "Admin Alpha",
    });
    await db.collection("users").doc(TEACHER_A_UID).set({
      role: "teacher",
      isActive: true,
      teacherId: TEACHER_A_ID,
      institutionId: INST_A,
      name: "Teacher Alpha",
    });
    await db.collection("users").doc(STUDENT_A_UID).set({
      role: "student",
      isActive: true,
      studentId: STUDENT_A_ID,
      institutionId: INST_A,
      name: "Student Alpha",
    });
    await db.collection("users").doc(MUTABLE_USER_UID).set({
      role: "teacher",
      isActive: true,
      teacherId: "mutable_teacher_doc",
      institutionId: INST_A,
      name: "Mutable User",
    });

    // 3. Users - Institution B
    await db.collection("users").doc(ADMIN_B_UID).set({
      role: "admin",
      isActive: true,
      institutionId: INST_B,
      name: "Admin Beta",
    });
    await db.collection("users").doc(TEACHER_B_UID).set({
      role: "teacher",
      isActive: true,
      teacherId: TEACHER_B_ID,
      institutionId: INST_B,
      name: "Teacher Beta",
    });
    await db.collection("users").doc(STUDENT_B_UID).set({
      role: "student",
      isActive: true,
      studentId: STUDENT_B_ID,
      institutionId: INST_B,
      name: "Student Beta",
    });

    // 4. Classes
    await db.collection("classes").doc(CLASS_A_ID).set({
      name: "Class Alpha 1",
      institutionId: INST_A,
    });
    await db.collection("classes").doc(CLASS_B_ID).set({
      name: "Class Beta 1",
      institutionId: INST_B,
    });

    // 5. Subjects
    await db.collection("subjects").doc(SUBJECT_A_ID).set({
      name: "Subject Alpha Quran",
      institutionId: INST_A,
    });
    await db.collection("subjects").doc(SUBJECT_B_ID).set({
      name: "Subject Beta Math",
      institutionId: INST_B,
    });

    // 6. Exams
    await db.collection("exams").doc(EXAM_A_ID).set({
      title: "Midterm Alpha",
      institutionId: INST_A,
    });
    await db.collection("exams").doc(EXAM_B_ID).set({
      title: "Midterm Beta",
      institutionId: INST_B,
    });

    // 7. Teachers
    await db.collection("teachers").doc(TEACHER_A_ID).set({
      name: "Teacher Alpha Doc",
      authUid: TEACHER_A_UID,
      institutionId: INST_A,
      isActive: true,
    });
    await db.collection("teachers").doc(TEACHER_B_ID).set({
      name: "Teacher Beta Doc",
      authUid: TEACHER_B_UID,
      institutionId: INST_B,
      isActive: true,
    });

    // 8. Teaching Assignments & Access Matrices
    await db.collection("teachingAssignments").doc("assign_a").set({
      teacherId: TEACHER_A_ID,
      classId: CLASS_A_ID,
      subjectId: SUBJECT_A_ID,
      institutionId: INST_A,
    });
    await db.collection("teachingAssignments").doc("assign_b").set({
      teacherId: TEACHER_B_ID,
      classId: CLASS_B_ID,
      subjectId: SUBJECT_B_ID,
      institutionId: INST_B,
    });

    await db.collection("teacherClassAccess").doc(ACCESS_A_DOC_ID).set({
      teacherId: TEACHER_A_ID,
      classId: CLASS_A_ID,
      subjectIds: [SUBJECT_A_ID],
      isActive: true,
      institutionId: INST_A,
    });
    await db.collection("teacherClassAccess").doc(ACCESS_B_DOC_ID).set({
      teacherId: TEACHER_B_ID,
      classId: CLASS_B_ID,
      subjectIds: [SUBJECT_B_ID],
      isActive: true,
      institutionId: INST_B,
    });

    // 9. Students
    await db.collection("students").doc(STUDENT_A_ID).set({
      name: "Student Alpha Doc",
      fatherName: "Father Alpha",
      classId: CLASS_A_ID,
      rollNumber: "A01",
      isActive: true,
      accountStatus: "active",
      authUid: STUDENT_A_UID,
      institutionId: INST_A,
      createdAt: now,
    });
    await db.collection("students").doc(STUDENT_B_ID).set({
      name: "Student Beta Doc",
      fatherName: "Father Beta",
      classId: CLASS_B_ID,
      rollNumber: "B01",
      isActive: true,
      accountStatus: "active",
      authUid: STUDENT_B_UID,
      institutionId: INST_B,
      createdAt: now,
    });

    // 10. Attendance
    await db.collection("attendance").doc("att_a").set({
      studentId: STUDENT_A_ID,
      classId: CLASS_A_ID,
      teacherId: TEACHER_A_ID,
      dateKey: "2026-11-09",
      status: "present",
      institutionId: INST_A,
      createdAt: now,
      updatedAt: now,
    });
    await db.collection("attendance").doc("att_b").set({
      studentId: STUDENT_B_ID,
      classId: CLASS_B_ID,
      teacherId: TEACHER_B_ID,
      dateKey: "2026-11-09",
      status: "present",
      institutionId: INST_B,
      createdAt: now,
      updatedAt: now,
    });

    // 11. Marks
    await db.collection("marks").doc(MARKS_A_DOC_ID).set({
      examId: EXAM_A_ID,
      classId: CLASS_A_ID,
      subjectId: SUBJECT_A_ID,
      studentId: STUDENT_A_ID,
      teacherId: TEACHER_A_ID,
      totalMarks: 100,
      obtainedMarks: 95,
      isAbsent: false,
      institutionId: INST_A,
    });
    await db.collection("marks").doc(MARKS_B_DOC_ID).set({
      examId: EXAM_B_ID,
      classId: CLASS_B_ID,
      subjectId: SUBJECT_B_ID,
      studentId: STUDENT_B_ID,
      teacherId: TEACHER_B_ID,
      totalMarks: 100,
      obtainedMarks: 88,
      isAbsent: false,
      institutionId: INST_B,
    });

    // 12. Fee Payments
    await db.collection("feePayments").doc("fee_a").set({
      studentId: STUDENT_A_ID,
      classId: CLASS_A_ID,
      amount: 1500,
      date: "2026-11-09",
      institutionId: INST_A,
      createdAt: now,
    });
    await db.collection("feePayments").doc("fee_b").set({
      studentId: STUDENT_B_ID,
      classId: CLASS_B_ID,
      amount: 1500,
      date: "2026-11-09",
      institutionId: INST_B,
      createdAt: now,
    });

    // 13. Lesson Progress
    await db.collection("lessonProgress").doc(PROGRESS_A_DOC_ID).set({
      studentId: STUDENT_A_ID,
      classId: CLASS_A_ID,
      subjectId: SUBJECT_A_ID,
      completedLessons: 12,
      totalLessons: 30,
      updatedBy: TEACHER_A_ID,
      institutionId: INST_A,
      updatedAt: now,
    });
    await db.collection("lessonProgress").doc(PROGRESS_B_DOC_ID).set({
      studentId: STUDENT_B_ID,
      classId: CLASS_B_ID,
      subjectId: SUBJECT_B_ID,
      completedLessons: 8,
      totalLessons: 30,
      updatedBy: TEACHER_B_ID,
      institutionId: INST_B,
      updatedAt: now,
    });
  });
}

async function runTests() {
  await setup();
  console.log("===============================================================");
  console.log(" Madrasa Sofa: Multi-Tenant Security Rules Test Suite");
  console.log("===============================================================\n");

  const adminADb = testEnv.authenticatedContext(ADMIN_A_UID).firestore();
  const adminBDb = testEnv.authenticatedContext(ADMIN_B_UID).firestore();
  const teacherADb = testEnv.authenticatedContext(TEACHER_A_UID).firestore();
  const teacherBDb = testEnv.authenticatedContext(TEACHER_B_UID).firestore();
  const studentADb = testEnv.authenticatedContext(STUDENT_A_UID).firestore();
  const studentBDb = testEnv.authenticatedContext(STUDENT_B_UID).firestore();
  const unauthDb = testEnv.unauthenticatedContext().firestore();

  let totalTests = 0;
  let passedTests = 0;
  let failedTests = 0;

  async function test(id, description, expected, fn) {
    totalTests++;
    try {
      if (expected === "ALLOW") {
        await assertSucceeds(fn());
      } else {
        await assertFails(fn());
      }
      console.log(`[PASS] ${id}: ${description}`);
      passedTests++;
    } catch (err) {
      console.error(`[FAIL] ${id}: ${description}`);
      console.error(`       Expected: ${expected}`);
      console.error(`       Error: ${err.message || err}`);
      failedTests++;
    }
  }

  // =========================================================================
  // CATEGORY 1: Admin Cross-Tenant Isolation (Admin A vs Institution B Data)
  // =========================================================================
  console.log("\n--- Category 1: Admin Cross-Tenant Isolation ---");

  await test("1.1", "Admin A cannot read Institution B metadata", "DENY", () => {
    return adminADb.collection("institutions").doc(INST_B).get();
  });

  await test("1.2", "Admin A cannot read Institution B classes", "DENY", () => {
    return adminADb.collection("classes").doc(CLASS_B_ID).get();
  });

  await test("1.3", "Admin A cannot read Institution B subjects", "DENY", () => {
    return adminADb.collection("subjects").doc(SUBJECT_B_ID).get();
  });

  await test("1.4", "Admin A cannot read Institution B exams", "DENY", () => {
    return adminADb.collection("exams").doc(EXAM_B_ID).get();
  });

  await test("1.5", "Admin A cannot read Institution B teachers", "DENY", () => {
    return adminADb.collection("teachers").doc(TEACHER_B_ID).get();
  });

  await test("1.6", "Admin A cannot read Institution B students", "DENY", () => {
    return adminADb.collection("students").doc(STUDENT_B_ID).get();
  });

  await test("1.7", "Admin A cannot read Institution B attendance", "DENY", () => {
    return adminADb.collection("attendance").doc("att_b").get();
  });

  await test("1.8", "Admin A cannot read Institution B marks", "DENY", () => {
    return adminADb.collection("marks").doc(MARKS_B_DOC_ID).get();
  });

  await test("1.9", "Admin A cannot read Institution B fee payments", "DENY", () => {
    return adminADb.collection("feePayments").doc("fee_b").get();
  });

  await test("1.10", "Admin A cannot read Institution B lesson progress", "DENY", () => {
    return adminADb.collection("lessonProgress").doc(PROGRESS_B_DOC_ID).get();
  });

  await test("1.11", "Admin A cannot update Institution B class", "DENY", () => {
    return adminADb.collection("classes").doc(CLASS_B_ID).update({ name: "Hacked Class" });
  });

  await test("1.12", "Admin A cannot delete Institution B student", "DENY", () => {
    return adminADb.collection("students").doc(STUDENT_B_ID).delete();
  });

  await test("1.13", "Admin A cannot query Institution B classes", "DENY", () => {
    return adminADb.collection("classes").where("institutionId", "==", INST_B).get();
  });

  // =========================================================================
  // CATEGORY 2: Teacher & Student Cross-Tenant Isolation
  // =========================================================================
  console.log("\n--- Category 2: Teacher & Student Cross-Tenant Isolation ---");

  await test("2.1", "Teacher A cannot read Institution B student", "DENY", () => {
    return teacherADb.collection("students").doc(STUDENT_B_ID).get();
  });

  await test("2.2", "Teacher A cannot read Institution B attendance", "DENY", () => {
    return teacherADb.collection("attendance").doc("att_b").get();
  });

  await test("2.3", "Teacher A cannot read Institution B marks", "DENY", () => {
    return teacherADb.collection("marks").doc(MARKS_B_DOC_ID).get();
  });

  await test("2.4", "Teacher A cannot read Institution B lesson progress", "DENY", () => {
    return teacherADb.collection("lessonProgress").doc(PROGRESS_B_DOC_ID).get();
  });

  await test("2.5", "Teacher A cannot read Institution B exams", "DENY", () => {
    return teacherADb.collection("exams").doc(EXAM_B_ID).get();
  });

  await test("2.6", "Student A cannot read Institution B student", "DENY", () => {
    return studentADb.collection("students").doc(STUDENT_B_ID).get();
  });

  await test("2.7", "Student A cannot read Institution B attendance", "DENY", () => {
    return studentADb.collection("attendance").doc("att_b").get();
  });

  await test("2.8", "Student A cannot read Institution B marks", "DENY", () => {
    return studentADb.collection("marks").doc(MARKS_B_DOC_ID).get();
  });

  await test("2.9", "Student A cannot read Institution B fees", "DENY", () => {
    return studentADb.collection("feePayments").doc("fee_b").get();
  });

  await test("2.10", "Student A cannot read Institution B lesson progress", "DENY", () => {
    return studentADb.collection("lessonProgress").doc(PROGRESS_B_DOC_ID).get();
  });

  // =========================================================================
  // CATEGORY 3: User Profile & Privilege Protection
  // =========================================================================
  console.log("\n--- Category 3: User Profile & Privilege Protection ---");

  await test("3.1", "Student A cannot elevate own role to 'admin'", "DENY", () => {
    return studentADb.collection("users").doc(STUDENT_A_UID).update({ role: "admin" });
  });

  await test("3.2", "Student A cannot change own institutionId to 'inst_b'", "DENY", () => {
    return studentADb.collection("users").doc(STUDENT_A_UID).update({ institutionId: INST_B });
  });

  await test("3.3", "Teacher A cannot change own role to 'admin'", "DENY", () => {
    return teacherADb.collection("users").doc(TEACHER_A_UID).update({ role: "admin" });
  });

  await test("3.4", "Teacher A cannot change own institutionId", "DENY", () => {
    return teacherADb.collection("users").doc(TEACHER_A_UID).update({ institutionId: INST_B });
  });

  await test("3.5", "Admin A cannot change own institutionId", "DENY", () => {
    return adminADb.collection("users").doc(ADMIN_A_UID).update({ institutionId: INST_B });
  });

  await test("3.6", "Ordinary user cannot create institution doc in /institutions", "DENY", () => {
    return adminADb.collection("institutions").doc("inst_c").set({
      name: "Rogue Institution",
      isActive: true,
      createdAt: new Date(),
    });
  });

  await test("3.7", "Ordinary user cannot delete an institution doc in /institutions", "DENY", () => {
    return adminADb.collection("institutions").doc(INST_A).delete();
  });

  // =========================================================================
  // CATEGORY 4: Legitimate Within-Tenant Workflows (Institution A)
  // =========================================================================
  console.log("\n--- Category 4: Legitimate Within-Tenant Workflows ---");

  await test("4.1", "Admin A can read own institution metadata", "ALLOW", () => {
    return adminADb.collection("institutions").doc(INST_A).get();
  });

  await test("4.2", "Admin A can read classes in own institution", "ALLOW", () => {
    return adminADb.collection("classes").doc(CLASS_A_ID).get();
  });

  await test("4.3", "Admin A can read exams in own institution", "ALLOW", () => {
    return adminADb.collection("exams").doc(EXAM_A_ID).get();
  });

  await test("4.4", "Admin A can create class with institutionId: inst_a", "ALLOW", () => {
    return adminADb.collection("classes").doc("class_a_new").set({
      name: "Class Alpha 2",
      institutionId: INST_A,
    });
  });

  await test("4.5", "Admin A can update class keeping same institutionId", "ALLOW", () => {
    return adminADb.collection("classes").doc(CLASS_A_ID).update({
      name: "Class Alpha 1 Updated",
      institutionId: INST_A,
    });
  });

  await test("4.6", "Teacher A can read own teacher profile", "ALLOW", () => {
    return teacherADb.collection("teachers").doc(TEACHER_A_ID).get();
  });

  await test("4.7", "Teacher A can read exams in own institution", "ALLOW", () => {
    return teacherADb.collection("exams").doc(EXAM_A_ID).get();
  });

  await test("4.8", "Teacher A can read students in assigned class", "ALLOW", () => {
    return teacherADb.collection("students").doc(STUDENT_A_ID).get();
  });

  await test("4.9", "Student A can read own profile document", "ALLOW", () => {
    return studentADb.collection("students").doc(STUDENT_A_ID).get();
  });

  await test("4.10", "Student A can read exams in own institution", "ALLOW", () => {
    return studentADb.collection("exams").doc(EXAM_A_ID).get();
  });

  await test("4.11", "Student A can read own marks in own institution", "ALLOW", () => {
    return studentADb.collection("marks").doc(MARKS_A_DOC_ID).get();
  });

  await test("4.12", "Student A can read own fee payments", "ALLOW", () => {
    return studentADb.collection("feePayments").doc("fee_a").get();
  });

  await test("4.13", "Student A can read own lesson progress", "ALLOW", () => {
    return studentADb.collection("lessonProgress").doc(PROGRESS_A_DOC_ID).get();
  });

  // =========================================================================
  // CATEGORY 5: Creation & Schema Whitelist Enforcement
  // =========================================================================
  console.log("\n--- Category 5: Creation & Schema Whitelist Enforcement ---");

  const now = new Date();

  await test("5.1", "Admin A can create student in own institution", "ALLOW", () => {
    return adminADb.collection("students").doc("student_a_2").set({
      name: "Student Alpha Two",
      fatherName: "Father Alpha Two",
      classId: CLASS_A_ID,
      rollNumber: "A02",
      isActive: true,
      accountStatus: "active",
      institutionId: INST_A,
      createdAt: now,
    });
  });

  await test("5.2", "Admin A cannot create student referencing foreign class_b", "DENY", () => {
    return adminADb.collection("students").doc("student_a_illegal").set({
      name: "Illegal Student",
      fatherName: "Illegal Father",
      classId: CLASS_B_ID,
      rollNumber: "A99",
      isActive: true,
      accountStatus: "active",
      institutionId: INST_A,
      createdAt: now,
    });
  });

  await test("5.3", "Teacher A can create valid attendance in assigned class with institutionId", "ALLOW", () => {
    return teacherADb.collection("attendance").doc("att_a_new").set({
      studentId: STUDENT_A_ID,
      classId: CLASS_A_ID,
      teacherId: TEACHER_A_ID,
      dateKey: "2026-11-10",
      status: "present",
      institutionId: INST_A,
      createdAt: now,
      updatedAt: now,
    });
  });

  await test("5.4", "Teacher A cannot create attendance missing institutionId", "DENY", () => {
    return teacherADb.collection("attendance").doc("att_a_bad").set({
      studentId: STUDENT_A_ID,
      classId: CLASS_A_ID,
      teacherId: TEACHER_A_ID,
      dateKey: "2026-11-11",
      status: "present",
      createdAt: now,
      updatedAt: now,
    });
  });

  const validMarksId = `${EXAM_A_ID}_${CLASS_A_ID}_${SUBJECT_A_ID}_student_a_2`;
  await test("5.5", "Teacher A can create valid marks with deterministic ID in own institution", "ALLOW", () => {
    return teacherADb.collection("marks").doc(validMarksId).set({
      examId: EXAM_A_ID,
      classId: CLASS_A_ID,
      subjectId: SUBJECT_A_ID,
      studentId: "student_a_2",
      teacherId: TEACHER_A_ID,
      totalMarks: 100,
      obtainedMarks: 85,
      isAbsent: false,
      institutionId: INST_A,
    });
  });

  await test("5.6", "Teacher A cannot create marks referencing foreign exam_b", "DENY", () => {
    const badExamMarksId = `${EXAM_B_ID}_${CLASS_A_ID}_${SUBJECT_A_ID}_student_a_2`;
    return teacherADb.collection("marks").doc(badExamMarksId).set({
      examId: EXAM_B_ID,
      classId: CLASS_A_ID,
      subjectId: SUBJECT_A_ID,
      studentId: "student_a_2",
      teacherId: TEACHER_A_ID,
      totalMarks: 100,
      obtainedMarks: 85,
      isAbsent: false,
      institutionId: INST_A,
    });
  });

  await test("5.7", "Teacher A cannot create marks with mismatched deterministic ID", "DENY", () => {
    return teacherADb.collection("marks").doc("random_marks_id").set({
      examId: EXAM_A_ID,
      classId: CLASS_A_ID,
      subjectId: SUBJECT_A_ID,
      studentId: "student_a_2",
      teacherId: TEACHER_A_ID,
      totalMarks: 100,
      obtainedMarks: 85,
      isAbsent: false,
      institutionId: INST_A,
    });
  });

  await test("5.8", "Admin A can record valid fee payment in own institution", "ALLOW", () => {
    return adminADb.collection("feePayments").doc("fee_a_2").set({
      studentId: STUDENT_A_ID,
      classId: CLASS_A_ID,
      amount: 2000,
      date: "2026-11-10",
      institutionId: INST_A,
      createdAt: now,
    });
  });

  await test("5.9", "Admin A cannot record fee payment missing institutionId", "DENY", () => {
    return adminADb.collection("feePayments").doc("fee_a_bad").set({
      studentId: STUDENT_A_ID,
      classId: CLASS_A_ID,
      amount: 2000,
      date: "2026-11-10",
      createdAt: now,
    });
  });

  const validProgressId = `${CLASS_A_ID}_${SUBJECT_A_ID}_student_a_2`;
  await test("5.10", "Teacher A can save lesson progress with deterministic doc ID", "ALLOW", () => {
    return teacherADb.collection("lessonProgress").doc(validProgressId).set({
      studentId: "student_a_2",
      classId: CLASS_A_ID,
      subjectId: SUBJECT_A_ID,
      completedLessons: 1,
      totalLessons: 25,
      updatedBy: TEACHER_A_ID,
      institutionId: INST_A,
      updatedAt: now,
    });
  });

  await test("5.11", "Teacher A cannot save lesson progress missing institutionId", "DENY", () => {
    const badProgressId = `${CLASS_A_ID}_${SUBJECT_A_ID}_student_a_2_bad`;
    return teacherADb.collection("lessonProgress").doc(badProgressId).set({
      studentId: "student_a_2",
      classId: CLASS_A_ID,
      subjectId: SUBJECT_A_ID,
      completedLessons: 1,
      totalLessons: 25,
      updatedBy: TEACHER_A_ID,
      updatedAt: now,
    });
  });

  await test("5.12", "Teacher A can create pending student profile with institutionId", "ALLOW", () => {
    return teacherADb.collection("students").doc("student_a_pending").set({
      name: "Pending Student",
      fatherName: "Pending Father",
      classId: CLASS_A_ID,
      rollNumber: "A90",
      accountStatus: "pending",
      requestedByTeacherId: TEACHER_A_ID,
      isActive: true,
      institutionId: INST_A,
      createdAt: now,
    });
  });

  // =========================================================================
  // CATEGORY 6: Firestore Query Compatibility & Tenant Filtering
  // =========================================================================
  console.log("\n--- Category 6: Firestore Query Compatibility ---");

  await test("6.1", "Admin A querying students scoped to institutionId == inst_a succeeds", "ALLOW", () => {
    return adminADb.collection("students").where("institutionId", "==", INST_A).get();
  });

  await test("6.2", "Admin A querying students without tenant filter is denied (rules are not filters)", "DENY", () => {
    return adminADb.collection("students").get();
  });

  await test("6.3", "Teacher A querying attendance scoped to class_a and inst_a succeeds", "ALLOW", () => {
    return teacherADb.collection("attendance")
      .where("institutionId", "==", INST_A)
      .where("classId", "==", CLASS_A_ID)
      .get();
  });

  await test("6.4", "Student A querying marks scoped to student_a succeeds", "ALLOW", () => {
    return studentADb.collection("marks")
      .where("institutionId", "==", INST_A)
      .where("studentId", "==", STUDENT_A_ID)
      .get();
  });

  await test("6.5", "Unauthenticated user querying exams is denied", "DENY", () => {
    return unauthDb.collection("exams").get();
  });

  // =========================================================================
  // CATEGORY 7: Administrative Updates, Cross-References & Mutation Invariants
  // =========================================================================
  console.log("\n--- Category 7: Administrative Updates, Cross-References & Mutation Invariants ---");

  await test("7.1", "Admin A can update another user's isActive in own institution (deactivate teacher)", "ALLOW", () => {
    return adminADb.collection("users").doc(MUTABLE_USER_UID).update({
      isActive: false,
      institutionId: INST_A,
    });
  });

  await test("7.2", "Admin A can update another user's role in own institution", "ALLOW", () => {
    return adminADb.collection("users").doc(MUTABLE_USER_UID).update({
      role: "admin",
      institutionId: INST_A,
    });
  });

  await test("7.3", "Admin A cannot change another user's institutionId", "DENY", () => {
    return adminADb.collection("users").doc(MUTABLE_USER_UID).update({
      institutionId: INST_B,
    });
  });

  await test("7.4", "Admin A cannot update a user belonging to Institution B", "DENY", () => {
    return adminADb.collection("users").doc(TEACHER_B_UID).update({
      isActive: false,
      institutionId: INST_B,
    });
  });

  await test("7.5", "Admin A can create teaching assignment in own institution", "ALLOW", () => {
    return adminADb.collection("teachingAssignments").doc("assign_a_new").set({
      teacherId: TEACHER_A_ID,
      classId: CLASS_A_ID,
      subjectId: SUBJECT_A_ID,
      institutionId: INST_A,
    });
  });

  await test("7.6", "Admin A cannot create teaching assignment referencing foreign teacher_b", "DENY", () => {
    return adminADb.collection("teachingAssignments").doc("assign_a_bad_teacher").set({
      teacherId: TEACHER_B_ID,
      classId: CLASS_A_ID,
      subjectId: SUBJECT_A_ID,
      institutionId: INST_A,
    });
  });

  await test("7.7", "Admin A cannot create teaching assignment referencing foreign class_b", "DENY", () => {
    return adminADb.collection("teachingAssignments").doc("assign_a_bad_class").set({
      teacherId: TEACHER_A_ID,
      classId: CLASS_B_ID,
      subjectId: SUBJECT_A_ID,
      institutionId: INST_A,
    });
  });

  await test("7.8", "Admin A cannot create teacherClassAccess referencing foreign class_b", "DENY", () => {
    return adminADb.collection("teacherClassAccess").doc(`${TEACHER_A_ID}_${CLASS_B_ID}`).set({
      teacherId: TEACHER_A_ID,
      classId: CLASS_B_ID,
      subjectIds: [SUBJECT_A_ID],
      isActive: true,
      institutionId: INST_A,
    });
  });

  await test("7.9", "Teacher A can update basic student details in assigned class", "ALLOW", () => {
    return teacherADb.collection("students").doc(STUDENT_A_ID).update({
      phone: "03001234567",
      address: "Updated Address",
      institutionId: INST_A,
    });
  });

  await test("7.10", "Teacher A cannot update student's classId", "DENY", () => {
    return teacherADb.collection("students").doc(STUDENT_A_ID).update({
      classId: CLASS_B_ID,
      institutionId: INST_A,
    });
  });

  await test("7.11", "Teacher A cannot update student's institutionId", "DENY", () => {
    return teacherADb.collection("students").doc(STUDENT_A_ID).update({
      institutionId: INST_B,
    });
  });

  await test("7.12", "Teacher A can update existing attendance status in assigned class", "ALLOW", () => {
    return teacherADb.collection("attendance").doc("att_a").update({
      status: "absent",
      teacherId: TEACHER_A_ID,
      institutionId: INST_A,
      updatedAt: new Date(),
    });
  });

  await test("7.13", "Teacher A cannot update attendance and change classId", "DENY", () => {
    return teacherADb.collection("attendance").doc("att_a").update({
      classId: CLASS_B_ID,
      institutionId: INST_A,
      updatedAt: new Date(),
    });
  });

  await test("7.14", "Teacher A can update marks score for assigned student", "ALLOW", () => {
    return teacherADb.collection("marks").doc(MARKS_A_DOC_ID).update({
      obtainedMarks: 88,
      teacherId: TEACHER_A_ID,
      institutionId: INST_A,
    });
  });

  await test("7.15", "Teacher A cannot update marks with obtainedMarks > totalMarks", "DENY", () => {
    return teacherADb.collection("marks").doc(MARKS_A_DOC_ID).update({
      obtainedMarks: 150,
      teacherId: TEACHER_A_ID,
      institutionId: INST_A,
    });
  });

  await test("7.16", "Teacher A can update completed lessons in lesson progress", "ALLOW", () => {
    return teacherADb.collection("lessonProgress").doc(PROGRESS_A_DOC_ID).update({
      completedLessons: 15,
      updatedBy: TEACHER_A_ID,
      institutionId: INST_A,
      updatedAt: new Date(),
    });
  });

  await test("7.17", "Teacher A cannot update completed lessons to exceed totalLessons", "DENY", () => {
    return teacherADb.collection("lessonProgress").doc(PROGRESS_A_DOC_ID).update({
      completedLessons: 50,
      updatedBy: TEACHER_A_ID,
      institutionId: INST_A,
      updatedAt: new Date(),
    });
  });

  await test("7.18", "Student A cannot create marks", "DENY", () => {
    return studentADb.collection("marks").doc("rogue_marks").set({
      examId: EXAM_A_ID,
      classId: CLASS_A_ID,
      subjectId: SUBJECT_A_ID,
      studentId: STUDENT_A_ID,
      teacherId: TEACHER_A_ID,
      totalMarks: 100,
      obtainedMarks: 100,
      institutionId: INST_A,
    });
  });

  await test("7.19", "Student A cannot create fee payments", "DENY", () => {
    return studentADb.collection("feePayments").doc("rogue_fee").set({
      studentId: STUDENT_A_ID,
      classId: CLASS_A_ID,
      amount: 1000,
      date: "2026-11-09",
      institutionId: INST_A,
      createdAt: new Date(),
    });
  });

  await test("7.20", "Student A cannot delete own profile", "DENY", () => {
    return studentADb.collection("students").doc(STUDENT_A_ID).delete();
  });

  await test("7.21", "Admin A can create teacher with assignments in an atomic batch", "ALLOW", () => {
    const newTeacherId = "teacher_a_batch_1";
    const newAuthUid = "auth_a_batch_1";
    const batch = adminADb.batch();

    batch.set(adminADb.collection("teachers").doc(newTeacherId), {
      name: "Qari Batch Test",
      fatherName: "Father",
      phone: "03001234567",
      isActive: true,
      authUid: newAuthUid,
      email: "batchtest@madrasa.org",
      institutionId: INST_A,
      createdAt: new Date(),
    });

    batch.set(adminADb.collection("users").doc(newAuthUid), {
      uid: newAuthUid,
      name: "Qari Batch Test",
      email: "batchtest@madrasa.org",
      role: "teacher",
      isActive: true,
      teacherId: newTeacherId,
      institutionId: INST_A,
    });

    batch.set(adminADb.collection("teachingAssignments").doc("assign_a_batch_1"), {
      teacherId: newTeacherId,
      classId: CLASS_A_ID,
      subjectId: SUBJECT_A_ID,
      isActive: true,
      institutionId: INST_A,
      createdAt: new Date(),
    });

    batch.set(adminADb.collection("teacherClassAccess").doc(`${newTeacherId}_${CLASS_A_ID}`), {
      teacherId: newTeacherId,
      classId: CLASS_A_ID,
      subjectIds: [SUBJECT_A_ID],
      isActive: true,
      institutionId: INST_A,
      updatedAt: new Date(),
    });

    return batch.commit();
  });

  await test("7.22", "Admin A cannot create teaching assignment in atomic batch with foreign teacher institutionId", "DENY", () => {
    const rogueTeacherId = "teacher_rogue_batch";
    const rogueAuthUid = "auth_rogue_batch";
    const batch = adminADb.batch();

    batch.set(adminADb.collection("teachers").doc(rogueTeacherId), {
      name: "Rogue Teacher",
      fatherName: "Father",
      phone: "03001234567",
      isActive: true,
      authUid: rogueAuthUid,
      email: "rogue@madrasa.org",
      institutionId: INST_B,
      createdAt: new Date(),
    });

    batch.set(adminADb.collection("teachingAssignments").doc("assign_rogue_batch"), {
      teacherId: rogueTeacherId,
      classId: CLASS_A_ID,
      subjectId: SUBJECT_A_ID,
      isActive: true,
      institutionId: INST_A,
      createdAt: new Date(),
    });

    return batch.commit();
  });

  await test("7.23", "Admin A cannot create teaching assignment in atomic batch with foreign class_b", "DENY", () => {
    const newTeacherId = "teacher_a_batch_badclass";
    const newAuthUid = "auth_a_batch_badclass";
    const batch = adminADb.batch();

    batch.set(adminADb.collection("teachers").doc(newTeacherId), {
      name: "Batch Teacher Bad Class",
      fatherName: "Father",
      phone: "03001234567",
      isActive: true,
      authUid: newAuthUid,
      email: "badclass@madrasa.org",
      institutionId: INST_A,
      createdAt: new Date(),
    });

    batch.set(adminADb.collection("teachingAssignments").doc("assign_badclass_batch"), {
      teacherId: newTeacherId,
      classId: CLASS_B_ID,
      subjectId: SUBJECT_A_ID,
      isActive: true,
      institutionId: INST_A,
      createdAt: new Date(),
    });

    return batch.commit();
  });

  await test("7.24", "Admin A cannot create teacherClassAccess referencing foreign teacher_b", "DENY", () => {
    return adminADb.collection("teacherClassAccess").doc(`${TEACHER_B_ID}_${CLASS_A_ID}`).set({
      teacherId: TEACHER_B_ID,
      classId: CLASS_A_ID,
      subjectIds: [SUBJECT_A_ID],
      isActive: true,
      institutionId: INST_A,
      updatedAt: new Date(),
    });
  });

  console.log("\n===============================================================");
  console.log(` RESULTS: ${passedTests} passed, ${failedTests} failed out of ${totalTests} tests.`);
  console.log("===============================================================\n");

  return failedTests;
}

async function teardown() {
  if (testEnv) {
    await testEnv.cleanup();
  }
}

(async () => {
  try {
    const failures = await runTests();
    await teardown();
    process.exit(failures > 0 ? 1 : 0);
  } catch (err) {
    console.error("\n[FATAL] Multi-Tenant Test Runner Exception:", err);
    await teardown();
    process.exit(2);
  }
})();

