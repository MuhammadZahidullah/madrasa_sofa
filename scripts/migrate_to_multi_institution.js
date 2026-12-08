/**
 * Madrasa Soffa - Multi-Institution Safe Firestore Migration Script
 * 
 * Purpose:
 *   Prepares existing single-institution Madrasa Soffa data for multi-tenancy
 *   by backfilling `institutionId: 'inst_madrasa_soffa'` across all 12 legacy
 *   root Firestore collections.
 * 
 * Safety Principles:
 *   1. READ-ONLY BY DEFAULT: Runs in dry-run mode unless --apply, --confirm, and
 *      --backup-confirmed are all explicitly supplied.
 *   2. NON-DESTRUCTIVE: Never overwrites existing non-null institutionId values.
 *   3. ZERO SCHEMA IMPACT: Preserves all existing fields, document IDs, and timestamps.
 *   4. BATCH & MEMORY SAFE: Uses paginated reads (500 docs/page) and batches writes (400 ops/batch).
 *   5. VERIFIED APPLY: Creates the default institution document only during apply mode,
 *      and executes a post-migration verification audit.
 * 
 * Prerequisites:
 *   - Service account JSON key with Firestore read/write permissions OR
 *     local Firestore emulator running with FIRESTORE_EMULATOR_HOST.
 * 
 * Usage:
 *   # 1. Dry Run (Default, Read-Only Preview):
 *   node scripts/migrate_to_multi_institution.js path/to/serviceAccountKey.json
 * 
 *   # 2. Dry Run Explicit Flag:
 *   node scripts/migrate_to_multi_institution.js path/to/serviceAccountKey.json --dry-run
 * 
 *   # 3. Live Apply (Requires explicit confirmation flags):
 *   node scripts/migrate_to_multi_institution.js path/to/serviceAccountKey.json --apply --confirm --backup-confirmed
 * 
 * Backup Procedure before applying:
 *   gcloud firestore export gs://<YOUR_BACKUP_BUCKET>/madrasa_soffa_backup_<DATE>
 */

const path = require('path');
// Ensure node resolves dependencies from scripts/node_modules regardless of cwd
module.paths.push(path.join(__dirname, 'node_modules'));

const fs = require('fs');
const admin = require('firebase-admin');
const { getFirestore, FieldPath, FieldValue } = require('firebase-admin/firestore');

// Helper to get cert / applicationDefault across firebase-admin versions
const getCert = (account) => (admin.cert ? admin.cert(account) : admin.credential.cert(account));
const getAppDefault = () => (admin.applicationDefault ? admin.applicationDefault() : admin.credential.applicationDefault());

// Configuration
const TARGET_PROJECT_ID = 'madrasa-sofa-app-pk';
const DEFAULT_INSTITUTION_ID = 'inst_madrasa_soffa';
const DEFAULT_INSTITUTION_NAME = 'Madrasa Soffa';
const DEFAULT_INSTITUTION_CODE = 'SOFFA';
const INSTITUTIONS_COLLECTION = 'institutions';

// The 12 legacy root collections to migrate
const ROOT_COLLECTIONS = [
  'users',
  'classes',
  'subjects',
  'exams',
  'teachers',
  'students',
  'attendance',
  'marks',
  'teachingAssignments',
  'teacherClassAccess',
  'feePayments',
  'lessonProgress'
];

const READ_PAGE_SIZE = 500;
const BATCH_WRITE_SIZE = 400; // Well within Firestore 500-op limit

// Helper: parse CLI arguments
function parseArgs() {
  const rawArgs = process.argv.slice(2);
  const flags = new Set(rawArgs.filter(a => a.startsWith('--')));
  const nonFlags = rawArgs.filter(a => !a.startsWith('--'));

  const isApply = flags.has('--apply');
  const hasConfirm = flags.has('--confirm');
  const hasBackupConfirmed = flags.has('--backup-confirmed');
  const isExplicitDryRun = flags.has('--dry-run');
  const isExplicitEmulator = flags.has('--emulator');

  return {
    serviceAccountPath: nonFlags[0] || null,
    isDryRun: !isApply || isExplicitDryRun,
    isApply,
    hasConfirm,
    hasBackupConfirmed,
    isExplicitEmulator
  };
}

// Helper: initialize Firebase Admin
function initFirebase(serviceAccountPath, isExplicitEmulator) {
  let app;

  if (serviceAccountPath) {
    if (!fs.existsSync(serviceAccountPath)) {
      console.error(`\n[ERROR] Service account file not found at: ${serviceAccountPath}`);
      process.exit(1);
    }
    const serviceAccount = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf8'));
    if (serviceAccount.project_id && serviceAccount.project_id !== TARGET_PROJECT_ID) {
      console.error(`\n[ERROR] Service account project_id "${serviceAccount.project_id}" does not match target project "${TARGET_PROJECT_ID}".`);
      process.exit(1);
    }
    app = admin.initializeApp({
      credential: getCert(serviceAccount),
      projectId: TARGET_PROJECT_ID
    });
    console.log(`[AUTH] Authenticated via service account file.`);
    console.log(`[PROJECT] Confirmed Target Firebase Project ID: "${TARGET_PROJECT_ID}"`);
  } else if (isExplicitEmulator && process.env.FIRESTORE_EMULATOR_HOST) {
    app = admin.initializeApp({
      projectId: TARGET_PROJECT_ID
    });
    console.log(`[AUTH] Connected to Firestore Emulator: ${process.env.FIRESTORE_EMULATOR_HOST}`);
    console.log(`[PROJECT] Target Project ID: "${TARGET_PROJECT_ID}"`);
  } else if (process.env.GOOGLE_APPLICATION_CREDENTIALS) {
    app = admin.initializeApp({
      credential: getAppDefault(),
      projectId: TARGET_PROJECT_ID
    });
    console.log(`[AUTH] Authenticated via GOOGLE_APPLICATION_CREDENTIALS.`);
    console.log(`[PROJECT] Confirmed Target Firebase Project ID: "${TARGET_PROJECT_ID}"`);
  } else {
    console.error(`\n[ERROR] Missing Firebase Admin credentials.`);
    console.error(`Target Project: ${TARGET_PROJECT_ID}`);
    console.error(`\nTo run the migration, provide a service account key or set credentials:`);
    console.error(`  node scripts/migrate_to_multi_institution.js <path-to-serviceAccountKey.json>`);
    console.error(`\nOr in Windows PowerShell:`);
    console.error(`  $env:GOOGLE_APPLICATION_CREDENTIALS="C:\\path\\to\\serviceAccountKey.json"`);
    console.error(`  node scripts/migrate_to_multi_institution.js`);
    process.exit(1);
  }

  return getFirestore(app);
}

// Helper: Paginated document stream
async function* paginateCollection(db, collectionName, pageSize = READ_PAGE_SIZE) {
  let lastDoc = null;
  while (true) {
    let query = db.collection(collectionName).orderBy(FieldPath.documentId()).limit(pageSize);
    if (lastDoc) {
      query = query.startAfter(lastDoc);
    }
    const snapshot = await query.get();
    if (snapshot.empty) {
      break;
    }
    for (const doc of snapshot.docs) {
      yield doc;
    }
    if (snapshot.docs.length < pageSize) {
      break;
    }
    lastDoc = snapshot.docs[snapshot.docs.length - 1];
  }
}

// Print formatted section banner
function printBanner(title) {
  console.log('\n' + '='.repeat(70));
  console.log(`   ${title}`);
  console.log('='.repeat(70));
}

async function run() {
  const {
    serviceAccountPath,
    isDryRun,
    isApply,
    hasConfirm,
    hasBackupConfirmed,
    isExplicitEmulator
  } = parseArgs();

  printBanner('MADRASA SOFFA: MULTI-INSTITUTION FIRESTORE MIGRATION');
  console.log(`Target Default Institution ID: "${DEFAULT_INSTITUTION_ID}"`);
  console.log(`Root Collections to Inspect:    ${ROOT_COLLECTIONS.length} collections`);

  if (isDryRun) {
    console.log(`Mode:                           DRY-RUN (Safe Read-Only Preview)`);
    console.log(`Writes:                         DISABLED (No documents will be created or modified)`);
  } else {
    console.log(`Mode:                           APPLY (Live Database Modification)`);
  }

  // Safety Gate: Ensure Apply mode is explicitly confirmed and backed up
  if (isApply) {
    if (!hasConfirm || !hasBackupConfirmed) {
      console.error('\n' + '!'.repeat(70));
      console.error(' [SAFETY BLOCK] APPLY MODE REQUIRES EXPLICIT CONFIRMATION');
      console.error('!'.repeat(70));
      console.error('\nYou attempted to run in --apply mode without confirming backup requirements.');
      console.error('To prevent accidental data alteration, live migration requires:');
      console.error('  1. Taking a verified full Firestore backup.');
      console.error('  2. Providing both --confirm and --backup-confirmed flags.');
      console.error('\nRequired Command:');
      console.error(`  node scripts/migrate_to_multi_institution.js <serviceAccountKey.json> --apply --confirm --backup-confirmed`);
      console.error('\nRecommended Backup Commands before running:');
      console.error('  # Via gcloud CLI:');
      console.error('  gcloud firestore export gs://<YOUR_BACKUP_BUCKET>/pre_multi_inst_backup_$(date +%Y%m%d)');
      console.error('  # Or trigger an export in Firebase Console -> Firestore -> Backups / GCP Console.');
      console.error('\nMigration aborted without making any changes.\n');
      process.exit(1);
    }
  }

  const db = initFirebase(serviceAccountPath, isExplicitEmulator);

  // 1. Inspect institutions collection and default institution document
  printBanner('STEP 1: DEFAULT INSTITUTION STATUS');
  const institutionRef = db.collection(INSTITUTIONS_COLLECTION).doc(DEFAULT_INSTITUTION_ID);
  const institutionSnap = await institutionRef.get();

  if (institutionSnap.exists) {
    console.log(`[STATUS] Default institution document ALREADY EXISTS:`);
    console.log(`         Path: ${INSTITUTIONS_COLLECTION}/${DEFAULT_INSTITUTION_ID}`);
    console.log(`         Data: ${JSON.stringify(institutionSnap.data())}`);
  } else {
    console.log(`[STATUS] Default institution document DOES NOT EXIST yet:`);
    console.log(`         Path: ${INSTITUTIONS_COLLECTION}/${DEFAULT_INSTITUTION_ID}`);
    if (isDryRun) {
      console.log(`         Action in Dry-Run: NOT created.`);
      console.log(`         Action in Apply:   Will be created automatically.`);
    } else {
      console.log(`         Action: Creating default institution document now...`);
      await institutionRef.set({
        name: DEFAULT_INSTITUTION_NAME,
        code: DEFAULT_INSTITUTION_CODE,
        isActive: true,
        createdAt: FieldValue.serverTimestamp(),
        updatedAt: FieldValue.serverTimestamp()
      });
      console.log(`         Created successfully!`);
    }
  }

  // 2. Inspect & Backfill Root Collections
  printBanner('STEP 2: SCANNING ROOT COLLECTIONS');

  const summary = [];
  let grandTotalDocs = 0;
  let grandTotalMissing = 0;
  let grandTotalAlreadyDefault = 0;
  let grandTotalConflicts = 0;

  for (const collectionName of ROOT_COLLECTIONS) {
    let totalInCol = 0;
    let missingInCol = 0;
    let alreadyDefaultInCol = 0;
    let conflictsInCol = 0;
    const missingDocRefs = [];
    const conflictSamples = [];

    process.stdout.write(`Scanning collection: [${collectionName}] ... `);

    for await (const doc of paginateCollection(db, collectionName, READ_PAGE_SIZE)) {
      totalInCol++;
      const data = doc.data() || {};
      const instId = data.institutionId;

      if (instId === undefined || instId === null || instId === '') {
        missingInCol++;
        missingDocRefs.push(doc.ref);
      } else if (instId === DEFAULT_INSTITUTION_ID) {
        alreadyDefaultInCol++;
      } else {
        conflictsInCol++;
        if (conflictSamples.length < 3) {
          conflictSamples.push({ id: doc.id, existingInstitutionId: instId });
        }
      }
    }

    console.log(`Done. (${totalInCol} docs found)`);

    // In Apply Mode: Batch update documents missing institutionId
    let migratedCount = 0;
    if (!isDryRun && missingDocRefs.length > 0) {
      process.stdout.write(`  -> Applying backfill to ${missingDocRefs.length} documents in batches of ${BATCH_WRITE_SIZE}... `);
      for (let i = 0; i < missingDocRefs.length; i += BATCH_WRITE_SIZE) {
        const chunk = missingDocRefs.slice(i, i + BATCH_WRITE_SIZE);
        const batch = db.batch();
        for (const docRef of chunk) {
          batch.update(docRef, {
            institutionId: DEFAULT_INSTITUTION_ID
          });
        }
        await batch.commit();
        migratedCount += chunk.length;
      }
      console.log(`Updated ${migratedCount} documents.`);
    }

    summary.push({
      collection: collectionName,
      total: totalInCol,
      missing: missingInCol,
      alreadyDefault: alreadyDefaultInCol,
      conflicts: conflictsInCol,
      conflictSamples,
      migrated: migratedCount
    });

    grandTotalDocs += totalInCol;
    grandTotalMissing += missingInCol;
    grandTotalAlreadyDefault += alreadyDefaultInCol;
    grandTotalConflicts += conflictsInCol;
  }

  // 3. Print Detailed Migration Summary Report
  printBanner('STEP 3: MIGRATION SUMMARY REPORT');

  console.log(
    'Collection'.padEnd(25) +
    'Total'.padStart(8) +
    'Missing'.padStart(10) +
    'AlreadySet'.padStart(12) +
    'Conflicts'.padStart(11) +
    (isDryRun ? '' : 'Migrated'.padStart(10))
  );
  console.log('-'.repeat(isDryRun ? 66 : 76));

  for (const s of summary) {
    console.log(
      s.collection.padEnd(25) +
      s.total.toString().padStart(8) +
      s.missing.toString().padStart(10) +
      s.alreadyDefault.toString().padStart(12) +
      s.conflicts.toString().padStart(11) +
      (isDryRun ? '' : s.migrated.toString().padStart(10))
    );
  }

  console.log('-'.repeat(isDryRun ? 66 : 76));
  console.log(
    'TOTAL'.padEnd(25) +
    grandTotalDocs.toString().padStart(8) +
    grandTotalMissing.toString().padStart(10) +
    grandTotalAlreadyDefault.toString().padStart(12) +
    grandTotalConflicts.toString().padStart(11) +
    (isDryRun ? '' : grandTotalMissing.toString().padStart(10))
  );

  // Report any conflicts (documents with other non-null institutionId)
  if (grandTotalConflicts > 0) {
    console.log('\n[NOTICE] Documents with foreign/non-default institutionId:');
    for (const s of summary) {
      if (s.conflicts > 0) {
        console.log(`  Collection: ${s.collection} (${s.conflicts} docs):`);
        for (const sample of s.conflictSamples) {
          console.log(`    - Doc ID: ${sample.id}, institutionId: "${sample.existingInstitutionId}" (PRESERVED, NOT OVERWRITTEN)`);
        }
      }
    }
  }

  // 4. Post-Migration Verification (Apply Mode Only)
  if (!isDryRun) {
    printBanner('STEP 4: POST-APPLY VERIFICATION');
    console.log('Running verification pass across all collections...');

    let verificationFailures = 0;
    for (const collectionName of ROOT_COLLECTIONS) {
      let remainingMissing = 0;
      for await (const doc of paginateCollection(db, collectionName, READ_PAGE_SIZE)) {
        const data = doc.data() || {};
        const instId = data.institutionId;
        if (instId === undefined || instId === null || instId === '') {
          remainingMissing++;
        }
      }
      if (remainingMissing > 0) {
        console.error(`  [FAIL] ${collectionName}: ${remainingMissing} documents still missing institutionId!`);
        verificationFailures++;
      } else {
        console.log(`  [PASS] ${collectionName}: 0 missing institutionId documents.`);
      }
    }

    const verifyInst = await institutionRef.get();
    if (verifyInst.exists && verifyInst.data().isActive === true) {
      console.log(`  [PASS] ${INSTITUTIONS_COLLECTION}/${DEFAULT_INSTITUTION_ID} exists and is active.`);
    } else {
      console.error(`  [FAIL] Default institution document verification failed!`);
      verificationFailures++;
    }

    if (verificationFailures === 0) {
      console.log('\n>>> VERIFICATION SUCCESS: All collections and default institution successfully validated!');
    } else {
      console.error(`\n>>> VERIFICATION ALERT: ${verificationFailures} issue(s) detected during verification.`);
    }
  } else {
    printBanner('DRY RUN COMPLETE');
    console.log('All 12 collections were inspected in read-only mode.');
    console.log(`Total documents found:          ${grandTotalDocs}`);
    console.log(`Documents to be backfilled:     ${grandTotalMissing}`);
    console.log(`Documents already up-to-date:   ${grandTotalAlreadyDefault}`);
    console.log(`Foreign/other documents:        ${grandTotalConflicts} (safely preserved)`);
    console.log('\nZero writes were performed against Firestore.');
  }

  console.log('\nMigration script completed.\n');
}

run().catch((error) => {
  console.error('\n[FATAL ERROR] Migration failed with unhandled exception:');
  console.error(error);
  process.exit(1);
});

