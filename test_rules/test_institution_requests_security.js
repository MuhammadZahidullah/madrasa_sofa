/**
 * Institution Self-Registration Requests Security Rules Test Suite
 */

const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const PROJECT_ID = "demo-institution-requests-security-test";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

const SUPER_ADMIN_UID = "super_admin_test_uid";
const ADMIN_UID = "admin_test_uid";
const TEACHER_UID = "teacher_test_uid";
const STUDENT_UID = "student_test_uid";
const INST_ID = "inst_existing";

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

  // Seed baseline institutions and users
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();

    await db.collection("institutions").doc(INST_ID).set({
      name: "Existing Madrasa",
      isActive: true,
      status: "approved",
      createdAt: new Date(),
    });

    await db.collection("users").doc(SUPER_ADMIN_UID).set({
      uid: SUPER_ADMIN_UID,
      role: "superAdmin",
      isActive: true,
      email: "superadmin@madrasa.org",
    });

    await db.collection("users").doc(ADMIN_UID).set({
      uid: ADMIN_UID,
      role: "admin",
      isActive: true,
      institutionId: INST_ID,
      email: "admin@madrasa.org",
    });

    await db.collection("users").doc(TEACHER_UID).set({
      uid: TEACHER_UID,
      role: "teacher",
      isActive: true,
      teacherId: "teacher_doc_1",
      institutionId: INST_ID,
    });

    await db.collection("users").doc(STUDENT_UID).set({
      uid: STUDENT_UID,
      role: "student",
      isActive: true,
      studentId: "student_doc_1",
      institutionId: INST_ID,
    });

    // Seed an existing request for read/update/delete tests
    await db.collection("institutionRequests").doc("req_seed_1").set({
      name: "Seed Madrasa",
      contactPerson: "Maulana Seed",
      email: "seed@madrasa.org",
      phone: "+923001234567",
      address: "123 Seed Street, Lahore",
      institutionType: "madrasa",
      status: "pending",
      createdAt: new Date(),
    });
  });

  const superAdminDb = testEnv.authenticatedContext(SUPER_ADMIN_UID).firestore();
  const adminDb = testEnv.authenticatedContext(ADMIN_UID).firestore();
  const teacherDb = testEnv.authenticatedContext(TEACHER_UID).firestore();
  const studentDb = testEnv.authenticatedContext(STUDENT_UID).firestore();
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

  console.log("\n=== 1. PUBLIC SUBMISSION (UNAUTHENTICATED) ===");

  await test("1.1 Unauthenticated user CAN create a valid institution registration request", async () => {
    await assertSucceeds(
      anonDb.collection("institutionRequests").doc("req_anon_1").set({
        name: "Jamia Darul Uloom",
        contactPerson: "Mufti Muhammad",
        email: "contact@darululoom.org",
        phone: "+923009876543",
        address: "Block A, Gulshan-e-Iqbal, Karachi",
        institutionType: "madrasa",
        status: "pending",
        createdAt: new Date(),
      })
    );
  });

  await test("1.2 Unauthenticated user CANNOT create a request with status 'approved'", async () => {
    await assertFails(
      anonDb.collection("institutionRequests").doc("req_anon_tampered").set({
        name: "Jamia Tampered",
        contactPerson: "Hacker",
        email: "hacker@tampered.org",
        phone: "+923000000000",
        address: "Unknown",
        institutionType: "madrasa",
        status: "approved",
        createdAt: new Date(),
      })
    );
  });

  await test("1.3 Unauthenticated user CANNOT create a request missing required fields", async () => {
    await assertFails(
      anonDb.collection("institutionRequests").doc("req_anon_missing").set({
        name: "Jamia Incomplete",
        contactPerson: "Mufti Incomplete",
        email: "incomplete@darululoom.org",
        phone: "+923009876543",
        // missing address & institutionType
        status: "pending",
        createdAt: new Date(),
      })
    );
  });

  await test("1.4 Unauthenticated user CANNOT create a request with extra unauthorized fields", async () => {
    await assertFails(
      anonDb.collection("institutionRequests").doc("req_anon_extra").set({
        name: "Jamia Extra",
        contactPerson: "Mufti Extra",
        email: "extra@darululoom.org",
        phone: "+923009876543",
        address: "Address",
        institutionType: "madrasa",
        status: "pending",
        createdAt: new Date(),
        isAdmin: true, // extra field
      })
    );
  });

  await test("1.5 Unauthenticated user CANNOT create a request with invalid institutionType", async () => {
    await assertFails(
      anonDb.collection("institutionRequests").doc("req_anon_invalid_type").set({
        name: "University XYZ",
        contactPerson: "Dr. XYZ",
        email: "xyz@university.org",
        phone: "+923009876543",
        address: "University Road",
        institutionType: "university", // invalid type
        status: "pending",
        createdAt: new Date(),
      })
    );
  });

  console.log("\n=== 2. PUBLIC & TENANT USER RESTRICTIONS (READ, UPDATE, DELETE) ===");

  await test("2.1 Unauthenticated user CANNOT read any request document", async () => {
    await assertFails(anonDb.collection("institutionRequests").doc("req_seed_1").get());
  });

  await test("2.2 Unauthenticated user CANNOT list requests collection", async () => {
    await assertFails(anonDb.collection("institutionRequests").get());
  });

  await test("2.3 Unauthenticated user CANNOT update a request", async () => {
    await assertFails(
      anonDb.collection("institutionRequests").doc("req_seed_1").update({
        status: "approved",
      })
    );
  });

  await test("2.4 Unauthenticated user CANNOT delete a request", async () => {
    await assertFails(anonDb.collection("institutionRequests").doc("req_seed_1").delete());
  });

  await test("2.5 Tenant Admin CANNOT read requests", async () => {
    await assertFails(adminDb.collection("institutionRequests").doc("req_seed_1").get());
  });

  await test("2.6 Tenant Teacher CANNOT read requests", async () => {
    await assertFails(teacherDb.collection("institutionRequests").doc("req_seed_1").get());
  });

  await test("2.7 Tenant Student CANNOT read requests", async () => {
    await assertFails(studentDb.collection("institutionRequests").doc("req_seed_1").get());
  });

  await test("2.8 Tenant Admin CANNOT update requests", async () => {
    await assertFails(
      adminDb.collection("institutionRequests").doc("req_seed_1").update({
        status: "approved",
      })
    );
  });

  await test("2.9 Tenant Admin CANNOT delete requests", async () => {
    await assertFails(adminDb.collection("institutionRequests").doc("req_seed_1").delete());
  });

  console.log("\n=== 3. SUPER ADMIN ACCESS & APPROVAL WORKFLOW ===");

  await test("3.1 Super Admin CAN read single request document", async () => {
    await assertSucceeds(superAdminDb.collection("institutionRequests").doc("req_seed_1").get());
  });

  await test("3.2 Super Admin CAN list all requests in collection", async () => {
    await assertSucceeds(superAdminDb.collection("institutionRequests").get());
  });

  await test("3.3 Super Admin CAN update request status to 'approved'", async () => {
    // Read existing to preserve createdAt
    const snap = await superAdminDb.collection("institutionRequests").doc("req_seed_1").get();
    const data = snap.data();
    await assertSucceeds(
      superAdminDb.collection("institutionRequests").doc("req_seed_1").update({
        status: "approved",
        approvedInstitutionId: "inst_newly_approved",
      })
    );
  });

  await test("3.4 Super Admin CAN create new approved institution with address and institutionType", async () => {
    await assertSucceeds(
      superAdminDb.collection("institutions").doc("inst_newly_approved").set({
        name: "Newly Approved Madrasa",
        code: "NAM01",
        contactEmail: "info@newlyapproved.org",
        phone: "+923001112233",
        address: "Plot 45, Street 2, Islamabad",
        institutionType: "madrasa",
        isActive: true,
        status: "approved",
        createdAt: new Date(),
      })
    );
  });

  await test("3.5 Super Admin CAN update request status to 'rejected'", async () => {
    // Seed another request for reject test
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await ctx.firestore().collection("institutionRequests").doc("req_reject_1").set({
        name: "Reject Madrasa",
        contactPerson: "Mr. Reject",
        email: "reject@test.com",
        phone: "123456",
        address: "Address",
        institutionType: "school",
        status: "pending",
        createdAt: new Date(),
      });
    });

    await assertSucceeds(
      superAdminDb.collection("institutionRequests").doc("req_reject_1").update({
        status: "rejected",
        rejectionReason: "Incomplete documentation",
      })
    );
  });

  await test("3.6 Super Admin CAN delete a request", async () => {
    await assertSucceeds(superAdminDb.collection("institutionRequests").doc("req_seed_1").delete());
  });

  console.log(`\n=== RESULTS: ${passed} passed, ${failed} failed ===`);
  return failed;
}

async function teardown() {
  if (testEnv) {
    await testEnv.cleanup();
  }
}

(async () => {
  console.log("=== Madrasa Sofa: Institution Requests Security Rules Test ===");
  console.log(`    Rules file: ${RULES_PATH}`);

  try {
    const failures = await runTests();
    await teardown();
    process.exit(failures > 0 ? 1 : 0);
  } catch (err) {
    console.error("\n[FATAL] Test runner error:", err.message || err);
    await teardown();
    process.exit(2);
  }
})();
