/**
 * Firebase Firestore Security Rules Test Suite:
 * User Profile & Identity Security Verification
 *
 * Verifies that:
 * 1. Authenticated users can update ONLY safe, non-authorization fields on their own /users/{uid} document.
 * 2. Students CANNOT tamper with studentId, teacherId, role, institutionId, or isActive.
 * 3. Teachers CANNOT tamper with teacherId, studentId, role, institutionId, or isActive.
 * 4. Legitimate Admin account-management workflows remain fully functional within the same institution.
 * 5. Admins CANNOT assign the superAdmin role or modify cross-institution users.
 * 6. Cross-user profile modifications by non-admins are strictly denied.
 */

const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const DEMO_PROJECT_ID = "demo-madrasa-user-profile-sec";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

const INST_ID_1 = "inst_madrasa_1";
const INST_ID_2 = "inst_madrasa_2";

const ADMIN_UID = "admin_auth_uid";
const TEACHER_NAVEED_UID = "teacher_naveed_uid";
const TEACHER_NAVEED_ID = "teacher_naveed_doc";
const TEACHER_TARIQ_ID = "teacher_tariq_doc";

const STUDENT_BILAL_UID = "student_bilal_uid";
const STUDENT_BILAL_ID = "student_bilal_doc";
const STUDENT_HAMZA_UID = "student_hamza_uid";
const STUDENT_HAMZA_ID = "student_hamza_doc";

const OTHER_TENANT_USER_UID = "other_tenant_user_uid";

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

  // Seed baseline institution and user profiles with security rules disabled
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();

    // 1. Institution 1 (Active, Approved)
    await db.collection("institutions").doc(INST_ID_1).set({
      name: "Suffah Education",
      isActive: true,
      status: "approved",
      createdAt: new Date(),
    });

    // 2. Institution 2 (Active, Approved)
    await db.collection("institutions").doc(INST_ID_2).set({
      name: "Other Institution",
      isActive: true,
      status: "approved",
      createdAt: new Date(),
    });

    // 3. Admin in Institution 1
    await db.collection("users").doc(ADMIN_UID).set({
      uid: ADMIN_UID,
      name: "Admin Mohtamim",
      email: "admin@suffah.edu",
      role: "admin",
      isActive: true,
      institutionId: INST_ID_1,
    });

    // 4. Teacher Naveed in Institution 1
    await db.collection("users").doc(TEACHER_NAVEED_UID).set({
      uid: TEACHER_NAVEED_UID,
      name: "Ustad Naveed",
      email: "naveed@suffah.edu",
      role: "teacher",
      isActive: true,
      teacherId: TEACHER_NAVEED_ID,
      institutionId: INST_ID_1,
      phone: "+923001111111",
    });

    // 5. Student Bilal in Institution 1
    await db.collection("users").doc(STUDENT_BILAL_UID).set({
      uid: STUDENT_BILAL_UID,
      name: "Talib Bilal",
      email: "bilal@suffah.edu",
      role: "student",
      isActive: true,
      studentId: STUDENT_BILAL_ID,
      institutionId: INST_ID_1,
      phone: "+923002222222",
      address: "Street 1, Lahore",
    });

    // 6. Student Hamza in Institution 1
    await db.collection("users").doc(STUDENT_HAMZA_UID).set({
      uid: STUDENT_HAMZA_UID,
      name: "Talib Hamza",
      email: "hamza@suffah.edu",
      role: "student",
      isActive: true,
      studentId: STUDENT_HAMZA_ID,
      institutionId: INST_ID_1,
    });

    // 7. User in Institution 2 (Cross-tenant)
    await db.collection("users").doc(OTHER_TENANT_USER_UID).set({
      uid: OTHER_TENANT_USER_UID,
      name: "Other Student",
      email: "other@other.edu",
      role: "student",
      isActive: true,
      studentId: "other_student_doc",
      institutionId: INST_ID_2,
    });
  });
}

async function runTests() {
  await setup();

  const studentBilalDb = testEnv.authenticatedContext(STUDENT_BILAL_UID).firestore();
  const teacherNaveedDb = testEnv.authenticatedContext(TEACHER_NAVEED_UID).firestore();
  const adminDb = testEnv.authenticatedContext(ADMIN_UID).firestore();
  const unauthDb = testEnv.unauthenticatedContext().firestore();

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

  console.log("\n========================================================");
  console.log("   USER PROFILE & IDENTITY SECURITY TEST SUITE");
  console.log("========================================================\n");

  // ─── 1. Student Self-Profile Updates ──────────────────────────────────

  await check("1. Student: Authorized self-update of safe fields (name, phone, address)", async () => {
    await assertSucceeds(
      studentBilalDb.collection("users").doc(STUDENT_BILAL_UID).update({
        name: "Talib Bilal Updated",
        phone: "+923009999999",
        address: "New Address, Lahore",
      })
    );
  });

  await check("2. Student: Identity tampering - attempt to change studentId to another student's ID (DENIED)", async () => {
    await assertFails(
      studentBilalDb.collection("users").doc(STUDENT_BILAL_UID).update({
        studentId: STUDENT_HAMZA_ID, // Attempt to take over Hamza's identity
      })
    );
  });

  await check("3. Student: Privilege escalation - attempt to inject teacherId into self-profile (DENIED)", async () => {
    await assertFails(
      studentBilalDb.collection("users").doc(STUDENT_BILAL_UID).update({
        teacherId: TEACHER_NAVEED_ID, // Attempt to become a teacher
      })
    );
  });

  await check("4. Student: Privilege escalation - attempt to change role to 'teacher' (DENIED)", async () => {
    await assertFails(
      studentBilalDb.collection("users").doc(STUDENT_BILAL_UID).update({
        role: "teacher",
      })
    );
  });

  await check("5. Student: Privilege escalation - attempt to change role to 'admin' (DENIED)", async () => {
    await assertFails(
      studentBilalDb.collection("users").doc(STUDENT_BILAL_UID).update({
        role: "admin",
      })
    );
  });

  await check("6. Student: Privilege escalation - attempt to change role to 'superAdmin' (DENIED)", async () => {
    await assertFails(
      studentBilalDb.collection("users").doc(STUDENT_BILAL_UID).update({
        role: "superAdmin",
      })
    );
  });

  await check("7. Student: Tenant isolation - attempt to change institutionId (DENIED)", async () => {
    await assertFails(
      studentBilalDb.collection("users").doc(STUDENT_BILAL_UID).update({
        institutionId: INST_ID_2,
      })
    );
  });

  await check("8. Student: Status tampering - attempt to change isActive (DENIED)", async () => {
    await assertFails(
      studentBilalDb.collection("users").doc(STUDENT_BILAL_UID).update({
        isActive: false,
      })
    );
  });

  await check("9. Student: Unauthorized field injection (e.g. isAdmin: true) (DENIED)", async () => {
    await assertFails(
      studentBilalDb.collection("users").doc(STUDENT_BILAL_UID).update({
        isAdmin: true,
      })
    );
  });

  await check("10. Student: Cross-user tampering - attempt to update Hamza's profile (DENIED)", async () => {
    await assertFails(
      studentBilalDb.collection("users").doc(STUDENT_HAMZA_UID).update({
        name: "Hacked by Bilal",
      })
    );
  });

  // ─── 2. Teacher Self-Profile Updates ──────────────────────────────────

  await check("11. Teacher: Authorized self-update of safe fields (name, phone)", async () => {
    await assertSucceeds(
      teacherNaveedDb.collection("users").doc(TEACHER_NAVEED_UID).update({
        name: "Ustad Naveed Updated",
        phone: "+923008888888",
      })
    );
  });

  await check("12. Teacher: Identity tampering - attempt to change teacherId to another teacher's ID (DENIED)", async () => {
    await assertFails(
      teacherNaveedDb.collection("users").doc(TEACHER_NAVEED_UID).update({
        teacherId: TEACHER_TARIQ_ID, // Attempt to assume Tariq's teacherId
      })
    );
  });

  await check("13. Teacher: Privilege escalation - attempt to change role to 'admin' (DENIED)", async () => {
    await assertFails(
      teacherNaveedDb.collection("users").doc(TEACHER_NAVEED_UID).update({
        role: "admin",
      })
    );
  });

  await check("14. Teacher: Tenant isolation - attempt to change institutionId (DENIED)", async () => {
    await assertFails(
      teacherNaveedDb.collection("users").doc(TEACHER_NAVEED_UID).update({
        institutionId: INST_ID_2,
      })
    );
  });

  await check("15. Teacher: Cross-user tampering - attempt to update student profile (DENIED)", async () => {
    await assertFails(
      teacherNaveedDb.collection("users").doc(STUDENT_BILAL_UID).update({
        name: "Modified by Teacher",
      })
    );
  });

  // ─── 3. Admin Account Management Workflows ───────────────────────────

  await check("16. Admin: Authorized update of another user's account in same institution (ALLOWED)", async () => {
    await assertSucceeds(
      adminDb.collection("users").doc(STUDENT_HAMZA_UID).update({
        name: "Hamza Approved Name",
        isActive: true,
      })
    );
  });

  await check("17. Admin: Privilege escalation - attempt to assign superAdmin role to another user (DENIED)", async () => {
    await assertFails(
      adminDb.collection("users").doc(STUDENT_HAMZA_UID).update({
        role: "superAdmin",
      })
    );
  });

  await check("18. Admin: Tenant isolation - attempt to update user in another institution (DENIED)", async () => {
    await assertFails(
      adminDb.collection("users").doc(OTHER_TENANT_USER_UID).update({
        name: "Cross-Tenant Admin Modification",
      })
    );
  });

  // ─── 4. Unauthenticated Access ───────────────────────────────────────

  await check("19. Unauthenticated: Attempt to update any user profile (DENIED)", async () => {
    await assertFails(
      unauthDb.collection("users").doc(STUDENT_BILAL_UID).update({
        name: "Anonymous Edit",
      })
    );
  });

  console.log("\n========================================================");
  console.log(`TEST SUMMARY: ${passed} PASSED, ${failed} FAILED`);
  console.log("========================================================\n");

  await testEnv.cleanup();
}

if (require.main === module) {
  runTests().catch((err) => {
    console.error("Test execution error:", err);
    process.exit(1);
  });
}

module.exports = { runTests };
