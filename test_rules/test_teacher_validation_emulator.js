/**
 * Safe Synthetic Test for Teacher Profile Validation against Firestore Emulator
 * 
 * Verifies:
 * Scenario A: Existing active teacher -> access allowed.
 * Scenario B: Inactive teacher profile -> access blocked ("Teacher account is inactive. Contact administrator.").
 * Scenario C: Missing teacher profile -> access blocked ("Teacher profile not found. Contact administrator.").
 */

const { initializeTestEnvironment } = require("@firebase/rules-unit-testing");
const fs = require("fs");
const path = require("path");

const DEMO_PROJECT_ID = "demo-madrasa-sofa-auth";
const RULES_PATH = path.resolve(__dirname, "..", "firestore.rules");

// Synthetic Test Data (No production records)
const SYNTHETIC_ACTIVE = {
  authUid: "synth_teacher_active_uid",
  teacherId: "synth_teacher_active_id",
  name: "Qari Active",
  fatherName: "Father Active",
  isActive: true,
};

const SYNTHETIC_INACTIVE = {
  authUid: "synth_teacher_inactive_uid",
  teacherId: "synth_teacher_inactive_id",
  name: "Qari Inactive",
  fatherName: "Father Inactive",
  isActive: false, // Inactive profile
};

const SYNTHETIC_MISSING = {
  authUid: "synth_teacher_missing_uid",
  teacherId: "synth_teacher_deleted_nonexistent_id",
  // No teacher profile will be created
};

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

  // Seed synthetic records
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();

    // 1. Active Teacher
    await db.collection("users").doc(SYNTHETIC_ACTIVE.authUid).set({
      role: "teacher",
      isActive: true,
      teacherId: SYNTHETIC_ACTIVE.teacherId,
    });
    await db.collection("teachers").doc(SYNTHETIC_ACTIVE.teacherId).set({
      name: SYNTHETIC_ACTIVE.name,
      fatherName: SYNTHETIC_ACTIVE.fatherName,
      isActive: SYNTHETIC_ACTIVE.isActive,
    });
    console.log(`[SEED] Active synthetic teacher seeded: ${SYNTHETIC_ACTIVE.authUid}`);

    // 2. Inactive Teacher Profile
    await db.collection("users").doc(SYNTHETIC_INACTIVE.authUid).set({
      role: "teacher",
      isActive: true,
      teacherId: SYNTHETIC_INACTIVE.teacherId,
    });
    await db.collection("teachers").doc(SYNTHETIC_INACTIVE.teacherId).set({
      name: SYNTHETIC_INACTIVE.name,
      fatherName: SYNTHETIC_INACTIVE.fatherName,
      isActive: SYNTHETIC_INACTIVE.isActive, // false
    });
    console.log(`[SEED] Inactive synthetic teacher seeded: ${SYNTHETIC_INACTIVE.authUid}`);

    // 3. Missing/Orphaned Teacher Profile
    await db.collection("users").doc(SYNTHETIC_MISSING.authUid).set({
      role: "teacher",
      isActive: true,
      teacherId: SYNTHETIC_MISSING.teacherId,
    });
    // NOTE: Intentionally do NOT create teachers/{SYNTHETIC_MISSING.teacherId}
    console.log(`[SEED] Missing profile synthetic user seeded: ${SYNTHETIC_MISSING.authUid} (No teacher doc)`);
  });
}

/**
 * Simulates AuthProvider.fetchProfile() validation logic against the Firestore client
 */
async function simulateAuthProviderValidation(authUid) {
  const authenticatedContext = testEnv.authenticatedContext(authUid);
  const db = authenticatedContext.firestore();

  // 1. Fetch user profile
  const userDoc = await db.collection("users").doc(authUid).get();
  if (!userDoc.exists) {
    return {
      allowed: false,
      errorCode: "profile-not-configured",
      errorMessage: "Account profile not configured. Contact the administrator.",
    };
  }

  const userData = userDoc.data();
  if (!userData.isActive) {
    return {
      allowed: false,
      errorCode: "account-disabled",
      errorMessage: "Account disabled",
    };
  }

  if (userData.role === "teacher") {
    const teacherId = userData.teacherId ? userData.teacherId.trim() : "";
    if (!teacherId) {
      return {
        allowed: false,
        errorCode: "teacher-not-linked",
        errorMessage: "Teacher account is not linked to a profile. Please contact the administrator.",
      };
    }

    // 2. Fetch teacher profile (GetTeacherById)
    const teacherDoc = await db.collection("teachers").doc(teacherId).get();
    if (!teacherDoc.exists) {
      return {
        allowed: false,
        errorCode: "teacher-not-found",
        errorMessage: "Teacher profile not found. Contact administrator.",
      };
    }

    const teacherData = teacherDoc.data();
    if (!teacherData.isActive) {
      return {
        allowed: false,
        errorCode: "teacher-inactive",
        errorMessage: "Teacher account is inactive. Contact administrator.",
      };
    }
  }

  return {
    allowed: true,
    errorCode: null,
    errorMessage: null,
    role: userData.role,
    teacherId: userData.teacherId,
  };
}

async function runTests() {
  let passed = 0;
  let failed = 0;

  console.log("\n--- Scenario A: Active Teacher Profile ---");
  const resA = await simulateAuthProviderValidation(SYNTHETIC_ACTIVE.authUid);
  console.log(`Result: allowed=${resA.allowed}, errorCode=${resA.errorCode}`);
  if (resA.allowed === true && resA.errorCode === null) {
    console.log("[PASS] Scenario A: Access successfully granted to active teacher.");
    passed++;
  } else {
    console.error(`[FAIL] Scenario A expected allowed=true, got allowed=${resA.allowed}, err=${resA.errorMessage}`);
    failed++;
  }

  console.log("\n--- Scenario B: Inactive Teacher Profile ---");
  const resB = await simulateAuthProviderValidation(SYNTHETIC_INACTIVE.authUid);
  console.log(`Result: allowed=${resB.allowed}, errorCode=${resB.errorCode}, message="${resB.errorMessage}"`);
  if (
    resB.allowed === false &&
    resB.errorCode === "teacher-inactive" &&
    resB.errorMessage === "Teacher account is inactive. Contact administrator."
  ) {
    console.log("[PASS] Scenario B: Access correctly blocked for inactive teacher profile.");
    passed++;
  } else {
    console.error(`[FAIL] Scenario B expected teacher-inactive, got: ${JSON.stringify(resB)}`);
    failed++;
  }

  console.log("\n--- Scenario C: Missing Teacher Profile ---");
  const resC = await simulateAuthProviderValidation(SYNTHETIC_MISSING.authUid);
  console.log(`Result: allowed=${resC.allowed}, errorCode=${resC.errorCode}, message="${resC.errorMessage}"`);
  if (
    resC.allowed === false &&
    resC.errorCode === "teacher-not-found" &&
    resC.errorMessage === "Teacher profile not found. Contact administrator."
  ) {
    console.log("[PASS] Scenario C: Access correctly blocked for missing teacher profile.");
    passed++;
  } else {
    console.error(`[FAIL] Scenario C expected teacher-not-found, got: ${JSON.stringify(resC)}`);
    failed++;
  }

  console.log(`\n=== VALIDATION SUMMARY: ${passed} passed, ${failed} failed ===`);
  return failed;
}

async function teardown() {
  if (testEnv) {
    await testEnv.cleanup();
  }
}

(async () => {
  console.log("============================================================");
  console.log("  Madrasa Sofa: Teacher Profile Validation Emulator Test");
  console.log("============================================================");
  console.log(`Emulator host: 127.0.0.1:8080`);
  console.log(`Rules file:    ${RULES_PATH}\n`);

  try {
    await setup();
    const failures = await runTests();
    await teardown();
    process.exit(failures > 0 ? 1 : 0);
  } catch (err) {
    console.error("\n[FATAL] Test runner error:", err);
    await teardown();
    process.exit(2);
  }
})();
