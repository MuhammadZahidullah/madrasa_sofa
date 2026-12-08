/**
 * Local Firebase Admin SDK script to create an Institution Admin
 * in project: madrasa-sofa-app-pk
 *
 * Requirements:
 * - Interactively prompts for institutionId, admin name, email, and password.
 * - Validates target institution exists and isActive is true.
 * - Checks for duplicate email accounts in Auth and Firestore.
 * - Creates Firebase Auth user and /users/{uid} document (role="admin", isActive=true, institutionId).
 * - Automatically rolls back the Auth user if Firestore write fails.
 * - Requires explicit "YES" confirmation before writing any data.
 * - Never logs or hardcodes passwords or credentials.
 * - Windows PowerShell & cross-platform interactive stdin compatibility.
 *
 * Usage:
 *   PowerShell / CMD / Bash:
 *     node scripts/create_institution_admin.js <path-to-serviceAccountKey.json>
 *
 *   Using environment variable for credentials:
 *     $env:GOOGLE_APPLICATION_CREDENTIALS="<path-to-serviceAccountKey.json>"
 *     node scripts/create_institution_admin.js
 */

const path = require('path');
module.paths.push(path.join(__dirname, 'node_modules'));

const fs = require('fs');
const readline = require('readline');
const { initializeApp, cert, applicationDefault } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');

const EXPECTED_PROJECT_ID = 'madrasa-sofa-app-pk';

function askQuestion(query) {
  const rl = readline.createInterface({
    input: process.stdin,
    output: process.stdout,
  });

  return new Promise((resolve) => {
    rl.question(query, (answer) => {
      rl.close();
      resolve(answer.trim());
    });
  });
}

function askPassword(query) {
  return new Promise((resolve) => {
    const rl = readline.createInterface({
      input: process.stdin,
      output: process.stdout,
    });

    let isMuted = false;
    rl._writeToOutput = function (stringToWrite) {
      if (isMuted) {
        if (stringToWrite.includes('\r') || stringToWrite.includes('\n')) {
          process.stdout.write('\n');
        } else if (stringToWrite.includes('\b') || stringToWrite.includes('\x1b')) {
          process.stdout.write('\b \b');
        } else {
          process.stdout.write('*');
        }
      } else {
        process.stdout.write(stringToWrite);
      }
    };

    process.stdout.write(query);
    isMuted = true;

    rl.question('', (answer) => {
      isMuted = false;
      rl.close();
      resolve(answer.trim());
    });
  });
}

async function main() {
  console.log('===============================================================');
  console.log('  Madrasa Sofa - Create Institution Admin');
  console.log(`  Target Project: ${EXPECTED_PROJECT_ID}`);
  console.log('===============================================================');

  // 1. Resolve Service Account Key Path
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
      console.error(
        `\n[ERROR] Project mismatch! Service account belongs to "${serviceAccount.project_id}", expected "${EXPECTED_PROJECT_ID}".`
      );
      process.exit(1);
    }

    app = initializeApp({
      credential: cert(serviceAccount),
      projectId: EXPECTED_PROJECT_ID,
    });
  } else {
    try {
      app = initializeApp({
        credential: applicationDefault(),
        projectId: EXPECTED_PROJECT_ID,
      });
    } catch (initErr) {
      console.error('\n[ERROR] No service account key provided and Application Default Credentials not available.');
      console.error('Please pass the path to your service account key file as an argument:');
      console.error('  node scripts/create_institution_admin.js <path-to-serviceAccountKey.json>');
      process.exit(1);
    }
  }

  const auth = getAuth(app);
  const db = getFirestore(app);

  // 2. Interactive input: Institution ID
  const institutionId = await askQuestion('\nEnter Institution ID: ');
  if (!institutionId) {
    console.error('\n[ERROR] Institution ID is required.');
    process.exit(1);
  }

  // 3. Verify institution exists and is active
  console.log(`\nVerifying institution "${institutionId}" in Firestore...`);
  const instDocRef = db.collection('institutions').doc(institutionId);
  const instDocSnap = await instDocRef.get();

  if (!instDocSnap.exists) {
    console.error(`\n[ERROR] Institution with ID "${institutionId}" does not exist in Firestore.`);
    process.exit(1);
  }

  const instData = instDocSnap.data() || {};
  console.log('✓ Found Institution:');
  console.log(`  - Name:     ${instData.name || '(No name set)'}`);
  console.log(`  - Code:     ${instData.code || '(No code set)'}`);
  console.log(`  - Active:   ${instData.isActive === true ? 'YES' : 'NO'}`);

  if (instData.isActive !== true) {
    console.error(`\n[ERROR] Institution "${instData.name || institutionId}" is INACTIVE.`);
    console.error('Admins can only be created for active institutions.');
    process.exit(1);
  }

  // 4. Interactive input: Admin Full Name
  const adminName = await askQuestion('\nEnter Admin Full Name: ');
  if (!adminName || adminName.length < 2) {
    console.error('\n[ERROR] Admin name must be at least 2 characters long.');
    process.exit(1);
  }

  // 5. Interactive input: Admin Email
  const adminEmail = await askQuestion('Enter Admin Email: ');
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  if (!adminEmail || !emailRegex.test(adminEmail.toLowerCase())) {
    console.error('\n[ERROR] A valid email address is required.');
    process.exit(1);
  }
  const normalizedEmail = adminEmail.toLowerCase().trim();

  // 6. Check for duplicate email accounts in Auth & Firestore
  console.log(`\nChecking email uniqueness for "${normalizedEmail}"...`);

  // Check Firebase Auth
  try {
    const existingAuthUser = await auth.getUserByEmail(normalizedEmail);
    console.error(`\n[ERROR] A user with email "${normalizedEmail}" already exists in Firebase Auth (UID: ${existingAuthUser.uid}).`);
    process.exit(1);
  } catch (authLookupErr) {
    if (authLookupErr.code !== 'auth/user-not-found') {
      console.error(`\n[ERROR] Failed to verify email in Firebase Auth: ${authLookupErr.message}`);
      process.exit(1);
    }
  }

  // Check Firestore /users collection
  const existingUsersQuery = await db.collection('users')
    .where('email', '==', normalizedEmail)
    .limit(1)
    .get();

  if (!existingUsersQuery.empty) {
    console.error(`\n[ERROR] A user with email "${normalizedEmail}" already exists in Firestore /users collection.`);
    process.exit(1);
  }
  console.log('✓ Email is unique and available.');

  // 7. Interactive input: Admin Password & Confirmation
  let password = '';
  while (!password) {
    const initialPassword = await askPassword('Enter Admin Password (min 6 characters): ');
    if (!initialPassword || initialPassword.length < 6) {
      console.error('\n[ERROR] Password must be at least 6 characters long.\n');
      continue;
    }

    const confirmPassword = await askPassword('Confirm Admin Password: ');
    if (initialPassword !== confirmPassword) {
      console.error('\n[ERROR] Passwords do not match. Please try again.\n');
      continue;
    }

    password = initialPassword;
    console.log('✓ Password confirmed.');
  }

  // 8. Present planned changes and ask for explicit confirmation
  console.log('\n---------------------------------------------------------------');
  console.log('PLANNED CHANGES:');
  console.log(`  • Target Institution: ${instData.name || institutionId} (${institutionId})`);
  console.log(`  • Admin Name:         ${adminName}`);
  console.log(`  • Admin Email:        ${normalizedEmail}`);
  console.log("  • Role:               'admin'");
  console.log('  • isActive:           true');
  console.log('  • Password:           [PROTECTED - NOT LOGGED]');
  console.log('---------------------------------------------------------------');
  console.log('WARNING: This will create an administrative account with tenant access.');

  let confirmation = '';
  while (!confirmation) {
    confirmation = await askQuestion('\nType "YES" to confirm and create this institution admin: ');
    if (!confirmation) {
      console.log('Please enter YES to confirm or NO to abort.');
    }
  }

  if (confirmation.toUpperCase() !== 'YES') {
    console.log(`\n[ABORTED] Confirmation was "${confirmation}" (expected "YES"). No changes were made.`);
    process.exit(0);
  }

  // 9. Execute Creation with Rollback
  console.log('\nCreating user in Firebase Auth...');
  let createdAuthUser;
  try {
    createdAuthUser = await auth.createUser({
      email: normalizedEmail,
      password: password,
      displayName: adminName,
      disabled: false,
    });
  } catch (authCreateErr) {
    console.error(`\n[ERROR] Failed to create Firebase Auth user: ${authCreateErr.message}`);
    process.exit(1);
  }

  console.log(`✓ Auth user created successfully (UID: ${createdAuthUser.uid}).`);
  console.log('Creating Firestore document: /users/' + createdAuthUser.uid + '...');

  try {
    await db.collection('users').doc(createdAuthUser.uid).set({
      uid: createdAuthUser.uid,
      name: adminName,
      email: normalizedEmail,
      role: 'admin',
      institutionId: institutionId,
      isActive: true,
      createdAt: FieldValue.serverTimestamp(),
      createdBy: 'script_create_institution_admin',
    });
  } catch (firestoreWriteErr) {
    console.error('\n[CRITICAL ERROR] Firestore write failed:', firestoreWriteErr.message);
    console.log('Rolling back: deleting newly created Auth user to prevent orphaned records...');
    try {
      await auth.deleteUser(createdAuthUser.uid);
      console.log('✓ Successfully rolled back: Auth user deleted.');
    } catch (rollbackErr) {
      console.error('[CRITICAL] Failed to rollback Auth user:', rollbackErr.message);
    }
    process.exit(1);
  }

  console.log('\n✓ SUCCESS: Institution Admin successfully created.');
  console.log(`  - Auth UID:       ${createdAuthUser.uid}`);
  console.log(`  - Admin Name:     ${adminName}`);
  console.log(`  - Admin Email:    ${normalizedEmail}`);
  console.log('  - Role:           admin');
  console.log(`  - Institution ID: ${institutionId}`);
  console.log('  - isActive:       true');
  console.log('===============================================================\n');
}

main().catch((err) => {
  console.error('\n[UNEXPECTED ERROR]:', err);
  process.exit(1);
});
