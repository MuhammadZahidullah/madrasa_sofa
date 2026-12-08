/**
 * Phase 1: Marks Authorization Security Test against Firestore Emulator
 * 
 * Verifies:
 * 1. Assigned class + subject -> allowed.
 * 2. Assigned class + unassigned subject -> denied.
 * 3. Unassigned class -> denied.
 * 4. Removed subject assignment -> denied.
 * 5. Inactive teacher -> denied.
 * 6. Existing class attendance -> still allowed (both with and without subjectIds).
 * 7. Teacher cannot modify authorization indexes (teacherClassAccess).
 */

const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const DEMO_PROJECT_ID = "demo-madrasa-marks-auth";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

const ADMIN_UID = "admin_auth_uid";

const TEACHER_NAVEED_UID = "teacher_naveed_uid";
const TEACHER_NAVEED_ID = "teacher_naveed_doc";

const TEACHER_INACTIVE_UID = "teacher_inactive_uid";
const TEACHER_INACTIVE_ID = "teacher_inactive_doc";

const TEACHER_LEGACY_UID = "teacher_legacy_uid";
const TEACHER_LEGACY_ID = "teacher_legacy_doc";

const CLASS_1 = "class_1";
const CLASS_2 = "class_2";

const SUBJ_QURAN = "subj_quran";
const SUBJ_HADITH = "subj_hadith";
const SUBJ_MATH = "subj_math";

const STUDENT_1 = "student_1";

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

  // Seed baseline users & access docs with security rules disabled
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();

    // 1. Admin
    await db.collection("users").doc(ADMIN_UID).set({
      uid: ADMIN_UID,
      role: "admin",
      isActive: true,
    });

    // 2. Active Teacher Naveed (assigned class_1 with Quran and Hadith)
    await db.collection("users").doc(TEACHER_NAVEED_UID).set({
      uid: TEACHER_NAVEED_UID,
      role: "teacher",
      isActive: true,
      teacherId: TEACHER_NAVEED_ID,
    });
    await db.collection("teachers").doc(TEACHER_NAVEED_ID).set({
      name: "Naveed",
      isActive: true,
      authUid: TEACHER_NAVEED_UID,
    });
    await db.collection("teacherClassAccess").doc(`${TEACHER_NAVEED_ID}_${CLASS_1}`).set({
      teacherId: TEACHER_NAVEED_ID,
      classId: CLASS_1,
      subjectIds: [SUBJ_QURAN, SUBJ_HADITH],
      isActive: true,
      updatedAt: new Date(),
    });

    // 3. Inactive Teacher Tariq (assigned class_1 with Quran, but account isActive: false)
    await db.collection("users").doc(TEACHER_INACTIVE_UID).set({
      uid: TEACHER_INACTIVE_UID,
      role: "teacher",
      isActive: false, // Inactive
      teacherId: TEACHER_INACTIVE_ID,
    });
    await db.collection("teachers").doc(TEACHER_INACTIVE_ID).set({
      name: "Tariq",
      isActive: false,
      authUid: TEACHER_INACTIVE_UID,
    });
    await db.collection("teacherClassAccess").doc(`${TEACHER_INACTIVE_ID}_${CLASS_1}`).set({
      teacherId: TEACHER_INACTIVE_ID,
      classId: CLASS_1,
      subjectIds: [SUBJ_QURAN],
      isActive: true,
      updatedAt: new Date(),
    });

    // 4. Legacy Teacher (active, assigned class_1, but NO subjectIds field yet)
    await db.collection("users").doc(TEACHER_LEGACY_UID).set({
      uid: TEACHER_LEGACY_UID,
      role: "teacher",
      isActive: true,
      teacherId: TEACHER_LEGACY_ID,
    });
    await db.collection("teachers").doc(TEACHER_LEGACY_ID).set({
      name: "Legacy Teacher",
      isActive: true,
      authUid: TEACHER_LEGACY_UID,
    });
    await db.collection("teacherClassAccess").doc(`${TEACHER_LEGACY_ID}_${CLASS_1}`).set({
      teacherId: TEACHER_LEGACY_ID,
      classId: CLASS_1,
      // No subjectIds field!
      isActive: true,
      updatedAt: new Date(),
    });

    // 5. Student in class_1
    await db.collection("students").doc(STUDENT_1).set({
      name: "Student One",
      fatherName: "Father",
      classId: CLASS_1,
      rollNumber: "001",
      isActive: true,
    });
  });
}

async function runTests() {
  let passed = 0;
  let failed = 0;

  async function check(desc, fn) {
    try {
      await fn();
      console.log(`[PASS] ${desc}`);
      passed++;
    } catch (e) {
      console.error(`[FAIL] ${desc}: ${e.message}`);
      failed++;
    }
  }

  const naveedDb = testEnv.authenticatedContext(TEACHER_NAVEED_UID).firestore();
  const inactiveDb = testEnv.authenticatedContext(TEACHER_INACTIVE_UID).firestore();
  const legacyDb = testEnv.authenticatedContext(TEACHER_LEGACY_UID).firestore();

  console.log("\n========================================================");
  console.log("   MARKS & RESULTS PHASE 1 SECURITY TEST SUITE");
  console.log("========================================================\n");

  // 1. Assigned class + subject -> allowed
  await check("1. Assigned class + subject -> allowed", async () => {
    const markId = `exam_2026_midterm_${CLASS_1}_${SUBJ_QURAN}_${STUDENT_1}`;
    await assertSucceeds(
      naveedDb.collection("marks").doc(markId).set({
        examId: "exam_2026_midterm",
        classId: CLASS_1,
        subjectId: SUBJ_QURAN,
        studentId: STUDENT_1,
        teacherId: TEACHER_NAVEED_ID,
        obtainedMarks: 95,
        totalMarks: 100,
      })
    );
  });

  // 2. Assigned class + unassigned subject -> denied
  await check("2. Assigned class + unassigned subject -> denied", async () => {
    const markId = `exam_2026_midterm_${CLASS_1}_${SUBJ_MATH}_${STUDENT_1}`;
    await assertFails(
      naveedDb.collection("marks").doc(markId).set({
        examId: "exam_2026_midterm",
        classId: CLASS_1,
        subjectId: SUBJ_MATH, // Math is NOT in Naveed's subjectIds
        studentId: STUDENT_1,
        teacherId: TEACHER_NAVEED_ID,
        obtainedMarks: 90,
        totalMarks: 100,
      })
    );
  });

  // 3. Unassigned class -> denied
  await check("3. Unassigned class -> denied", async () => {
    const markId = `exam_2026_midterm_${CLASS_2}_${SUBJ_QURAN}_student_in_class_2`;
    await assertFails(
      naveedDb.collection("marks").doc(markId).set({
        examId: "exam_2026_midterm",
        classId: CLASS_2, // Class 2 is NOT assigned to Naveed
        subjectId: SUBJ_QURAN,
        studentId: "student_in_class_2",
        teacherId: TEACHER_NAVEED_ID,
        obtainedMarks: 85,
        totalMarks: 100,
      })
    );
  });

  // 4. Removed subject assignment -> denied
  await check("4. Removed subject assignment -> denied", async () => {
    // Admin revokes Hadith from Naveed's access document
    await testEnv.withSecurityRulesDisabled(async (context) => {
      const db = context.firestore();
      await db.collection("teacherClassAccess").doc(`${TEACHER_NAVEED_ID}_${CLASS_1}`).set({
        teacherId: TEACHER_NAVEED_ID,
        classId: CLASS_1,
        subjectIds: [SUBJ_QURAN], // Hadith removed!
        isActive: true,
        updatedAt: new Date(),
      });
    });

    // Now trying to write Hadith marks must fail
    const revokedMarkId = `exam_2026_midterm_${CLASS_1}_${SUBJ_HADITH}_${STUDENT_1}`;
    await assertFails(
      naveedDb.collection("marks").doc(revokedMarkId).set({
        examId: "exam_2026_midterm",
        classId: CLASS_1,
        subjectId: SUBJ_HADITH, // Revoked!
        studentId: STUDENT_1,
        teacherId: TEACHER_NAVEED_ID,
        obtainedMarks: 80,
        totalMarks: 100,
      })
    );

    // But Quran is still allowed
    const quranMarkId = `exam_2026_midterm_${CLASS_1}_${SUBJ_QURAN}_${STUDENT_1}`;
    await assertSucceeds(
      naveedDb.collection("marks").doc(quranMarkId).set({
        examId: "exam_2026_midterm",
        classId: CLASS_1,
        subjectId: SUBJ_QURAN,
        studentId: STUDENT_1,
        teacherId: TEACHER_NAVEED_ID,
        obtainedMarks: 98,
        totalMarks: 100,
      })
    );
  });

  // 5. Inactive teacher -> denied
  await check("5. Inactive teacher -> denied", async () => {
    await assertFails(
      inactiveDb.collection("marks").doc("mark_106").set({
        examId: "exam_2026_midterm",
        classId: CLASS_1,
        subjectId: SUBJ_QURAN,
        studentId: STUDENT_1,
        teacherId: TEACHER_INACTIVE_ID,
        obtainedMarks: 75,
        totalMarks: 100,
      })
    );
  });

  // 6. Existing class attendance -> still allowed (for both updated and legacy teachers)
  await check("6a. Existing class attendance for teacher with subjectIds -> allowed", async () => {
    await assertSucceeds(
      naveedDb.collection("attendance").doc(`${CLASS_1}_${STUDENT_1}_2026-10-27`).set({
        classId: CLASS_1,
        studentId: STUDENT_1,
        teacherId: TEACHER_NAVEED_ID,
        dateKey: "2026-10-27",
        status: "present",
        createdAt: new Date(),
        updatedAt: new Date(),
      })
    );
  });

  await check("6b. Existing class attendance for legacy teacher (no subjectIds) -> allowed", async () => {
    await assertSucceeds(
      legacyDb.collection("attendance").doc(`${CLASS_1}_${STUDENT_1}_2026-10-28`).set({
        classId: CLASS_1,
        studentId: STUDENT_1,
        teacherId: TEACHER_LEGACY_ID,
        dateKey: "2026-10-28",
        status: "present",
        createdAt: new Date(),
        updatedAt: new Date(),
      })
    );
  });

  await check("6c. Legacy teacher (no subjectIds) trying to write marks -> safely denied (no crash)", async () => {
    await assertFails(
      legacyDb.collection("marks").doc("mark_107").set({
        examId: "exam_2026_midterm",
        classId: CLASS_1,
        subjectId: SUBJ_QURAN,
        studentId: STUDENT_1,
        teacherId: TEACHER_LEGACY_ID,
        obtainedMarks: 70,
        totalMarks: 100,
      })
    );
  });

  // 7. Teacher cannot modify authorization indexes
  await check("7a. Teacher cannot create/modify teacherClassAccess", async () => {
    await assertFails(
      naveedDb.collection("teacherClassAccess").doc(`${TEACHER_NAVEED_ID}_${CLASS_2}`).set({
        teacherId: TEACHER_NAVEED_ID,
        classId: CLASS_2,
        subjectIds: [SUBJ_MATH],
        isActive: true,
      })
    );
  });

  await check("7b. Teacher cannot elevate permissions on existing teacherClassAccess", async () => {
    await assertFails(
      naveedDb.collection("teacherClassAccess").doc(`${TEACHER_NAVEED_ID}_${CLASS_1}`).update({
        subjectIds: [SUBJ_QURAN, SUBJ_HADITH, SUBJ_MATH],
      })
    );
  });

  await check("7c. Teacher cannot delete teacherClassAccess", async () => {
    await assertFails(
      naveedDb.collection("teacherClassAccess").doc(`${TEACHER_NAVEED_ID}_${CLASS_1}`).delete()
    );
  });

  console.log("\n--------------------------------------------------------");
  console.log(`Results: ${passed} passed, ${failed} failed`);
  console.log("--------------------------------------------------------\n");

  await testEnv.cleanup();
  if (failed > 0) {
    process.exit(1);
  }
}

setup().then(runTests).catch((err) => {
  console.error("Test execution error:", err);
  process.exit(1);
});
