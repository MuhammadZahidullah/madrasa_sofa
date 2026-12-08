/**
 * Isolated Teacher-Creation Emulator Test
 * Verifies atomic batch write for teacher creation with existsAfter/getAfter.
 */
const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const DEMO_PROJECT_ID = "demo-madrasa-teacher-creation";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

const INST_A = "inst_a";
const INST_B = "inst_b";
const ADMIN_A_UID = "admin_a_uid";
const TEACHER_A_UID = "teacher_a_uid";
const TEACHER_A_ID = "teacher_a_doc";
const CLASS_A_ID = "class_a_doc";
const SUBJECT_A_ID = "subject_a_doc";
const CLASS_B_ID = "class_b_doc";
const TEACHER_B_ID = "teacher_b_doc";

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

    await db.collection("users").doc(ADMIN_A_UID).set({
      role: "admin",
      isActive: true,
      institutionId: INST_A,
    });

    await db.collection("users").doc(TEACHER_A_UID).set({
      role: "teacher",
      isActive: true,
      teacherId: TEACHER_A_ID,
      institutionId: INST_A,
    });

    await db.collection("classes").doc(CLASS_A_ID).set({
      name: "Class 1st",
      institutionId: INST_A,
    });

    await db.collection("classes").doc(CLASS_B_ID).set({
      name: "Class 2nd Foreign",
      institutionId: INST_B,
    });

    await db.collection("subjects").doc(SUBJECT_A_ID).set({
      name: "Quran",
      institutionId: INST_A,
    });

    await db.collection("teachers").doc(TEACHER_B_ID).set({
      name: "Teacher B",
      institutionId: INST_B,
      isActive: true,
    });
  });
}

async function run() {
  await setup();
  console.log("Environment initialized. Running teacher-creation tests...\n");

  const adminADb = testEnv.authenticatedContext(ADMIN_A_UID, {
    email: "admin_a@madrasa.org",
  }).firestore();

  const teacherADb = testEnv.authenticatedContext(TEACHER_A_UID, {
    email: "teacher_a@madrasa.org",
  }).firestore();

  let passed = 0;
  let failed = 0;

  async function test(name, fn, shouldSucceed) {
    try {
      if (shouldSucceed) {
        await assertSucceeds(fn());
      } else {
        await assertFails(fn());
      }
      console.log(`[PASS] ${name}`);
      passed++;
    } catch (e) {
      console.error(`[FAIL] ${name}:`, e.message);
      failed++;
    }
  }

  // 1. Admin A creates teacher + user + teachingAssignment + teacherClassAccess in atomic batch
  await test("1. Admin creates teacher with assignments in an atomic batch (existsAfter / getAfter)", async () => {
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
  }, true);

  // 2. Admin cannot create batch referencing foreign teacher institutionId
  await test("2. Admin cannot create teaching assignment in atomic batch with foreign teacher institutionId", async () => {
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
  }, false);

  // 3. Admin cannot create batch with foreign class
  await test("3. Admin cannot create teaching assignment in atomic batch with foreign class", async () => {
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
  }, false);

  // 4. Non-admin (teacher) cannot create teacher creation batch
  await test("4. Non-admin cannot create teacher creation batch", async () => {
    const newTeacherId = "teacher_unauth_batch";
    const batch = teacherADb.batch();

    batch.set(teacherADb.collection("teachers").doc(newTeacherId), {
      name: "Unauth Teacher",
      fatherName: "Father",
      isActive: true,
      institutionId: INST_A,
    });

    return batch.commit();
  }, false);

  await testEnv.cleanup();
  console.log(`\nTeacher Creation Test Summary: ${passed} passed, ${failed} failed.`);
  if (failed > 0) process.exit(1);
}

run().catch((e) => {
  console.error("Test execution error:", e);
  process.exit(1);
});

