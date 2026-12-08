/**
 * Lesson Progress Firestore Security Rules Test Suite
 *
 * Tests:
 *  1.  Admin reads all progress records -> ALLOW
 *  2.  Admin creates valid progress record (docId correct) -> ALLOW
 *  3.  Admin cannot create with wrong docId -> DENY
 *  4.  Admin cannot create with completedLessons > totalLessons -> DENY
 *  5.  Admin cannot create with totalLessons = 0 -> DENY
 *  6.  Admin cannot create with negative completedLessons -> DENY
 *  7.  Admin cannot create with extra unknown fields -> DENY
 *  8.  Admin can update progress (immutable keys preserved) -> ALLOW
 *  9.  Admin cannot update if studentId changes -> DENY
 * 10.  Admin can delete progress -> ALLOW
 * 11.  Teacher reads own class+subject progress -> ALLOW
 * 12.  Teacher cannot read another class's progress -> DENY
 * 13.  Teacher creates valid progress for assigned class+subject -> ALLOW
 * 14.  Teacher cannot create for unassigned class -> DENY
 * 15.  Teacher cannot create with updatedBy != own teacherId -> DENY
 * 16.  Teacher cannot create with completedLessons > totalLessons -> DENY
 * 17.  Teacher updates own class+subject progress -> ALLOW
 * 18.  Teacher cannot update another class's progress -> DENY
 * 19.  Teacher cannot change studentId on update -> DENY
 * 20.  Teacher cannot delete progress -> DENY
 * 21.  Student reads own progress -> ALLOW
 * 22.  Student cannot read another student's progress -> DENY
 * 23.  Student cannot create progress -> DENY
 * 24.  Student cannot update progress -> DENY
 * 25.  Unauthenticated user cannot read or write -> DENY
 */

const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const DEMO_PROJECT_ID = "demo-madrasa-book-sec";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

// --- Auth UIDs ---
const ADMIN_UID = "admin_uid";
const TEACHER_1_UID = "teacher_1_uid";
const TEACHER_1_ID = "teacher_1_id";
const TEACHER_2_UID = "teacher_2_uid";
const TEACHER_2_ID = "teacher_2_id";
const STUDENT_1_UID = "student_1_uid";
const STUDENT_1_ID = "student_1_doc";
const STUDENT_2_UID = "student_2_uid";
const STUDENT_2_ID = "student_2_doc";

// --- Firestore IDs ---
const CLASS_1_ID = "class_1";
const CLASS_2_ID = "class_2";
const SUBJECT_1_ID = "subject_1";
const SUBJECT_2_ID = "subject_2";

// Deterministic doc IDs
const PROGRESS_S1_SUB1 = `${CLASS_1_ID}_${SUBJECT_1_ID}_${STUDENT_1_ID}`;
const PROGRESS_S2_SUB1 = `${CLASS_1_ID}_${SUBJECT_1_ID}_${STUDENT_2_ID}`;
const WRONG_DOC_ID     = "wrong_doc_id";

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

  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();

    // Admin user doc
    await db.collection("users").doc(ADMIN_UID).set({
      role: "admin", isActive: true, name: "Admin",
    });

    // Teacher 1 — assigned to class_1 / subject_1
    await db.collection("users").doc(TEACHER_1_UID).set({
      role: "teacher", isActive: true, teacherId: TEACHER_1_ID,
    });
    await db.collection("teacherClassAccess").doc(`${TEACHER_1_ID}_${CLASS_1_ID}`).set({
      teacherId: TEACHER_1_ID,
      classId: CLASS_1_ID,
      subjectIds: [SUBJECT_1_ID],
      isActive: true,
    });

    // Teacher 2 — assigned to class_2 / subject_2 only
    await db.collection("users").doc(TEACHER_2_UID).set({
      role: "teacher", isActive: true, teacherId: TEACHER_2_ID,
    });
    await db.collection("teacherClassAccess").doc(`${TEACHER_2_ID}_${CLASS_2_ID}`).set({
      teacherId: TEACHER_2_ID,
      classId: CLASS_2_ID,
      subjectIds: [SUBJECT_2_ID],
      isActive: true,
    });

    // Student 1 — class_1
    await db.collection("users").doc(STUDENT_1_UID).set({
      role: "student", isActive: true, studentId: STUDENT_1_ID,
    });
    await db.collection("students").doc(STUDENT_1_ID).set({
      name: "Student One", classId: CLASS_1_ID, isActive: true, accountStatus: "active",
      authUid: STUDENT_1_UID,
    });

    // Student 2 — class_1
    await db.collection("users").doc(STUDENT_2_UID).set({
      role: "student", isActive: true, studentId: STUDENT_2_ID,
    });
    await db.collection("students").doc(STUDENT_2_ID).set({
      name: "Student Two", classId: CLASS_1_ID, isActive: true, accountStatus: "active",
      authUid: STUDENT_2_UID,
    });

    // Existing progress record for Student 1 / Subject 1
    await db.collection("lessonProgress").doc(PROGRESS_S1_SUB1).set({
      studentId: STUDENT_1_ID,
      subjectId: SUBJECT_1_ID,
      classId: CLASS_1_ID,
      completedLessons: 5,
      totalLessons: 20,
      updatedBy: TEACHER_1_ID,
      updatedAt: new Date(),
    });

    // Existing progress record for Student 2 / Subject 1
    await db.collection("lessonProgress").doc(PROGRESS_S2_SUB1).set({
      studentId: STUDENT_2_ID,
      subjectId: SUBJECT_1_ID,
      classId: CLASS_1_ID,
      completedLessons: 10,
      totalLessons: 20,
      updatedBy: TEACHER_1_ID,
      updatedAt: new Date(),
    });
  });
}

async function runTests() {
  await setup();
  console.log("=== Running Lesson Progress Firestore Security Tests ===\n");
  let passed = 0;
  let failed = 0;

  async function check(name, testFn) {
    try {
      await testFn();
      console.log(`  ✔ PASS: ${name}`);
      passed++;
    } catch (err) {
      console.error(`  ✗ FAIL: ${name}`);
      console.error("   ", err.message || err);
      failed++;
    }
  }

  const adminDb    = testEnv.authenticatedContext(ADMIN_UID).firestore();
  const teacher1Db = testEnv.authenticatedContext(TEACHER_1_UID).firestore();
  const teacher2Db = testEnv.authenticatedContext(TEACHER_2_UID).firestore();
  const student1Db = testEnv.authenticatedContext(STUDENT_1_UID).firestore();
  const student2Db = testEnv.authenticatedContext(STUDENT_2_UID).firestore();
  const unauthDb   = testEnv.unauthenticatedContext().firestore();

  const validProgressS1 = {
    studentId: STUDENT_1_ID,
    subjectId: SUBJECT_1_ID,
    classId: CLASS_1_ID,
    completedLessons: 8,
    totalLessons: 20,
    updatedBy: ADMIN_UID,
    updatedAt: new Date(),
  };

  // ── ADMIN TESTS ──────────────────────────────────────────────────────────

  await check("1. Admin reads all progress -> ALLOW", async () => {
    await assertSucceeds(
      adminDb.collection("lessonProgress").get()
    );
  });

  await check("2. Admin creates valid progress (correct docId) -> ALLOW", async () => {
    await assertSucceeds(
      adminDb.collection("lessonProgress").doc(PROGRESS_S1_SUB1).set(validProgressS1)
    );
  });

  await check("3. Admin cannot create with wrong docId -> DENY", async () => {
    await assertFails(
      adminDb.collection("lessonProgress").doc(WRONG_DOC_ID).set(validProgressS1)
    );
  });

  await check("4. Admin cannot create completedLessons > totalLessons -> DENY", async () => {
    await assertFails(
      adminDb.collection("lessonProgress").doc(PROGRESS_S1_SUB1).set({
        ...validProgressS1,
        completedLessons: 25, // > totalLessons 20
      })
    );
  });

  await check("5. Admin cannot create totalLessons = 0 -> DENY", async () => {
    await assertFails(
      adminDb.collection("lessonProgress").doc(PROGRESS_S1_SUB1).set({
        ...validProgressS1,
        totalLessons: 0,
      })
    );
  });

  await check("6. Admin cannot create negative completedLessons -> DENY", async () => {
    await assertFails(
      adminDb.collection("lessonProgress").doc(PROGRESS_S1_SUB1).set({
        ...validProgressS1,
        completedLessons: -1,
      })
    );
  });

  await check("7. Admin cannot create with extra unknown field -> DENY", async () => {
    await assertFails(
      adminDb.collection("lessonProgress").doc(PROGRESS_S1_SUB1).set({
        ...validProgressS1,
        extraField: "not allowed",
      })
    );
  });

  await check("8. Admin updates progress (immutable keys preserved) -> ALLOW", async () => {
    await assertSucceeds(
      adminDb.collection("lessonProgress").doc(PROGRESS_S1_SUB1).set({
        studentId: STUDENT_1_ID,
        subjectId: SUBJECT_1_ID,
        classId: CLASS_1_ID,
        completedLessons: 12,
        totalLessons: 20,
        updatedBy: ADMIN_UID,
        updatedAt: new Date(),
      })
    );
  });

  await check("9. Admin cannot update if studentId changes -> DENY", async () => {
    await assertFails(
      adminDb.collection("lessonProgress").doc(PROGRESS_S1_SUB1).update({
        studentId: STUDENT_2_ID, // immutable field change
        completedLessons: 15,
        updatedAt: new Date(),
        updatedBy: ADMIN_UID,
      })
    );
  });

  await check("10. Admin deletes progress -> ALLOW", async () => {
    // Use a temporary doc
    const tmpId = `${CLASS_1_ID}_${SUBJECT_1_ID}_temp_student`;
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await ctx.firestore().collection("lessonProgress").doc(tmpId).set({
        studentId: "temp_student", subjectId: SUBJECT_1_ID, classId: CLASS_1_ID,
        completedLessons: 0, totalLessons: 10, updatedBy: ADMIN_UID, updatedAt: new Date(),
      });
    });
    await assertSucceeds(
      adminDb.collection("lessonProgress").doc(tmpId).delete()
    );
  });

  // ── TEACHER TESTS ────────────────────────────────────────────────────────

  await check("11. Teacher reads progress for assigned class+subject -> ALLOW", async () => {
    await assertSucceeds(
      teacher1Db.collection("lessonProgress").doc(PROGRESS_S1_SUB1).get()
    );
  });

  await check("11a. Teacher queries progress by assigned classId AND subjectId -> ALLOW", async () => {
    await assertSucceeds(
      teacher1Db.collection("lessonProgress")
        .where("classId", "==", CLASS_1_ID)
        .where("subjectId", "==", SUBJECT_1_ID)
        .get()
    );
  });

  await check("11b. Teacher cannot query progress by classId only (unscoped subject) -> DENY", async () => {
    await assertFails(
      teacher1Db.collection("lessonProgress")
        .where("classId", "==", CLASS_1_ID)
        .get()
    );
  });

  await check("12. Teacher cannot read progress for unassigned class -> DENY", async () => {
    // Teacher 2 tries to read Teacher 1's progress record
    await assertFails(
      teacher2Db.collection("lessonProgress").doc(PROGRESS_S1_SUB1).get()
    );
  });

  await check("13. Teacher creates valid progress for assigned class+subject -> ALLOW", async () => {
    // Create a new doc for a new student slot
    const newId = `${CLASS_1_ID}_${SUBJECT_1_ID}_${STUDENT_2_ID}`;
    await assertSucceeds(
      teacher1Db.collection("lessonProgress").doc(newId).set({
        studentId: STUDENT_2_ID,
        subjectId: SUBJECT_1_ID,
        classId: CLASS_1_ID,
        completedLessons: 3,
        totalLessons: 20,
        updatedBy: TEACHER_1_ID,
        updatedAt: new Date(),
      })
    );
  });

  await check("14. Teacher cannot create for unassigned class -> DENY", async () => {
    const badId = `${CLASS_1_ID}_${SUBJECT_1_ID}_${STUDENT_1_ID}`;
    await assertFails(
      teacher2Db.collection("lessonProgress").doc(badId).set({
        studentId: STUDENT_1_ID,
        subjectId: SUBJECT_1_ID,
        classId: CLASS_1_ID,
        completedLessons: 3,
        totalLessons: 20,
        updatedBy: TEACHER_2_ID,
        updatedAt: new Date(),
      })
    );
  });

  await check("15. Teacher cannot create with updatedBy != own teacherId -> DENY", async () => {
    await assertFails(
      teacher1Db.collection("lessonProgress").doc(PROGRESS_S1_SUB1).set({
        studentId: STUDENT_1_ID,
        subjectId: SUBJECT_1_ID,
        classId: CLASS_1_ID,
        completedLessons: 3,
        totalLessons: 20,
        updatedBy: "someone_else",
        updatedAt: new Date(),
      })
    );
  });

  await check("16. Teacher cannot create completedLessons > totalLessons -> DENY", async () => {
    await assertFails(
      teacher1Db.collection("lessonProgress").doc(PROGRESS_S1_SUB1).set({
        studentId: STUDENT_1_ID,
        subjectId: SUBJECT_1_ID,
        classId: CLASS_1_ID,
        completedLessons: 99,
        totalLessons: 20,
        updatedBy: TEACHER_1_ID,
        updatedAt: new Date(),
      })
    );
  });

  await check("17. Teacher updates own class+subject progress -> ALLOW", async () => {
    await assertSucceeds(
      teacher1Db.collection("lessonProgress").doc(PROGRESS_S1_SUB1).set({
        studentId: STUDENT_1_ID,
        subjectId: SUBJECT_1_ID,
        classId: CLASS_1_ID,
        completedLessons: 14,
        totalLessons: 20,
        updatedBy: TEACHER_1_ID,
        updatedAt: new Date(),
      })
    );
  });

  await check("18. Teacher cannot update another class's progress -> DENY", async () => {
    await assertFails(
      teacher2Db.collection("lessonProgress").doc(PROGRESS_S1_SUB1).set({
        studentId: STUDENT_1_ID,
        subjectId: SUBJECT_1_ID,
        classId: CLASS_1_ID,
        completedLessons: 14,
        totalLessons: 20,
        updatedBy: TEACHER_2_ID,
        updatedAt: new Date(),
      })
    );
  });

  await check("19. Teacher cannot change studentId on update -> DENY", async () => {
    await assertFails(
      teacher1Db.collection("lessonProgress").doc(PROGRESS_S1_SUB1).update({
        studentId: STUDENT_2_ID,
        completedLessons: 15,
        updatedBy: TEACHER_1_ID,
        updatedAt: new Date(),
      })
    );
  });

  await check("20. Teacher cannot delete progress -> DENY", async () => {
    await assertFails(
      teacher1Db.collection("lessonProgress").doc(PROGRESS_S1_SUB1).delete()
    );
  });

  // ── STUDENT TESTS ────────────────────────────────────────────────────────

  await check("21. Student reads own progress -> ALLOW", async () => {
    await assertSucceeds(
      student1Db.collection("lessonProgress").doc(PROGRESS_S1_SUB1).get()
    );
  });

  await check("22. Student cannot read another student's progress -> DENY", async () => {
    await assertFails(
      student1Db.collection("lessonProgress").doc(PROGRESS_S2_SUB1).get()
    );
  });

  await check("23. Student cannot create progress -> DENY", async () => {
    await assertFails(
      student1Db.collection("lessonProgress").doc(PROGRESS_S1_SUB1).set({
        studentId: STUDENT_1_ID,
        subjectId: SUBJECT_1_ID,
        classId: CLASS_1_ID,
        completedLessons: 5,
        totalLessons: 20,
        updatedBy: STUDENT_1_ID,
        updatedAt: new Date(),
      })
    );
  });

  await check("24. Student cannot update progress -> DENY", async () => {
    await assertFails(
      student1Db.collection("lessonProgress").doc(PROGRESS_S1_SUB1).update({
        completedLessons: 10,
        updatedAt: new Date(),
        updatedBy: STUDENT_1_ID,
      })
    );
  });

  // ── UNAUTHENTICATED ──────────────────────────────────────────────────────

  await check("25. Unauthenticated cannot read or write -> DENY", async () => {
    await assertFails(
      unauthDb.collection("lessonProgress").doc(PROGRESS_S1_SUB1).get()
    );
    await assertFails(
      unauthDb.collection("lessonProgress").doc(PROGRESS_S1_SUB1).set({
        studentId: STUDENT_1_ID,
        subjectId: SUBJECT_1_ID,
        classId: CLASS_1_ID,
        completedLessons: 5,
        totalLessons: 20,
        updatedBy: "anon",
        updatedAt: new Date(),
      })
    );
  });

  // ── SUMMARY ──────────────────────────────────────────────────────────────
  console.log(`\n=== Results: ${passed} passed, ${failed} failed ===`);
  if (testEnv) await testEnv.cleanup();
  if (failed > 0) process.exit(1);
}

runTests().catch((err) => {
  console.error("Unexpected error:", err);
  process.exit(1);
});

