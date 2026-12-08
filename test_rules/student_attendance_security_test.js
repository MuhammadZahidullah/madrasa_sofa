/**
 * Student Attendance Security Rules Test Suite
 *
 * Verifies:
 *  1. Student reads own attendance record -> ALLOW
 *  2. Student queries own attendance records (where studentId == ownId) -> ALLOW
 *  3. Student cannot read another student's attendance record -> DENY
 *  4. Student cannot query collection without studentId filter -> DENY
 *  5. Student cannot query another student's attendance records -> DENY
 *  6. Student cannot create an attendance record -> DENY
 *  7. Student cannot update an attendance record -> DENY
 *  8. Student cannot delete an attendance record -> DENY
 *  9. Unauthenticated user cannot read attendance records -> DENY
 * 10. Unauthenticated user cannot write attendance records -> DENY
 * 11. Admin can read all attendance records -> ALLOW
 * 12. Teacher reads attendance for assigned class -> ALLOW
 * 13. Teacher cannot read attendance for unassigned class -> DENY
 */

const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const DEMO_PROJECT_ID = "demo-madrasa-attendance-sec";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

const ADMIN_UID = "admin_uid";
const TEACHER_1_UID = "teacher_1_uid";
const TEACHER_1_ID = "teacher_1_id";
const TEACHER_2_UID = "teacher_2_uid";
const TEACHER_2_ID = "teacher_2_id";
const STUDENT_1_UID = "student_1_uid";
const STUDENT_1_ID = "student_1_doc";
const STUDENT_2_UID = "student_2_uid";
const STUDENT_2_ID = "student_2_doc";

const CLASS_1_ID = "class_1";
const CLASS_2_ID = "class_2";

const ATTENDANCE_S1_C1 = `${CLASS_1_ID}_${STUDENT_1_ID}_2026-11-01`;
const ATTENDANCE_S2_C1 = `${CLASS_1_ID}_${STUDENT_2_ID}_2026-11-01`;
const ATTENDANCE_S2_C2 = `${CLASS_2_ID}_${STUDENT_2_ID}_2026-11-01`;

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

    // 1. Users
    await db.collection("users").doc(ADMIN_UID).set({
      role: "admin", isActive: true, name: "Admin",
    });

    await db.collection("users").doc(TEACHER_1_UID).set({
      role: "teacher", isActive: true, teacherId: TEACHER_1_ID,
    });
    await db.collection("teacherClassAccess").doc(`${TEACHER_1_ID}_${CLASS_1_ID}`).set({
      teacherId: TEACHER_1_ID, classId: CLASS_1_ID, subjectIds: ["sub_1"], isActive: true,
    });

    await db.collection("users").doc(TEACHER_2_UID).set({
      role: "teacher", isActive: true, teacherId: TEACHER_2_ID,
    });
    await db.collection("teacherClassAccess").doc(`${TEACHER_2_ID}_${CLASS_2_ID}`).set({
      teacherId: TEACHER_2_ID, classId: CLASS_2_ID, subjectIds: ["sub_1"], isActive: true,
    });

    await db.collection("users").doc(STUDENT_1_UID).set({
      role: "student", isActive: true, studentId: STUDENT_1_ID,
    });
    await db.collection("users").doc(STUDENT_2_UID).set({
      role: "student", isActive: true, studentId: STUDENT_2_ID,
    });

    // 2. Students documents
    await db.collection("students").doc(STUDENT_1_ID).set({
      name: "Student 1", classId: CLASS_1_ID, isActive: true,
    });
    await db.collection("students").doc(STUDENT_2_ID).set({
      name: "Student 2", classId: CLASS_1_ID, isActive: true,
    });

    // 3. Existing attendance records
    const now = new Date();
    await db.collection("attendance").doc(ATTENDANCE_S1_C1).set({
      id: ATTENDANCE_S1_C1,
      studentId: STUDENT_1_ID,
      classId: CLASS_1_ID,
      teacherId: TEACHER_1_ID,
      dateKey: "2026-11-01",
      status: "present",
      createdAt: now,
      updatedAt: now,
    });

    await db.collection("attendance").doc(ATTENDANCE_S2_C1).set({
      id: ATTENDANCE_S2_C1,
      studentId: STUDENT_2_ID,
      classId: CLASS_1_ID,
      teacherId: TEACHER_1_ID,
      dateKey: "2026-11-01",
      status: "absent",
      createdAt: now,
      updatedAt: now,
    });

    await db.collection("attendance").doc(ATTENDANCE_S2_C2).set({
      id: ATTENDANCE_S2_C2,
      studentId: STUDENT_2_ID,
      classId: CLASS_2_ID,
      teacherId: TEACHER_2_ID,
      dateKey: "2026-11-01",
      status: "present",
      createdAt: now,
      updatedAt: now,
    });
  });
}

async function runTests() {
  await setup();
  console.log("Starting Student Attendance Security Rules Tests...\n");

  let passed = 0;
  let failed = 0;

  async function test(name, fn) {
    try {
      await fn();
      console.log(`PASS: ${name}`);
      passed++;
    } catch (err) {
      console.error(`FAIL: ${name}`);
      console.error(err);
      failed++;
    }
  }

  const s1Db = testEnv.authenticatedContext(STUDENT_1_UID).firestore();
  const s2Db = testEnv.authenticatedContext(STUDENT_2_UID).firestore();
  const t1Db = testEnv.authenticatedContext(TEACHER_1_UID).firestore();
  const adminDb = testEnv.authenticatedContext(ADMIN_UID).firestore();
  const anonDb = testEnv.unauthenticatedContext().firestore();

  // 1. Student reads own record
  await test("1. Student reads own attendance record -> ALLOW", async () => {
    await assertSucceeds(s1Db.collection("attendance").doc(ATTENDANCE_S1_C1).get());
  });

  // 2. Student queries own attendance records
  await test("2. Student queries own attendance (where studentId == ownId) -> ALLOW", async () => {
    await assertSucceeds(
      s1Db.collection("attendance").where("studentId", "==", STUDENT_1_ID).get()
    );
  });

  // 3. Student reads another student's record
  await test("3. Student cannot read another student's attendance record -> DENY", async () => {
    await assertFails(s1Db.collection("attendance").doc(ATTENDANCE_S2_C1).get());
  });

  // 4. Student queries collection without studentId filter
  await test("4. Student cannot query collection without studentId filter -> DENY", async () => {
    await assertFails(s1Db.collection("attendance").get());
  });

  // 5. Student queries another student's attendance
  await test("5. Student cannot query another student's attendance records -> DENY", async () => {
    await assertFails(
      s1Db.collection("attendance").where("studentId", "==", STUDENT_2_ID).get()
    );
  });

  // 6. Student creates attendance record
  await test("6. Student cannot create an attendance record -> DENY", async () => {
    const now = new Date();
    await assertFails(
      s1Db.collection("attendance").doc(`${CLASS_1_ID}_${STUDENT_1_ID}_2026-11-02`).set({
        id: `${CLASS_1_ID}_${STUDENT_1_ID}_2026-11-02`,
        studentId: STUDENT_1_ID,
        classId: CLASS_1_ID,
        teacherId: TEACHER_1_ID,
        dateKey: "2026-11-02",
        status: "present",
        createdAt: now,
        updatedAt: now,
      })
    );
  });

  // 7. Student updates attendance record
  await test("7. Student cannot update an attendance record -> DENY", async () => {
    await assertFails(
      s1Db.collection("attendance").doc(ATTENDANCE_S1_C1).update({
        status: "absent",
      })
    );
  });

  // 8. Student deletes attendance record
  await test("8. Student cannot delete an attendance record -> DENY", async () => {
    await assertFails(s1Db.collection("attendance").doc(ATTENDANCE_S1_C1).delete());
  });

  // 9. Unauthenticated read
  await test("9. Unauthenticated user cannot read attendance records -> DENY", async () => {
    await assertFails(anonDb.collection("attendance").doc(ATTENDANCE_S1_C1).get());
  });

  // 10. Unauthenticated write
  await test("10. Unauthenticated user cannot write attendance records -> DENY", async () => {
    const now = new Date();
    await assertFails(
      anonDb.collection("attendance").doc(`${CLASS_1_ID}_${STUDENT_1_ID}_2026-11-03`).set({
        id: `${CLASS_1_ID}_${STUDENT_1_ID}_2026-11-03`,
        studentId: STUDENT_1_ID,
        classId: CLASS_1_ID,
        teacherId: TEACHER_1_ID,
        dateKey: "2026-11-03",
        status: "present",
        createdAt: now,
        updatedAt: now,
      })
    );
  });

  // 11. Admin reads all
  await test("11. Admin can read all attendance records -> ALLOW", async () => {
    await assertSucceeds(adminDb.collection("attendance").get());
  });

  // 12. Teacher reads assigned class
  await test("12. Teacher reads attendance for assigned class -> ALLOW", async () => {
    await assertSucceeds(
      t1Db.collection("attendance").where("classId", "==", CLASS_1_ID).get()
    );
  });

  // 13. Teacher reads unassigned class
  await test("13. Teacher cannot read attendance for unassigned class -> DENY", async () => {
    await assertFails(
      t1Db.collection("attendance").where("classId", "==", CLASS_2_ID).get()
    );
  });

  console.log(`\nResults: ${passed} passed, ${failed} failed\n`);
  await testEnv.cleanup();
  process.exit(failed > 0 ? 1 : 0);
}

runTests().catch((e) => {
  console.error("Test runner failed:", e);
  process.exit(1);
});

