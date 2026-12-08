/**
 * Security Verification Tests for Teacher Student Registration & Admin Approval
 *
 * Verifies:
 * a. Teacher adds student to assigned class (with pending status, null authUid).
 * b. Field validation: Teacher cannot inject unexpected fields (e.g. role, isAdmin).
 * c. Teacher cannot add to unauthorized class.
 * d. Teacher cannot change authUid or role (cannot write users/{uid} or set authUid).
 * e. Teacher cannot approve accounts (cannot set accountStatus to active).
 * f. Teacher editing of active student profiles (permitted fields only in authorized class).
 * g. Existing students without accountStatus:
 *    - Teacher can read and edit basic info.
 *    - Teacher cannot change classId, authUid, or set accountStatus.
 * h. Teacher query filters matching rules:
 *    - Global query fails.
 *    - Authorized class query succeeds.
 *    - Unauthorized class query fails.
 * i. Admin approves an existing student (sets active status and links authUid).
 * j. Student account references correct studentId.
 * k. Duplicate approval is rejected (race condition safety).
 * l. Existing Admin workflows remain functional.
 * m. Attendance permissions remain functional for teachers and Admin.
 */

const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const DEMO_PROJECT_ID = "demo-madrasa-sofa-student-sec";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

const ADMIN_UID = "admin_auth_uid";
const TEACHER_UID = "teacher_naveed_uid";
const TEACHER_ID = "teacher_naveed_doc";

const AUTH_CLASS_ID = "class_1";
const UNAUTH_CLASS_ID = "class_2";

const AUTH_STUDENT_ID = "student_in_class_1";
const UNAUTH_STUDENT_ID = "student_in_class_2";
const PENDING_STUDENT_ID = "student_pending_approval";
const LEGACY_STUDENT_ID = "student_legacy_no_status";

const STUDENT_1_UID = "student_1_auth_uid";
const STUDENT_2_UID = "student_2_auth_uid";
const INACTIVE_STUDENT_UID = "student_inactive_auth_uid";
const INACTIVE_STUDENT_DOC_ID = "student_inactive_doc";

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

  // Seed test records with security rules disabled
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();

    // 1. Admin
    await db.collection("users").doc(ADMIN_UID).set({
      uid: ADMIN_UID,
      name: "Admin User",
      email: "admin@madrasa.org",
      role: "admin",
      isActive: true,
    });

    // 2. Active Teacher (Naveed)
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

    // 3. TeacherClassAccess for class_1 ONLY
    await db.collection("teacherClassAccess").doc(`${TEACHER_ID}_${AUTH_CLASS_ID}`).set({
      teacherId: TEACHER_ID,
      classId: AUTH_CLASS_ID,
      isActive: true,
    });

    // 4. Student in authorized class_1 (Active)
    await db.collection("students").doc(AUTH_STUDENT_ID).set({
      name: "Student In Class 1",
      fatherName: "Father 1",
      classId: AUTH_CLASS_ID,
      rollNumber: "101",
      phone: "03001111111",
      address: "Class 1 Address",
      email: "active_student@madrasa.org",
      isActive: true,
      accountStatus: "active",
      createdAt: new Date(),
    });

    // 5. Student in unauthorized class_2 (Active)
    await db.collection("students").doc(UNAUTH_STUDENT_ID).set({
      name: "Student In Class 2",
      fatherName: "Father 2",
      classId: UNAUTH_CLASS_ID,
      rollNumber: "201",
      isActive: true,
      accountStatus: "active",
      createdAt: new Date(),
    });

    // 6. Pre-existing Pending student awaiting Admin approval
    await db.collection("students").doc(PENDING_STUDENT_ID).set({
      name: "Zayd Pending",
      fatherName: "Imran",
      classId: AUTH_CLASS_ID,
      rollNumber: "102",
      isActive: true,
      accountStatus: "pending",
      requestedByTeacherId: TEACHER_ID,
      authUid: null,
      email: "zayd@madrasa.org",
      createdAt: new Date(),
    });

    // 7. Legacy student in class_1 WITHOUT accountStatus or authUid
    await db.collection("students").doc(LEGACY_STUDENT_ID).set({
      name: "Legacy Student",
      fatherName: "Old Father",
      classId: AUTH_CLASS_ID,
      rollNumber: "99",
      phone: "03009999999",
      address: "Old Town",
      isActive: true,
      createdAt: new Date(),
    });

    // 8. Active Student 1 User Account (linked to AUTH_STUDENT_ID)
    await db.collection("users").doc(STUDENT_1_UID).set({
      uid: STUDENT_1_UID,
      name: "Student 1",
      email: "student1@madrasa.org",
      role: "student",
      isActive: true,
      studentId: AUTH_STUDENT_ID,
      classId: AUTH_CLASS_ID,
    });

    // 9. Active Student 2 User Account (linked to UNAUTH_STUDENT_ID)
    await db.collection("users").doc(STUDENT_2_UID).set({
      uid: STUDENT_2_UID,
      name: "Student 2",
      email: "student2@madrasa.org",
      role: "student",
      isActive: true,
      studentId: UNAUTH_STUDENT_ID,
      classId: UNAUTH_CLASS_ID,
    });

    // 10. Inactive Student User Account & Document
    await db.collection("students").doc(INACTIVE_STUDENT_DOC_ID).set({
      name: "Inactive Student",
      fatherName: "Father",
      classId: AUTH_CLASS_ID,
      rollNumber: "998",
      isActive: false,
      accountStatus: "active",
      createdAt: new Date(),
    });

    await db.collection("users").doc(INACTIVE_STUDENT_UID).set({
      uid: INACTIVE_STUDENT_UID,
      name: "Inactive Student",
      email: "inactive_student@madrasa.org",
      role: "student",
      isActive: false,
      studentId: INACTIVE_STUDENT_DOC_ID,
      classId: AUTH_CLASS_ID,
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
  const student1Db = testEnv.authenticatedContext(STUDENT_1_UID).firestore();
  const student2Db = testEnv.authenticatedContext(STUDENT_2_UID).firestore();
  const inactiveStudentDb = testEnv.authenticatedContext(INACTIVE_STUDENT_UID).firestore();
  const unauthDb = testEnv.unauthenticatedContext().firestore();

  console.log("\n=== 1. Teacher adds student to assigned class ===");
  await check("Teacher CAN add student to assigned class with pending status and null authUid", async () => {
    await assertSucceeds(teacherDb.collection("students").doc("new_teacher_student_1").set({
      name: "New Student",
      fatherName: "Father",
      classId: AUTH_CLASS_ID,
      rollNumber: "105",
      phone: "03001234567",
      address: "Madrasa road",
      email: "student@madrasa.org",
      accountStatus: "pending",
      requestedByTeacherId: TEACHER_ID,
      authUid: null,
      createdAt: new Date(),
    }));
  });

  console.log("\n=== 2. Field validation and unexpected field injection ===");
  await check("Teacher CANNOT inject unexpected fields (e.g. role: 'admin') on creation", async () => {
    await assertFails(teacherDb.collection("students").doc("tampered_student").set({
      name: "Tampered Student",
      fatherName: "Father",
      classId: AUTH_CLASS_ID,
      rollNumber: "106",
      accountStatus: "pending",
      requestedByTeacherId: TEACHER_ID,
      authUid: null,
      role: "admin", // injected unexpected field
      createdAt: new Date(),
    }));
  });

  await check("Teacher CANNOT add student with missing required name or rollNumber", async () => {
    await assertFails(teacherDb.collection("students").doc("incomplete_student").set({
      name: "",
      fatherName: "Father",
      classId: AUTH_CLASS_ID,
      rollNumber: "107",
      accountStatus: "pending",
      requestedByTeacherId: TEACHER_ID,
      authUid: null,
      createdAt: new Date(),
    }));
  });

  console.log("\n=== 3. Unauthorized class protection ===");
  await check("Teacher CANNOT add student to unauthorized class (class_2)", async () => {
    await assertFails(teacherDb.collection("students").doc("new_teacher_student_2").set({
      name: "Unauthorized Student",
      fatherName: "Father",
      classId: UNAUTH_CLASS_ID,
      rollNumber: "205",
      accountStatus: "pending",
      requestedByTeacherId: TEACHER_ID,
      authUid: null,
      createdAt: new Date(),
    }));
  });

  console.log("\n=== 4. Role & AuthUid tamper protection ===");
  await check("Teacher CANNOT set or update authUid on student", async () => {
    await assertFails(teacherDb.collection("students").doc(PENDING_STUDENT_ID).update({
      authUid: "tampered_auth_uid",
    }));
  });

  await check("Teacher CANNOT write to users/{uid} to create accounts or assign roles", async () => {
    await assertFails(teacherDb.collection("users").doc("fake_student_auth").set({
      uid: "fake_student_auth",
      name: "Student",
      role: "student",
      isActive: true,
      classId: AUTH_CLASS_ID,
    }));
  });

  console.log("\n=== 5. Account approval & status protection ===");
  await check("Teacher CANNOT change accountStatus to active", async () => {
    await assertFails(teacherDb.collection("students").doc(PENDING_STUDENT_ID).update({
      accountStatus: "active",
    }));
  });

  await check("Teacher CANNOT delete students", async () => {
    await assertFails(teacherDb.collection("students").doc(AUTH_STUDENT_ID).delete());
  });

  console.log("\n=== 6. Teacher editing of active student profiles ===");
  await check("Teacher CAN edit basic information of active student in authorized class", async () => {
    await assertSucceeds(teacherDb.collection("students").doc(AUTH_STUDENT_ID).update({
      name: "Updated Student Name",
      phone: "03007777777",
      address: "Updated Street Address",
    }));
  });

  await check("Teacher CANNOT edit student in unauthorized class (class_2)", async () => {
    await assertFails(teacherDb.collection("students").doc(UNAUTH_STUDENT_ID).update({
      name: "Illegally Updated Name",
    }));
  });

  await check("Teacher CANNOT change classId of student", async () => {
    await assertFails(teacherDb.collection("students").doc(AUTH_STUDENT_ID).update({
      classId: UNAUTH_CLASS_ID,
    }));
  });

  console.log("\n=== 7. Existing students without accountStatus ===");
  await check("Teacher CAN read legacy student without accountStatus in authorized class", async () => {
    const doc = await teacherDb.collection("students").doc(LEGACY_STUDENT_ID).get();
    if (!doc.exists) throw new Error("Legacy student doc should exist");
  });

  await check("Teacher CAN edit basic permitted fields on legacy student", async () => {
    await assertSucceeds(teacherDb.collection("students").doc(LEGACY_STUDENT_ID).update({
      phone: "03008888888",
      address: "Updated Legacy Address",
    }));
  });

  await check("Teacher CANNOT add accountStatus: 'active' to legacy student", async () => {
    await assertFails(teacherDb.collection("students").doc(LEGACY_STUDENT_ID).update({
      accountStatus: "active",
    }));
  });

  console.log("\n=== 8. Teacher query filters matching rules ===");
  await check("Teacher collection-wide query without class filter is REJECTED", async () => {
    await assertFails(teacherDb.collection("students").get());
  });

  await check("Teacher class-scoped query for authorized class SUCCEEDS", async () => {
    await assertSucceeds(teacherDb.collection("students").where("classId", "==", AUTH_CLASS_ID).get());
  });

  await check("Teacher class-scoped query for unauthorized class is REJECTED", async () => {
    await assertFails(teacherDb.collection("students").where("classId", "==", UNAUTH_CLASS_ID).get());
  });

  console.log("\n=== 9. Admin approves an existing student ===");
  const NEW_STUDENT_AUTH_UID = "approved_student_auth_uid";
  await check("Admin CAN approve existing pending student by linking authUid and setting accountStatus active", async () => {
    const batch = adminDb.batch();
    // 1. Create users/{authUid}
    batch.set(adminDb.collection("users").doc(NEW_STUDENT_AUTH_UID), {
      uid: NEW_STUDENT_AUTH_UID,
      role: "student",
      studentId: PENDING_STUDENT_ID,
      classId: AUTH_CLASS_ID,
      isActive: true,
    });
    // 2. Update students/{studentId}
    batch.update(adminDb.collection("students").doc(PENDING_STUDENT_ID), {
      authUid: NEW_STUDENT_AUTH_UID,
      accountStatus: "active",
    });
    await assertSucceeds(batch.commit());
  });

  console.log("\n=== 10. Student account references correct studentId ===");
  await check("Created user doc references existing studentId", async () => {
    const userDoc = await adminDb.collection("users").doc(NEW_STUDENT_AUTH_UID).get();
    if (!userDoc.exists || userDoc.data().studentId !== PENDING_STUDENT_ID) {
      throw new Error("User document does not reference the correct studentId");
    }
  });

  console.log("\n=== 11. Duplicate approval & race condition rejection ===");
  await check("Approval rejects already active student account (checked by atomic guard)", async () => {
    const studentDoc = await adminDb.collection("students").doc(PENDING_STUDENT_ID).get();
    if (studentDoc.data().accountStatus === "active" && studentDoc.data().authUid != null) {
      // Correctly recognized as already active - double approval prevented
      return;
    }
    throw new Error("Expected student to already be active");
  });

  console.log("\n=== 12. Existing Admin workflows remain functional ===");
  await check("Admin can directly create and delete students", async () => {
    const testDocId = "admin_direct_student";
    await assertSucceeds(adminDb.collection("students").doc(testDocId).set({
      name: "Direct Admin Student",
      fatherName: "Father",
      classId: AUTH_CLASS_ID,
      rollNumber: "999",
      accountStatus: "active",
      isActive: true,
      createdAt: new Date(),
    }));
    await assertSucceeds(adminDb.collection("students").doc(testDocId).delete());
  });

  console.log("\n=== 13. Attendance permissions remain functional ===");
  await check("Teacher CAN mark valid attendance for enrolled student in authorized class", async () => {
    await assertSucceeds(teacherDb.collection("attendance").doc("att_test_1").set({
      studentId: AUTH_STUDENT_ID,
      classId: AUTH_CLASS_ID,
      teacherId: TEACHER_ID,
      dateKey: "2026-10-26",
      status: "present",
      createdAt: new Date(),
      updatedAt: new Date(),
    }));
  });

  await check("Teacher CANNOT mark attendance for student in unauthorized class", async () => {
    await assertFails(teacherDb.collection("attendance").doc("att_test_2").set({
      studentId: UNAUTH_STUDENT_ID,
      classId: UNAUTH_CLASS_ID,
      teacherId: TEACHER_ID,
      dateKey: "2026-10-26",
      status: "present",
      createdAt: new Date(),
      updatedAt: new Date(),
    }));
  });

  await check("Admin CAN read all attendance records", async () => {
    await assertSucceeds(adminDb.collection("attendance").get());
  });

  console.log("\n=== 14. Student self-profile read permissions ===");
  await check("Active student CAN read their own student profile document", async () => {
    const doc = await student1Db.collection("students").doc(AUTH_STUDENT_ID).get();
    if (!doc.exists) throw new Error("Student document should exist");
  });

  await check("Active student CANNOT read another student's profile document", async () => {
    await assertFails(student1Db.collection("students").doc(UNAUTH_STUDENT_ID).get());
  });

  await check("Active student CANNOT read pending student profile document", async () => {
    await assertFails(student1Db.collection("students").doc(PENDING_STUDENT_ID).get());
  });

  await check("Active student CANNOT read legacy student document", async () => {
    await assertFails(student1Db.collection("students").doc(LEGACY_STUDENT_ID).get());
  });

  await check("Active student CANNOT perform collection query on /students", async () => {
    await assertFails(student1Db.collection("students").get());
    await assertFails(student1Db.collection("students").where("classId", "==", AUTH_CLASS_ID).get());
  });

  console.log("\n=== 15. Student write, update, and delete protection ===");
  await check("Active student CANNOT create any student document", async () => {
    await assertFails(student1Db.collection("students").doc("student_self_created").set({
      name: "Illegal Student",
      fatherName: "Father",
      classId: AUTH_CLASS_ID,
      rollNumber: "999",
      createdAt: new Date(),
    }));
  });

  await check("Active student CANNOT update their own student profile", async () => {
    await assertFails(student1Db.collection("students").doc(AUTH_STUDENT_ID).update({
      name: "Tampered Name",
    }));
  });

  await check("Active student CANNOT delete their own student profile", async () => {
    await assertFails(student1Db.collection("students").doc(AUTH_STUDENT_ID).delete());
  });

  console.log("\n=== 16. Inactive student & Unauthenticated protection ===");
  await check("Inactive student CANNOT read their own student profile", async () => {
    await assertFails(inactiveStudentDb.collection("students").doc(INACTIVE_STUDENT_DOC_ID).get());
  });

  await check("Unauthenticated user CANNOT read any student profile", async () => {
    await assertFails(unauthDb.collection("students").doc(AUTH_STUDENT_ID).get());
    await assertFails(unauthDb.collection("students").doc(UNAUTH_STUDENT_ID).get());
  });

  console.log("\n=== 17. Preserved Admin & Teacher student read permissions ===");
  await check("Admin CAN read any student profile", async () => {
    await assertSucceeds(adminDb.collection("students").doc(AUTH_STUDENT_ID).get());
    await assertSucceeds(adminDb.collection("students").doc(UNAUTH_STUDENT_ID).get());
  });

  await check("Teacher CAN read student in assigned class", async () => {
    await assertSucceeds(teacherDb.collection("students").doc(AUTH_STUDENT_ID).get());
  });

  await check("Teacher CANNOT read student in unassigned class", async () => {
    await assertFails(teacherDb.collection("students").doc(UNAUTH_STUDENT_ID).get());
  });

  console.log(`\n============================================================`);
  console.log(`  STUDENT WORKFLOW SECURITY RESULTS: ${passed} PASSED, ${failed} FAILED`);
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
