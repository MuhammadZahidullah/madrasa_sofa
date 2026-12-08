/**
 * Super Admin Security Rules Focused Test Suite
 */

const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const PROJECT_ID = "demo-super-admin-security-test";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

const INST_A = "inst_madrasa_a";
const INST_B = "inst_madrasa_b";

const SUPER_ADMIN_UID = "super_admin_uid";
const ADMIN_A_UID = "admin_a_uid";
const TEACHER_A_UID = "teacher_a_uid";
const TEACHER_A_ID = "teacher_a_doc";
const STUDENT_A_UID = "student_a_uid";
const STUDENT_A_ID = "student_a_doc";
const USER_MUTABLE_UID = "user_mutable_uid";

const CLASS_A_ID = "class_a";

let testEnv;

async function runTests() {
  const rulesContent = fs.readFileSync(RULES_PATH, "utf8");
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      rules: rulesContent,
      host: "127.0.0.1",
      port: 8080,
    },
  });

  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();

    // 1. Institutions
    await db.collection("institutions").doc(INST_A).set({
      name: "Madrasa A",
      isActive: true,
      createdAt: new Date(),
    });
    await db.collection("institutions").doc(INST_B).set({
      name: "Madrasa B",
      isActive: true,
      createdAt: new Date(),
    });

    // 2. Users
    // Super Admin: global role, isActive: true
    await db.collection("users").doc(SUPER_ADMIN_UID).set({
      uid: SUPER_ADMIN_UID,
      role: "superAdmin",
      isActive: true,
      email: "superadmin@madrasa.org",
    });

    // Tenant Admin A
    await db.collection("users").doc(ADMIN_A_UID).set({
      uid: ADMIN_A_UID,
      role: "admin",
      isActive: true,
      institutionId: INST_A,
      email: "admin@madrasa-a.org",
    });

    // Tenant Teacher A
    await db.collection("users").doc(TEACHER_A_UID).set({
      uid: TEACHER_A_UID,
      role: "teacher",
      isActive: true,
      teacherId: TEACHER_A_ID,
      institutionId: INST_A,
    });

    // Tenant Student A
    await db.collection("users").doc(STUDENT_A_UID).set({
      uid: STUDENT_A_UID,
      role: "student",
      isActive: true,
      studentId: STUDENT_A_ID,
      institutionId: INST_A,
    });

    // Mutable user for role-change tests
    await db.collection("users").doc(USER_MUTABLE_UID).set({
      uid: USER_MUTABLE_UID,
      role: "teacher",
      isActive: true,
      institutionId: INST_A,
    });

    // 3. Classes
    await db.collection("classes").doc(CLASS_A_ID).set({
      name: "Class A",
      isActive: true,
      institutionId: INST_A,
    });

    // 4. Students
    await db.collection("students").doc(STUDENT_A_ID).set({
      name: "Student A",
      classId: CLASS_A_ID,
      isActive: true,
      institutionId: INST_A,
      createdAt: new Date(),
    });

    // 5. Teachers
    await db.collection("teachers").doc(TEACHER_A_ID).set({
      name: "Teacher A",
      isActive: true,
      authUid: TEACHER_A_UID,
      institutionId: INST_A,
      createdAt: new Date(),
    });

    // 6. Attendance
    await db.collection("attendance").doc(`${CLASS_A_ID}_${STUDENT_A_ID}_2026-11-18`).set({
      studentId: STUDENT_A_ID,
      classId: CLASS_A_ID,
      teacherId: TEACHER_A_ID,
      dateKey: "2026-11-18",
      status: "present",
      createdAt: new Date(),
      updatedAt: new Date(),
      institutionId: INST_A,
    });
  });

  const superAdminDb = testEnv.authenticatedContext(SUPER_ADMIN_UID).firestore();
  const adminADb = testEnv.authenticatedContext(ADMIN_A_UID).firestore();
  const teacherADb = testEnv.authenticatedContext(TEACHER_A_UID).firestore();
  const studentADb = testEnv.authenticatedContext(STUDENT_A_UID).firestore();
  const mutableUserDb = testEnv.authenticatedContext(USER_MUTABLE_UID).firestore();
  const anonDb = testEnv.unauthenticatedContext().firestore();

  let passed = 0;
  let failed = 0;

  async function test(name, fn) {
    try {
      await fn();
      console.log(`[PASS] ${name}`);
      passed++;
    } catch (err) {
      console.error(`[FAIL] ${name}`);
      console.error("  ", err.message || err);
      failed++;
    }
  }

  console.log("\n=== 1. SUPER ADMIN INSTITUTION MANAGEMENT ===");

  await test("1.1 Super Admin can read any institution document (/institutions/inst_a)", async () => {
    await assertSucceeds(superAdminDb.collection("institutions").doc(INST_A).get());
  });

  await test("1.2 Super Admin can read /institutions/inst_b", async () => {
    await assertSucceeds(superAdminDb.collection("institutions").doc(INST_B).get());
  });

  await test("1.3 Super Admin can create a new institution with valid data", async () => {
    await assertSucceeds(
      superAdminDb.collection("institutions").doc("inst_new").set({
        name: "New Madrasa",
        code: "NM",
        isActive: true,
        createdAt: new Date(),
      })
    );
  });

  await test("1.4 Super Admin can update institution metadata", async () => {
    const instDoc = await superAdminDb.collection("institutions").doc(INST_A).get();
    const createdAt = instDoc.data().createdAt;
    await assertSucceeds(
      superAdminDb.collection("institutions").doc(INST_A).update({
        name: "Madrasa A Updated",
        isActive: true,
        createdAt: createdAt,
      })
    );
  });

  await test("1.5 Super Admin can delete an institution", async () => {
    await assertSucceeds(superAdminDb.collection("institutions").doc("inst_new").delete());
  });

  console.log("\n=== 2. INSTITUTION PROTECTION FROM REGULAR USERS ===");

  await test("2.1 Admin A CANNOT create an institution", async () => {
    await assertFails(
      adminADb.collection("institutions").doc("inst_admin_rogue").set({
        name: "Rogue",
        isActive: true,
        createdAt: new Date(),
      })
    );
  });

  await test("2.2 Admin A CANNOT update an institution", async () => {
    await assertFails(
      adminADb.collection("institutions").doc(INST_A).update({
        name: "Rogue Update",
      })
    );
  });

  await test("2.3 Admin A CANNOT delete an institution", async () => {
    await assertFails(adminADb.collection("institutions").doc(INST_A).delete());
  });

  await test("2.4 Admin A CANNOT read foreign institution B", async () => {
    await assertFails(adminADb.collection("institutions").doc(INST_B).get());
  });

  await test("2.5 Unauthenticated user CANNOT read or write institutions", async () => {
    await assertFails(anonDb.collection("institutions").doc(INST_A).get());
    await assertFails(
      anonDb.collection("institutions").doc("inst_anon").set({
        name: "Anon",
        isActive: true,
        createdAt: new Date(),
      })
    );
  });

  console.log("\n=== 3. SUPER ADMIN RESTRICTED FROM TENANT DATA ===");

  await test("3.1 Super Admin CANNOT read tenant student records (/students/student_a_doc)", async () => {
    await assertFails(superAdminDb.collection("students").doc(STUDENT_A_ID).get());
  });

  await test("3.2 Super Admin CANNOT read tenant teacher records (/teachers/teacher_a_doc)", async () => {
    await assertFails(superAdminDb.collection("teachers").doc(TEACHER_A_ID).get());
  });

  await test("3.3 Super Admin CANNOT read tenant attendance records", async () => {
    await assertFails(
      superAdminDb.collection("attendance").doc(`${CLASS_A_ID}_${STUDENT_A_ID}_2026-11-18`).get()
    );
  });

  await test("3.4 Super Admin CANNOT read other users' accounts (/users/admin_a_uid)", async () => {
    await assertFails(superAdminDb.collection("users").doc(ADMIN_A_UID).get());
  });

  await test("3.5 Super Admin CAN read own user profile (/users/super_admin_uid)", async () => {
    await assertSucceeds(superAdminDb.collection("users").doc(SUPER_ADMIN_UID).get());
  });

  console.log("\n=== 4. SUPER ADMIN ROLE ELEVATION PROTECTION ===");

  await test("4.1 Admin A CANNOT create a user with role: 'superAdmin'", async () => {
    await assertFails(
      adminADb.collection("users").doc("new_super_user").set({
        uid: "new_super_user",
        name: "Hacker",
        email: "hacker@test.com",
        role: "superAdmin",
        isActive: true,
        institutionId: INST_A,
      })
    );
  });

  await test("4.2 Admin A CANNOT promote another user to role: 'superAdmin'", async () => {
    await assertFails(
      adminADb.collection("users").doc(USER_MUTABLE_UID).update({
        role: "superAdmin",
      })
    );
  });

  await test("4.3 User CANNOT self-promote to role: 'superAdmin'", async () => {
    await assertFails(
      mutableUserDb.collection("users").doc(USER_MUTABLE_UID).update({
        role: "superAdmin",
      })
    );
  });

  await test("4.4 Admin A CAN still update another user to legitimate role: 'admin'", async () => {
    await assertSucceeds(
      adminADb.collection("users").doc(USER_MUTABLE_UID).update({
        role: "admin",
      })
    );
  });

  console.log("\n=== 5. INSTITUTION SUSPENSION AND ACTIVATION ===");

  await test("5.1 Baseline: Admin A, Teacher A, and Student A CAN read tenant class while active", async () => {
    await assertSucceeds(adminADb.collection("classes").doc(CLASS_A_ID).get());
    await assertSucceeds(teacherADb.collection("classes").doc(CLASS_A_ID).get());
    await assertSucceeds(studentADb.collection("classes").doc(CLASS_A_ID).get());
  });

  await test("5.2 Super Admin CAN suspend an institution (isActive = false)", async () => {
    await assertSucceeds(
      superAdminDb.collection("institutions").doc(INST_A).update({
        isActive: false,
      })
    );
  });

  await test("5.3 Suspended institution: Admin A CANNOT read or create tenant classes", async () => {
    await assertFails(adminADb.collection("classes").doc(CLASS_A_ID).get());
    await assertFails(
      adminADb.collection("classes").doc("new_class_suspended").set({
        name: "Suspended Class",
        institutionId: INST_A,
        isActive: true,
      })
    );
  });

  await test("5.4 Suspended institution: Admin A CANNOT read other users' documents", async () => {
    await assertFails(adminADb.collection("users").doc(USER_MUTABLE_UID).get());
  });

  await test("5.5 Suspended institution: Teacher A and Student A CANNOT access tenant classes", async () => {
    await assertFails(teacherADb.collection("classes").doc(CLASS_A_ID).get());
    await assertFails(studentADb.collection("classes").doc(CLASS_A_ID).get());
  });

  await test("5.6 Suspended institution: Logged-in Admin CAN still read own /users/{uid} document", async () => {
    await assertSucceeds(adminADb.collection("users").doc(ADMIN_A_UID).get());
  });

  await test("5.7 Non-superAdmin CANNOT reactivate suspended institution", async () => {
    await assertFails(
      adminADb.collection("institutions").doc(INST_A).update({
        isActive: true,
      })
    );
  });

  await test("5.8 Super Admin CAN reactivate a suspended institution (isActive = true)", async () => {
    await assertSucceeds(
      superAdminDb.collection("institutions").doc(INST_A).update({
        isActive: true,
      })
    );
  });

  await test("5.9 Reactivated institution: Tenant access is immediately restored", async () => {
    await assertSucceeds(adminADb.collection("classes").doc(CLASS_A_ID).get());
    await assertSucceeds(teacherADb.collection("classes").doc(CLASS_A_ID).get());
    await assertSucceeds(studentADb.collection("classes").doc(CLASS_A_ID).get());
  });

  console.log("\n=== 6. INSTITUTION MANUAL APPROVAL AND STATUS ===");

  const INST_P = "inst_pending_test";
  const ADMIN_P_UID = "admin_p_uid";
  const CLASS_P_ID = "class_p_doc";

  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await db.collection("users").doc(ADMIN_P_UID).set({
      uid: ADMIN_P_UID,
      role: "admin",
      isActive: true,
      institutionId: INST_P,
    });
    await db.collection("classes").doc(CLASS_P_ID).set({
      name: "Pending Class",
      isActive: true,
      institutionId: INST_P,
    });
  });

  const adminPDb = testEnv.authenticatedContext(ADMIN_P_UID).firestore();

  await test("6.1 Super Admin CAN create an institution with status: 'pending'", async () => {
    await assertSucceeds(
      superAdminDb.collection("institutions").doc(INST_P).set({
        name: "Pending Madrasa",
        isActive: true,
        status: "pending",
        createdAt: new Date(),
      })
    );
  });

  await test("6.2 Pending institution users CANNOT access tenant data", async () => {
    await assertFails(adminPDb.collection("classes").doc(CLASS_P_ID).get());
    await assertFails(
      adminPDb.collection("classes").doc("new_class_p").set({
        name: "Rogue",
        institutionId: INST_P,
        isActive: true,
      })
    );
  });

  await test("6.3 Non-superAdmin CANNOT approve or change status of institution", async () => {
    await assertFails(
      adminPDb.collection("institutions").doc(INST_P).update({
        status: "approved",
      })
    );
  });

  await test("6.4 Super Admin CAN reject an institution (status: 'rejected')", async () => {
    await assertSucceeds(
      superAdminDb.collection("institutions").doc(INST_P).update({
        status: "rejected",
      })
    );
  });

  await test("6.5 Rejected institution users CANNOT access tenant data", async () => {
    await assertFails(adminPDb.collection("classes").doc(CLASS_P_ID).get());
  });

  await test("6.6 Super Admin CAN approve an institution (status: 'approved')", async () => {
    await assertSucceeds(
      superAdminDb.collection("institutions").doc(INST_P).update({
        status: "approved",
      })
    );
  });

  await test("6.7 Approved and active institution users CAN access tenant data", async () => {
    await assertSucceeds(adminPDb.collection("classes").doc(CLASS_P_ID).get());
  });

  await test("6.8 Approved but suspended (isActive: false) institution CANNOT access tenant data", async () => {
    await assertSucceeds(
      superAdminDb.collection("institutions").doc(INST_P).update({
        isActive: false,
      })
    );
    await assertFails(adminPDb.collection("classes").doc(CLASS_P_ID).get());
  });

  console.log(`\nRESULTS: ${passed} passed, ${failed} failed out of ${passed + failed} tests.\n`);
  await testEnv.cleanup();
  process.exit(failed > 0 ? 1 : 0);
}

runTests().catch((err) => {
  console.error("FATAL:", err);
  process.exit(1);
});
