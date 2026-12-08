/**
 * One-time local Firebase Admin SDK script to bootstrap the first Super Admin
 * in project: madrasa-sofa-app-pk
 *
 * Requirements:
 * - Supplies target user UID via environment variable: SUPER_ADMIN_UID (or TARGET_UID)
 * - Verifies the target user exists in Firebase Auth
 * - Prompts for explicit user confirmation before applying any changes
 * - Sets /users/{uid} fields: role = 'superAdmin', isActive = true, institutionId = null
 * - Preserves existing profile fields (name, email, createdAt, etc.)
 * - Never hardcodes or logs private keys or secrets
 *
 * Usage:
 *   PowerShell:
 *     $env:SUPER_ADMIN_UID="<TARGET_FIREBASE_AUTH_UID>"
 *     node scripts/bootstrap_super_admin.js <path-to-serviceAccountKey.json>
 *
 *   Command Prompt (CMD):
 *     set SUPER_ADMIN_UID=<TARGET_FIREBASE_AUTH_UID>
 *     node scripts/bootstrap_super_admin.js <path-to-serviceAccountKey.json>
 *
 *   Bash / Linux / macOS:
 *     SUPER_ADMIN_UID="<TARGET_FIREBASE_AUTH_UID>" node scripts/bootstrap_super_admin.js <path-to-serviceAccountKey.json>
 */

const path = require('path');
module.paths.push(path.join(__dirname, 'node_modules'));

const fs = require('fs');
const readline = require('readline');
const { initializeApp, cert, applicationDefault } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');

const EXPECTED_PROJECT_ID = 'madrasa-sofa-app-pk';

function askConfirmation(promptMessage) {
  const rl = readline.createInterface({
    input: process.stdin,
    output: process.stdout,
  });

  return new Promise((resolve) => {
    rl.question(promptMessage, (answer) => {
      rl.close();
      resolve(answer.trim());
    });
  });
}

async function main() {
  console.log('===============================================================');
  console.log('  Madrasa Sofa - Bootstrap Super Admin');
  console.log(`  Target Project: ${EXPECTED_PROJECT_ID}`);
  console.log('===============================================================');

  // 1. Resolve Target UID from environment variable
  const targetUid = (process.env.SUPER_ADMIN_UID || process.env.TARGET_UID || '').trim();
  if (!targetUid) {
    console.error('\n[ERROR] Missing required environment variable: SUPER_ADMIN_UID');
    console.error('Please specify the Firebase Auth UID of the user to be upgraded.');
    console.error('\nExample usage:');
    console.error('  PowerShell:');
    console.error('    $env:SUPER_ADMIN_UID="your-firebase-auth-uid"');
    console.error('    node scripts/bootstrap_super_admin.js <path-to-serviceAccountKey.json>');
    console.error('  CMD:');
    console.error('    set SUPER_ADMIN_UID=your-firebase-auth-uid');
    console.error('    node scripts/bootstrap_super_admin.js <path-to-serviceAccountKey.json>');
    process.exit(1);
  }

  // 2. Resolve Service Account Key Path
  const cliKeyPath = process.argv[2];
  const envKeyPath = process.env.GOOGLE_APPLICATION_CREDENTIALS || process.env.SERVICE_ACCOUNT_KEY_PATH;
  const keyPath = cliKeyPath || envKeyPath;

  let app;
  if (keyPath) {
    if (!fs.existsSync(keyPath)) {
      console.error(`\n[ERROR] Service account file not found at: ${keyPath}`);
      process.exit(1);
    }

    let serviceAccount;
    try {
      serviceAccount = JSON.parse(fs.readFileSync(keyPath, 'utf8'));
    } catch (parseErr) {
      console.error('\n[ERROR] Failed to parse service account JSON file.');
      process.exit(1);
    }

    if (serviceAccount.project_id && serviceAccount.project_id !== EXPECTED_PROJECT_ID) {
      console.error(`\n[ERROR] Project mismatch! Service account belongs to "${serviceAccount.project_id}", expected "${EXPECTED_PROJECT_ID}".`);
      process.exit(1);
    }

    app = initializeApp({
      credential: cert(serviceAccount),
      projectId: EXPECTED_PROJECT_ID,
    });
  } else {
    // Attempt Application Default Credentials
    try {
      app = initializeApp({
        credential: applicationDefault(),
        projectId: EXPECTED_PROJECT_ID,
      });
    } catch (initErr) {
      console.error('\n[ERROR] No service account key provided and Application Default Credentials not available.');
      console.error('Please pass the path to your service account key file as an argument:');
      console.error('  node scripts/bootstrap_super_admin.js <path-to-serviceAccountKey.json>');
      process.exit(1);
    }
  }

  const auth = getAuth(app);
  const db = getFirestore(app);

  // 3. Verify user in Firebase Auth
  console.log(`\nVerifying user "${targetUid}" in Firebase Auth...`);
  let authUser;
  try {
    authUser = await auth.getUser(targetUid);
  } catch (authErr) {
    if (authErr.code === 'auth/user-not-found') {
      console.error(`\n[ERROR] No user found with UID "${targetUid}" in Firebase Auth.`);
    } else {
      console.error(`\n[ERROR] Failed to look up user in Firebase Auth: ${authErr.message}`);
    }
    process.exit(1);
  }

  console.log('✓ Found user in Firebase Auth:');
  console.log(`  - Auth UID:      ${authUser.uid}`);
  console.log(`  - Auth Email:    ${authUser.email || '(No email set)'}`);
  console.log(`  - Display Name:  ${authUser.displayName || '(No display name)'}`);
  console.log(`  - Disabled:      ${authUser.disabled ? 'YES' : 'NO'}`);

  // 4. Fetch Firestore user profile
  console.log(`\nInspecting Firestore document: /users/${targetUid}...`);
  const userDocRef = db.collection('users').doc(targetUid);
  const userDocSnap = await userDocRef.get();

  let existingData = {};
  if (userDocSnap.exists) {
    existingData = userDocSnap.data() || {};
    console.log('✓ Existing Firestore /users document found:');
    console.log(`  - Current Role:          ${existingData.role || '(None)'}`);
    console.log(`  - Current isActive:      ${existingData.isActive}`);
    console.log(`  - Current Institution ID: ${existingData.institutionId || '(None)'}`);
    console.log(`  - Profile Name:          ${existingData.name || '(None)'}`);
    console.log(`  - Profile Email:         ${existingData.email || '(None)'}`);
  } else {
    console.log('! No existing Firestore /users document found. A new profile will be created.');
  }

  // 5. Present planned changes and ask for explicit confirmation
  console.log('\n---------------------------------------------------------------');
  console.log('PLANNED CHANGES FOR /users/' + targetUid + ':');
  console.log("  • role:          'superAdmin'");
  console.log('  • isActive:      true');
  console.log('  • institutionId: null');
  if (!userDocSnap.exists) {
    console.log(`  • name:          '${authUser.displayName || 'Super Admin'}'`);
    console.log(`  • email:         '${authUser.email || ''}'`);
    console.log("  • createdAt:     [serverTimestamp]");
  }
  console.log("  • updatedAt:     [serverTimestamp]");
  console.log('---------------------------------------------------------------');
  console.log('WARNING: This action grants elevated Super Admin access across the application.');

  const answer = await askConfirmation('\nType "YES" to confirm and apply these changes: ');

  if (answer.toUpperCase() !== 'YES') {
    console.log('\n[ABORTED] Confirmation not received ("' + answer + '"). No changes were made.');
    process.exit(0);
  }

  // 6. Apply updates safely
  console.log('\nApplying changes to Firestore...');
  if (userDocSnap.exists) {
    const updatePayload = {
      role: 'superAdmin',
      isActive: true,
      institutionId: null,
      updatedAt: FieldValue.serverTimestamp(),
    };

    // Ensure required basic fields are populated if they were missing
    if (!existingData.name && (authUser.displayName || 'Super Admin')) {
      updatePayload.name = authUser.displayName || 'Super Admin';
    }
    if (!existingData.email && authUser.email) {
      updatePayload.email = authUser.email;
    }

    await userDocRef.update(updatePayload);
  } else {
    await userDocRef.set({
      uid: targetUid,
      name: authUser.displayName || 'Super Admin',
      email: authUser.email || '',
      role: 'superAdmin',
      isActive: true,
      institutionId: null,
      createdAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    });
  }

  console.log('\n✓ SUCCESS: User has been upgraded to Super Admin.');
  console.log(`  Document: /users/${targetUid}`);
  console.log('  Role: superAdmin');
  console.log('  isActive: true');
  console.log('  institutionId: null');
  console.log('===============================================================\n');
}

main().catch((err) => {
  console.error('\n[UNEXPECTED ERROR]:', err);
  process.exit(1);
});
