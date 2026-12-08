/**
 * Security Verification Test against Firestore Emulator
 * Tests:
 * 1. Admin batch write to teachers, users, teachingAssignments, teacherClassAccess.
 * 2. Non-admin / student / unauthenticated role tampering blocked.
 * 3. User overwrite protection on role, teacherId, authUid.
 * 4. Teacher self-assignment and unauthorized access blocked.
 */

const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const DEMO_PROJECT_ID = "demo-madrasa-sofa-security";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

const ADMIN_UID = "admin_auth_uid";
const TEACHER_UID = "teacher_naveed_uid";
const TEACHER_ID = "teacher_naveed_doc";
const STUDENT_UID = "student_auth_uid";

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

  // Seed baseline users with security rules disabled
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();

    // 1. Admin user
    await db.collection("users").doc(ADMIN_UID).set({
      uid: ADMIN_UID,
      name: "Admin User",
      email: "admin@madrasa.org",
      role: "admin",
      isActive: true,
    });

    // 2. Regular active teacher (Naveed)
    await db.collection("users").doc(TEACHER_UID).set({
      uid: TEACHER_UID,
      name: "Naveed Teacher",
      email: "naveed@madrasa.org",
      role: "teacher",
      isActive: true,
      teacherId: TEACHER_ID,
    });
    await db.collection("teachers").doc(TEACHER_ID).set({
      name: "Naveed",
      fatherName: "Father",
      isActive: true,
      authUid: TEACHER_UID,
      email: "naveed@madrasa.org",
    });

    // 3. Regular student
    await db.collection("users").doc(STUDENT_UID).set({
      uid: STUDENT_UID,
      name: "Student Alpha",
      email: "student@madrasa.org",
      role: "student",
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

  const adminDb = testEnv.authenticatedContext(ADMIN_UID).firestore();
  const teacherDb = testEnv.authenticatedContext(TEACHER_UID).firestore();
  const studentDb = testEnv.authenticatedContext(STUDENT_UID).firestore();
  const unauthDb = testEnv.unauthenticatedContext().firestore();

  console.log("\n=== 1. ADMIN BATCH WRITE PERMISSIONS ===");

  await check("Admin can perform batch write across teachers, users, assignments, and class access", async () => {
    const newTeacherId = "new_teacher_101";
    const newAuthUid = "new_auth_uid_101";
    const classId = "class_1";

    const batch = adminDb.batch();

    // 1. teachers/{teacherId}
    batch.set(adminDb.collection("teachers").doc(newTeacherId), {
      name: "Bilal Ahmad",
      fatherName: "Tariq Ahmad",
      phone: "03001234567",
      isActive: true,
      authUid: newAuthUid,
      email: "bilal@madrasa.org",
      createdAt: new Date(),
    });

    // 2. users/{authUid}
    batch.set(adminDb.collection("users").doc(newAuthUid), {
      uid: newAuthUid,
      name: "Bilal Ahmad",
      email: "bilal@madrasa.org",
      role: "teacher",
      isActive: true,
      teacherId: newTeacherId,
    });

    // 3. teachingAssignments
    const assignDoc = adminDb.collection("teachingAssignments").doc("assignment_101");
    batch.set(assignDoc, {
      teacherId: newTeacherId,
      classId: classId,
      subjectId: "subj_1",
      isActive: true,
      createdAt: new Date(),
    });

    // 4. teacherClassAccess
    const accessDoc = adminDb.collection("teacherClassAccess").doc(`${newTeacherId}_${classId}`);
    batch.set(accessDoc, {
      teacherId: newTeacherId,
      classId: classId,
      isActive: true,
      updatedAt: new Date(),
    });

    await assertSucceeds(batch.commit());
  });

  console.log("\n=== 2. UNAUTHENTICATED & STUDENT BLOCK CHECKS ===");

  await check("Unauthenticated user cannot create users/{authUid}", async () => {
    await assertFails(unauthDb.collection("users").doc("fake_uid").set({
      role: "admin",
      isActive: true,
    }));
  });

  await check("Unauthenticated user cannot create teachers/{teacherId}", async () => {
    await assertFails(unauthDb.collection("teachers").doc("fake_id").set({
      name: "Intruder",
      isActive: true,
    }));
  });

  await check("Student cannot create or assign themselves role = 'admin' or 'teacher'", async () => {
    await assertFails(studentDb.collection("users").doc("new_hacked_uid").set({
      role: "admin",
      isActive: true,
    }));
  });

  await check("Student cannot update their own role to 'admin'", async () => {
    await assertFails(studentDb.collection("users").doc(STUDENT_UID).update({
      role: "admin",
    }));
  });

  await check("Student cannot overwrite another user's role, teacherId, or authUid", async () => {
    await assertFails(studentDb.collection("users").doc(TEACHER_UID).update({
      role: "student",
      teacherId: "hacked",
    }));
  });

  console.log("\n=== 3. TEACHER TAMPERING & OVERWRITE CHECKS ===");

  await check("Regular teacher cannot create new teacher accounts in users/{uid}", async () => {
    await assertFails(teacherDb.collection("users").doc("new_teacher_uid").set({
      role: "teacher",
      isActive: true,
    }));
  });

  await check("Regular teacher cannot create new profiles in teachers/{id}", async () => {
    await assertFails(teacherDb.collection("teachers").doc("new_teacher_id").set({
      name: "Fake Teacher",
      isActive: true,
    }));
  });

  await check("Regular teacher cannot overwrite their own role to 'admin'", async () => {
    await assertFails(teacherDb.collection("users").doc(TEACHER_UID).update({
      role: "admin",
    }));
  });

  await check("Regular teacher cannot overwrite their own teacherId", async () => {
    await assertFails(teacherDb.collection("users").doc(TEACHER_UID).update({
      teacherId: "other_teacher_id",
    }));
  });

  await check("Regular teacher cannot overwrite another user's account", async () => {
    await assertFails(teacherDb.collection("users").doc(ADMIN_UID).update({
      isActive: false,
    }));
  });

  await check("Regular teacher cannot create unauthorized teachingAssignments", async () => {
    await assertFails(teacherDb.collection("teachingAssignments").doc("fake_assign").set({
      teacherId: TEACHER_ID,
      classId: "class_unauthorized",
      isActive: true,
    }));
  });

  await check("Regular teacher cannot create teacherClassAccess authorization documents", async () => {
    await assertFails(teacherDb.collection("teacherClassAccess").doc(`${TEACHER_ID}_class_unauthorized`).set({
      teacherId: TEACHER_ID,
      classId: "class_unauthorized",
      isActive: true,
    }));
  });

  console.log(`\n============================================================`);
  console.log(`  SECURITY VERIFICATION RESULTS: ${passed} PASSED, ${failed} FAILED`);
  console.log(`============================================================\n`);

  return failed;
}

async function teardown() {
  if (testEnv) {
    await testEnv.cleanup();
  }
}

(async () => {
  try {
    await setup();
    const failures = await runTests();
    await teardown();
    process.exit(failures > 0 ? 1 : 0);
  } catch (err) {
    console.error("[FATAL ERROR]", err);
    await teardown();
    process.exit(2);
  }
})();
