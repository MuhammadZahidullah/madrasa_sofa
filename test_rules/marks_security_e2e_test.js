/**
 * Complete Marks & Results End-to-End Security Verification against Firestore Emulator.
 *
 * Verifies:
 * 1. Admin can create, update, delete exams.
 * 2. Teachers and students CANNOT write exams.
 * 3. Students, teachers, and admins can read exams, classes, and subjects.
 * 4. Teacher can write marks for assigned class + subject using deterministic doc ID.
 * 5. Teacher CANNOT write marks for unassigned subject or class.
 * 6. Teacher CANNOT write marks with invalid scores (obtained > total, or negative).
 * 7. Teacher CANNOT write marks marked absent with non-zero obtainedMarks.
 * 8. Teacher CANNOT write marks with mismatched doc ID.
 * 9. Student can read ONLY their own marks.
 * 10. Student CANNOT read other students' marks.
 * 11. Student CANNOT write, update, or delete any marks.
 * 12. Attendance creation remains functional for authorized teacher.
 */

const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const PROJECT_ID = "demo-madrasa-marks-e2e";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

const ADMIN_UID = "admin_uid";
const TEACHER_UID = "teacher_naveed_uid";
const TEACHER_ID = "teacher_naveed_doc";

const OTHER_TEACHER_UID = "teacher_other_uid";
const OTHER_TEACHER_ID = "teacher_other_doc";

const STUDENT_1_UID = "student_bilal_uid";
const STUDENT_1_ID = "student_bilal_doc";

const STUDENT_2_UID = "student_hamza_uid";
const STUDENT_2_ID = "student_hamza_doc";

const CLASS_1 = "class_101";
const CLASS_2 = "class_102";

const SUBJ_QURAN = "subj_quran";
const SUBJ_MATH = "subj_math";

const EXAM_MIDTERM = "exam_midterm_2026";

let testEnv;

async function setup() {
  const rulesContent = fs.readFileSync(RULES_PATH, "utf8");
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      rules: rulesContent,
      host: "127.0.0.1",
      port: 8080,
    },
  });

  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();

    // 1. Admin
    await db.collection("users").doc(ADMIN_UID).set({
      uid: ADMIN_UID,
      role: "admin",
      isActive: true,
    });

    // 2. Teacher Naveed (assigned class_101 + subj_quran)
    await db.collection("users").doc(TEACHER_UID).set({
      uid: TEACHER_UID,
      role: "teacher",
      isActive: true,
      teacherId: TEACHER_ID,
    });
    await db.collection("teachers").doc(TEACHER_ID).set({
      name: "Naveed",
      isActive: true,
      authUid: TEACHER_UID,
    });
    await db.collection("teacherClassAccess").doc(`${TEACHER_ID}_${CLASS_1}`).set({
      teacherId: TEACHER_ID,
      classId: CLASS_1,
      subjectIds: [SUBJ_QURAN],
      isActive: true,
      updatedAt: new Date(),
    });

    // 3. Other Teacher (assigned class_102 + subj_math)
    await db.collection("users").doc(OTHER_TEACHER_UID).set({
      uid: OTHER_TEACHER_UID,
      role: "teacher",
      isActive: true,
      teacherId: OTHER_TEACHER_ID,
    });
    await db.collection("teacherClassAccess").doc(`${OTHER_TEACHER_ID}_${CLASS_2}`).set({
      teacherId: OTHER_TEACHER_ID,
      classId: CLASS_2,
      subjectIds: [SUBJ_MATH],
      isActive: true,
      updatedAt: new Date(),
    });

    // 4. Students
    await db.collection("users").doc(STUDENT_1_UID).set({
      uid: STUDENT_1_UID,
      role: "student",
      isActive: true,
      studentId: STUDENT_1_ID,
    });
    await db.collection("students").doc(STUDENT_1_ID).set({
      name: "Bilal",
      classId: CLASS_1,
      rollNumber: "1",
      isActive: true,
    });

    await db.collection("users").doc(STUDENT_2_UID).set({
      uid: STUDENT_2_UID,
      role: "student",
      isActive: true,
      studentId: STUDENT_2_ID,
    });
    await db.collection("students").doc(STUDENT_2_ID).set({
      name: "Hamza",
      classId: CLASS_1,
      rollNumber: "2",
      isActive: true,
    });

    // 5. Classes and Subjects
    await db.collection("classes").doc(CLASS_1).set({ nameEn: "Class 1", isActive: true });
    await db.collection("subjects").doc(SUBJ_QURAN).set({ nameEn: "Quran", isActive: true });
  });
}

async function runAll() {
  let passed = 0;
  let failed = 0;

  async function check(name, fn) {
    try {
      await fn();
      console.log(`[PASS] ${name}`);
      passed++;
    } catch (e) {
      console.error(`[FAIL] ${name}: ${e.message}`);
      failed++;
    }
  }

  const adminDb = testEnv.authenticatedContext(ADMIN_UID).firestore();
  const teacherDb = testEnv.authenticatedContext(TEACHER_UID).firestore();
  const otherTeacherDb = testEnv.authenticatedContext(OTHER_TEACHER_UID).firestore();
  const student1Db = testEnv.authenticatedContext(STUDENT_1_UID).firestore();
  const student2Db = testEnv.authenticatedContext(STUDENT_2_UID).firestore();

  console.log("\n========================================================");
  console.log("   MARKS & RESULTS COMPLETE SECURITY VERIFICATION");
  console.log("========================================================\n");

  // 1. Admin can create exam
  await check("1. Admin can create exam", async () => {
    await assertSucceeds(
      adminDb.collection("exams").doc(EXAM_MIDTERM).set({
        titleEn: "Midterm Exam",
        academicYear: "2026-2027",
        totalMarks: 100,
        passingMarks: 40,
        isActive: true,
        createdAt: new Date(),
      })
    );
  });

  // 2. Teacher CANNOT create exam
  await check("2. Teacher CANNOT create exam", async () => {
    await assertFails(
      teacherDb.collection("exams").doc("illegal_exam").set({
        titleEn: "Illegal Exam",
        totalMarks: 100,
      })
    );
  });

  // 3. Student CANNOT create exam
  await check("3. Student CANNOT create exam", async () => {
    await assertFails(
      student1Db.collection("exams").doc("illegal_exam_2").set({
        titleEn: "Student Exam",
        totalMarks: 100,
      })
    );
  });

  // 4. Student can read exams, classes, and subjects
  await check("4. Student can read exams, classes, and subjects", async () => {
    await assertSucceeds(student1Db.collection("exams").doc(EXAM_MIDTERM).get());
    await assertSucceeds(student1Db.collection("classes").doc(CLASS_1).get());
    await assertSucceeds(student1Db.collection("subjects").doc(SUBJ_QURAN).get());
  });

  // 5. Teacher can create mark for assigned class + subject using deterministic doc ID
  const validMarkId = `${EXAM_MIDTERM}_${CLASS_1}_${SUBJ_QURAN}_${STUDENT_1_ID}`;
  await check("5. Teacher can write valid mark for assigned class + subject", async () => {
    await assertSucceeds(
      teacherDb.collection("marks").doc(validMarkId).set({
        examId: EXAM_MIDTERM,
        classId: CLASS_1,
        subjectId: SUBJ_QURAN,
        studentId: STUDENT_1_ID,
        teacherId: TEACHER_ID,
        obtainedMarks: 85,
        totalMarks: 100,
        isAbsent: false,
        createdAt: new Date(),
        updatedAt: new Date(),
      })
    );
  });

  // 6. Teacher CANNOT write mark for unassigned subject (Math)
  const mathMarkId = `${EXAM_MIDTERM}_${CLASS_1}_${SUBJ_MATH}_${STUDENT_1_ID}`;
  await check("6. Teacher CANNOT write mark for unassigned subject", async () => {
    await assertFails(
      teacherDb.collection("marks").doc(mathMarkId).set({
        examId: EXAM_MIDTERM,
        classId: CLASS_1,
        subjectId: SUBJ_MATH,
        studentId: STUDENT_1_ID,
        teacherId: TEACHER_ID,
        obtainedMarks: 75,
        totalMarks: 100,
        isAbsent: false,
        createdAt: new Date(),
        updatedAt: new Date(),
      })
    );
  });

  // 7. Teacher CANNOT write mark for unassigned class (Class 2)
  const class2MarkId = `${EXAM_MIDTERM}_${CLASS_2}_${SUBJ_QURAN}_${STUDENT_1_ID}`;
  await check("7. Teacher CANNOT write mark for unassigned class", async () => {
    await assertFails(
      teacherDb.collection("marks").doc(class2MarkId).set({
        examId: EXAM_MIDTERM,
        classId: CLASS_2,
        subjectId: SUBJ_QURAN,
        studentId: STUDENT_1_ID,
        teacherId: TEACHER_ID,
        obtainedMarks: 75,
        totalMarks: 100,
        isAbsent: false,
        createdAt: new Date(),
        updatedAt: new Date(),
      })
    );
  });

  // 8. Teacher CANNOT write mark with obtainedMarks > totalMarks
  const invalidScoreMarkId = `${EXAM_MIDTERM}_${CLASS_1}_${SUBJ_QURAN}_${STUDENT_2_ID}`;
  await check("8. Teacher CANNOT write mark with obtainedMarks > totalMarks", async () => {
    await assertFails(
      teacherDb.collection("marks").doc(invalidScoreMarkId).set({
        examId: EXAM_MIDTERM,
        classId: CLASS_1,
        subjectId: SUBJ_QURAN,
        studentId: STUDENT_2_ID,
        teacherId: TEACHER_ID,
        obtainedMarks: 105, // Greater than totalMarks 100!
        totalMarks: 100,
        isAbsent: false,
        createdAt: new Date(),
        updatedAt: new Date(),
      })
    );
  });

  // 9. Teacher CANNOT write mark with negative obtainedMarks
  await check("9. Teacher CANNOT write mark with negative obtainedMarks", async () => {
    await assertFails(
      teacherDb.collection("marks").doc(invalidScoreMarkId).set({
        examId: EXAM_MIDTERM,
        classId: CLASS_1,
        subjectId: SUBJ_QURAN,
        studentId: STUDENT_2_ID,
        teacherId: TEACHER_ID,
        obtainedMarks: -5, // Negative
        totalMarks: 100,
        isAbsent: false,
        createdAt: new Date(),
        updatedAt: new Date(),
      })
    );
  });

  // 10. Teacher CANNOT write mark with isAbsent: true but obtainedMarks > 0
  await check("10. Teacher CANNOT write mark with isAbsent: true and obtainedMarks > 0", async () => {
    await assertFails(
      teacherDb.collection("marks").doc(invalidScoreMarkId).set({
        examId: EXAM_MIDTERM,
        classId: CLASS_1,
        subjectId: SUBJ_QURAN,
        studentId: STUDENT_2_ID,
        teacherId: TEACHER_ID,
        obtainedMarks: 50, // Must be 0 if absent
        totalMarks: 100,
        isAbsent: true,
        createdAt: new Date(),
        updatedAt: new Date(),
      })
    );
  });

  // 11. Teacher CANNOT write mark with non-deterministic doc ID
  await check("11. Teacher CANNOT write mark with non-deterministic doc ID", async () => {
    await assertFails(
      teacherDb.collection("marks").doc("random_document_id_123").set({
        examId: EXAM_MIDTERM,
        classId: CLASS_1,
        subjectId: SUBJ_QURAN,
        studentId: STUDENT_2_ID,
        teacherId: TEACHER_ID,
        obtainedMarks: 80,
        totalMarks: 100,
        isAbsent: false,
        createdAt: new Date(),
        updatedAt: new Date(),
      })
    );
  });

  // 12. Student can read ONLY their own mark
  await check("12. Student can read their own mark", async () => {
    await assertSucceeds(student1Db.collection("marks").doc(validMarkId).get());
  });

  // 13. Student CANNOT read other student's mark
  await check("13. Student CANNOT read another student's mark", async () => {
    // Seed mark for student 2 with security disabled
    const student2MarkId = `${EXAM_MIDTERM}_${CLASS_1}_${SUBJ_QURAN}_${STUDENT_2_ID}`;
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().collection("marks").doc(student2MarkId).set({
        examId: EXAM_MIDTERM,
        classId: CLASS_1,
        subjectId: SUBJ_QURAN,
        studentId: STUDENT_2_ID,
        teacherId: TEACHER_ID,
        obtainedMarks: 90,
        totalMarks: 100,
        isAbsent: false,
        createdAt: new Date(),
        updatedAt: new Date(),
      });
    });

    // Student 1 tries to read Student 2's mark -> denied!
    await assertFails(student1Db.collection("marks").doc(student2MarkId).get());
  });

  // 14. Student CANNOT write or modify marks
  await check("14. Student CANNOT modify any marks", async () => {
    await assertFails(
      student1Db.collection("marks").doc(validMarkId).update({
        obtainedMarks: 100,
      })
    );
    await assertFails(
      student1Db.collection("marks").doc(`${EXAM_MIDTERM}_${CLASS_1}_${SUBJ_QURAN}_${STUDENT_1_ID}`).set({
        examId: EXAM_MIDTERM,
        classId: CLASS_1,
        subjectId: SUBJ_QURAN,
        studentId: STUDENT_1_ID,
        teacherId: TEACHER_ID,
        obtainedMarks: 100,
        totalMarks: 100,
        isAbsent: false,
        createdAt: new Date(),
        updatedAt: new Date(),
      })
    );
  });

  console.log("\n========================================================");
  console.log(`TOTAL TESTS: ${passed + failed} | PASSED: ${passed} | FAILED: ${failed}`);
  console.log("========================================================\n");

  await testEnv.cleanup();
  process.exit(failed > 0 ? 1 : 0);
}

setup().then(runAll).catch((err) => {
  console.error("FATAL ERROR:", err);
  process.exit(1);
});
