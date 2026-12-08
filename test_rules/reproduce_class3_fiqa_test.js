/**
 * Reproduce and Verify Class 3rd, Subject Fiqa Marks Entry Issue
 *
 * Verifies:
 * 1. Teacher can load students in Class 3rd when teacherClassAccess has no subjectIds.
 * 2. Teacher CANNOT save marks when teacherClassAccess has no subjectIds -> PERMISSION_DENIED.
 * 3. After teacherClassAccess is updated with subjectIds: ['fiqa'], teacher CAN save marks!
 * 4. Teacher CAN update the saved marks.
 */

const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const PROJECT_ID = "demo-class3-fiqa-repro";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

const TEACHER_UID = "teacher_naveed_uid";
const TEACHER_ID = "teacher_naveed_doc";

const CLASS_3 = "class_3";
const SUBJ_FIQA = "fiqa";
const EXAM_1 = "exam_midterm_2026";
const STUDENT_1 = "student_ali_doc";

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

  // Seed baseline data
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();

    // 1. Teacher user & profile
    await db.collection("users").doc(TEACHER_UID).set({
      uid: TEACHER_UID,
      role: "teacher",
      isActive: true,
      teacherId: TEACHER_ID,
    });
    await db.collection("teachers").doc(TEACHER_ID).set({
      name: "Qari Naveed",
      isActive: true,
      authUid: TEACHER_UID,
    });

    // 2. Class 3rd & Subject Fiqa metadata
    await db.collection("classes").doc(CLASS_3).set({
      nameEn: "Class 3rd",
      nameUr: "درجہ سوم",
      isActive: true,
    });
    await db.collection("subjects").doc(SUBJ_FIQA).set({
      nameEn: "Fiqa",
      nameUr: "فقہ",
      isActive: true,
    });

    // 3. Exam
    await db.collection("exams").doc(EXAM_1).set({
      titleEn: "Midterm 2026",
      totalMarks: 100,
      passingMarks: 40,
      isActive: true,
    });

    // 4. Student enrolled in Class 3rd
    await db.collection("students").doc(STUDENT_1).set({
      name: "Ali Ahmad",
      fatherName: "Ahmad",
      classId: CLASS_3,
      rollNumber: "101",
      isActive: true,
    });

    // 5. Teaching Assignment (Academic record exists!)
    await db.collection("teachingAssignments").doc("assign_naveed_class3_fiqa").set({
      teacherId: TEACHER_ID,
      classId: CLASS_3,
      subjectId: SUBJ_FIQA,
      isActive: true,
      createdAt: new Date(),
    });

    // 6. Pre-existing legacy teacherClassAccess (WITHOUT subjectIds)
    await db.collection("teacherClassAccess").doc(`${TEACHER_ID}_${CLASS_3}`).set({
      teacherId: TEACHER_ID,
      classId: CLASS_3,
      isActive: true,
      updatedAt: new Date(),
    });
  });
}

async function runTests() {
  await setup();
  const teacherDb = testEnv.authenticatedContext(TEACHER_UID).firestore();
  let passed = 0;
  let failed = 0;

  console.log("\n========================================================");
  console.log("   REPRODUCING CLASS 3rd, SUBJECT FIQA PERMISSION_DENIED");
  console.log("========================================================\n");

  // Step 1: Teacher can read students of Class 3rd
  try {
    const studentDoc = await teacherDb.collection("students").doc(STUDENT_1).get();
    if (studentDoc.exists && studentDoc.data().name === "Ali Ahmad") {
      console.log("[PASS] Step 1: Teacher CAN load students in Class 3rd (canTeacherAccessClass succeeds)");
      passed++;
    } else {
      throw new Error("Student document missing");
    }
  } catch (err) {
    console.error("[FAIL] Step 1: Teacher cannot read student:", err);
    failed++;
  }

  // Step 2: Teacher attempts to save marks BEFORE backfilling subjectIds -> MUST FAIL WITH PERMISSION_DENIED
  const markId = `${EXAM_1}_${CLASS_3}_${SUBJ_FIQA}_${STUDENT_1}`;
  try {
    await assertFails(
      teacherDb.collection("marks").doc(markId).set({
        examId: EXAM_1,
        classId: CLASS_3,
        subjectId: SUBJ_FIQA,
        studentId: STUDENT_1,
        teacherId: TEACHER_ID,
        obtainedMarks: 85,
        totalMarks: 100,
        isAbsent: false,
        createdAt: new Date(),
        updatedAt: new Date(),
      })
    );
    console.log("[PASS] Step 2: REPRODUCED: Teacher marks write FAILS with PERMISSION_DENIED because subjectIds is missing from teacherClassAccess");
    passed++;
  } catch (err) {
    console.error("[FAIL] Step 2: Expected PERMISSION_DENIED, but write succeeded or errored unexpectedly:", err);
    failed++;
  }

  // Step 3: Simulate Admin updating teacherClassAccess with subjectIds: ['fiqa']
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await db.collection("teacherClassAccess").doc(`${TEACHER_ID}_${CLASS_3}`).update({
      subjectIds: [SUBJ_FIQA],
      updatedAt: new Date(),
    });
  });
  console.log("\n[ACTION] Backfill applied: Added subjectIds: ['fiqa'] to teacherClassAccess\n");

  // Step 4: Teacher attempts to save marks AFTER subjectIds updated -> MUST SUCCEED!
  try {
    await assertSucceeds(
      teacherDb.collection("marks").doc(markId).set({
        examId: EXAM_1,
        classId: CLASS_3,
        subjectId: SUBJ_FIQA,
        studentId: STUDENT_1,
        teacherId: TEACHER_ID,
        obtainedMarks: 88,
        totalMarks: 100,
        isAbsent: false,
        createdAt: new Date(),
        updatedAt: new Date(),
      })
    );
    console.log("[PASS] Step 4: Teacher CAN successfully create mark after subjectIds backfill!");
    passed++;
  } catch (err) {
    console.error("[FAIL] Step 4: Teacher marks create failed after backfill:", err);
    failed++;
  }

  // Step 5: Teacher attempts to update marks -> MUST SUCCEED!
  try {
    await assertSucceeds(
      teacherDb.collection("marks").doc(markId).update({
        obtainedMarks: 92,
        updatedAt: new Date(),
      })
    );
    console.log("[PASS] Step 5: Teacher CAN successfully update mark after subjectIds backfill!");
    passed++;
  } catch (err) {
    console.error("[FAIL] Step 5: Teacher marks update failed:", err);
    failed++;
  }

  console.log("\n========================================================");
  console.log(`TOTAL: ${passed + failed} | PASSED: ${passed} | FAILED: ${failed}`);
  console.log("========================================================\n");

  await testEnv.cleanup();
  process.exit(failed > 0 ? 1 : 0);
}

runTests();
