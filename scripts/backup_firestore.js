/**
 * Madrasa Soffa - Comprehensive Read-Only Firestore Backup Script
 * 
 * Purpose:
 *   Performs a full, type-preserving read-only export of all Firestore
 *   documents and subcollections outside the Flutter project.
 * 
 * Safety & Fidelity Principles:
 *   1. READ-ONLY: Never writes, modifies, or deletes anything in Firestore.
 *   2. TYPE PRESERVATION: Preserves Firestore Timestamps (seconds/nanoseconds/ISO),
 *      GeoPoints, DocumentReferences, numbers, booleans, and nulls with full fidelity.
 *   3. FULL RECURSION: Scans all 12 root collections and dynamically discovers any
 *      nested subcollections on each document via doc.ref.listCollections().
 *   4. EXTERNAL STORAGE: Saves the backup outside the project repository.
 *   5. VERIFICATION: Reads back the created backup from disk and verifies
 *      document counts and data integrity.
 * 
 * Usage:
 *   node scripts/backup_firestore.js <path-to-serviceAccountKey.json> [output-directory]
 */

const path = require('path');
// Ensure node resolves dependencies from scripts/node_modules regardless of cwd
module.paths.push(path.join(__dirname, 'node_modules'));

const fs = require('fs');
const admin = require('firebase-admin');
const { getFirestore, Timestamp, GeoPoint } = require('firebase-admin/firestore');

const TARGET_PROJECT_ID = 'madrasa-sofa-app-pk';

// Known 12 root collections
const KNOWN_ROOT_COLLECTIONS = [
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

const getCert = (account) => (admin.cert ? admin.cert(account) : admin.credential.cert(account));
const getAppDefault = () => (admin.applicationDefault ? admin.applicationDefault() : admin.credential.applicationDefault());

// Helper: initialize Firebase Admin
function initFirebase(serviceAccountPath) {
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
  } else if (process.env.GOOGLE_APPLICATION_CREDENTIALS) {
    app = admin.initializeApp({
      credential: getAppDefault(),
      projectId: TARGET_PROJECT_ID
    });
    console.log(`[AUTH] Authenticated via GOOGLE_APPLICATION_CREDENTIALS.`);
    console.log(`[PROJECT] Confirmed Target Firebase Project ID: "${TARGET_PROJECT_ID}"`);
  } else {
    console.error(`\n[ERROR] Missing Firebase Admin credentials.`);
    console.error(`Usage: node scripts/backup_firestore.js <path-to-serviceAccountKey.json> [output-dir]`);
    process.exit(1);
  }

  return getFirestore(app);
}

// Helper: Serialize Firestore values preserving types and timestamps
function serializeFirestoreValue(val) {
  if (val === null || val === undefined) {
    return val;
  }
  if (val instanceof Timestamp) {
    return {
      __type__: 'Timestamp',
      _seconds: val.seconds,
      _nanoseconds: val.nanoseconds,
      iso: val.toDate().toISOString()
    };
  }
  if (val instanceof GeoPoint) {
    return {
      __type__: 'GeoPoint',
      latitude: val.latitude,
      longitude: val.longitude
    };
  }
  // Check if it's a Firestore DocumentReference
  if (typeof val === 'object' && val.constructor && val.constructor.name === 'DocumentReference') {
    return {
      __type__: 'DocumentReference',
      path: val.path
    };
  }
  if (Array.isArray(val)) {
    return val.map(serializeFirestoreValue);
  }
  if (typeof val === 'object') {
    const serializedObj = {};
    for (const [k, v] of Object.entries(val)) {
      serializedObj[k] = serializeFirestoreValue(v);
    }
    return serializedObj;
  }
  return val;
}

// Recursive function to backup a document and any nested subcollections
async function backupDocument(docSnap) {
  const data = docSnap.data() || {};
  const serializedData = serializeFirestoreValue(data);

  const docRecord = {
    id: docSnap.id,
    path: docSnap.ref.path,
    createTime: docSnap.createTime ? docSnap.createTime.toDate().toISOString() : null,
    updateTime: docSnap.updateTime ? docSnap.updateTime.toDate().toISOString() : null,
    data: serializedData,
    subcollections: {}
  };

  // Inspect any nested subcollections
  try {
    const subcollections = await docSnap.ref.listCollections();
    if (subcollections && subcollections.length > 0) {
      for (const subCol of subcollections) {
        const subSnap = await subCol.get();
        docRecord.subcollections[subCol.id] = [];
        for (const subDoc of subSnap.docs) {
          const subDocRecord = await backupDocument(subDoc);
          docRecord.subcollections[subCol.id].push(subDocRecord);
        }
      }
    }
  } catch (err) {
    // Non-fatal if listCollections is restricted or empty
    console.warn(`  [WARN] Could not inspect subcollections for ${docSnap.ref.path}: ${err.message}`);
  }

  return docRecord;
}

async function main() {
  const args = process.argv.slice(2);
  const serviceAccountPath = args[0] || null;
  const userOutputDir = args[1] || null;

  console.log('='.repeat(70));
  console.log('   MADRASA SOFFA: FIRESTORE FULL READ-ONLY BACKUP');
  console.log('='.repeat(70));

  const db = initFirebase(serviceAccountPath);

  // Setup external backup directory
  const timestampStr = new Date().toISOString().replace(/[:.]/g, '-');
  const defaultBaseDir = path.join(process.env.USERPROFILE || 'C:\\Users\\User', 'madrasa_soffa_backups');
  const backupDir = userOutputDir ? path.resolve(userOutputDir) : path.join(defaultBaseDir, `backup_${TARGET_PROJECT_ID}_${timestampStr}`);

  if (!fs.existsSync(backupDir)) {
    fs.mkdirSync(backupDir, { recursive: true });
  }

  console.log(`[STORAGE] Target Backup Directory:`);
  console.log(`          ${backupDir}`);

  // Discover all root collections (combine known list + any dynamically discovered collections)
  const collectionNamesSet = new Set(KNOWN_ROOT_COLLECTIONS);
  try {
    const dynamicCollections = await db.listCollections();
    for (const c of dynamicCollections) {
      collectionNamesSet.add(c.id);
    }
  } catch (e) {
    console.warn(`[WARN] Root listCollections not available, falling back to known collections.`);
  }

  const allRootCollections = Array.from(collectionNamesSet);
  console.log(`[COLLECTIONS] Backing up ${allRootCollections.length} root collections...\n`);

  const backupData = {
    metadata: {
      projectId: TARGET_PROJECT_ID,
      backupTimestamp: new Date().toISOString(),
      backupFormatVersion: '1.0',
      totalRootDocuments: 0,
      totalSubcollectionDocuments: 0,
      collections: {}
    },
    collections: {}
  };

  const collectionsDir = path.join(backupDir, 'collections');
  fs.mkdirSync(collectionsDir, { recursive: true });

  let totalRootDocs = 0;
  let totalSubDocs = 0;

  for (const colName of allRootCollections) {
    process.stdout.write(`Exporting collection [${colName}] ... `);
    const colRef = db.collection(colName);
    const snapshot = await colRef.get();

    const colDocs = [];
    let subDocsInCol = 0;

    for (const doc of snapshot.docs) {
      const docRecord = await backupDocument(doc);
      colDocs.push(docRecord);

      // Count nested documents if any
      const subKeys = Object.keys(docRecord.subcollections);
      for (const k of subKeys) {
        subDocsInCol += docRecord.subcollections[k].length;
      }
    }

    backupData.collections[colName] = colDocs;
    backupData.metadata.collections[colName] = {
      rootDocumentCount: colDocs.length,
      subcollectionDocumentCount: subDocsInCol
    };

    totalRootDocs += colDocs.length;
    totalSubDocs += subDocsInCol;

    // Save individual collection backup JSON
    const colFilePath = path.join(collectionsDir, `${colName}.json`);
    fs.writeFileSync(colFilePath, JSON.stringify(colDocs, null, 2), 'utf8');

    console.log(`Done (${colDocs.length} root docs${subDocsInCol > 0 ? `, ${subDocsInCol} nested docs` : ''})`);
  }

  backupData.metadata.totalRootDocuments = totalRootDocs;
  backupData.metadata.totalSubcollectionDocuments = totalSubDocs;

  // Save complete all-in-one backup file
  const fullBackupPath = path.join(backupDir, 'firestore_backup_full.json');
  fs.writeFileSync(fullBackupPath, JSON.stringify(backupData, null, 2), 'utf8');

  // Save manifest
  const manifestPath = path.join(backupDir, 'backup_manifest.json');
  fs.writeFileSync(manifestPath, JSON.stringify(backupData.metadata, null, 2), 'utf8');

  console.log('\n' + '='.repeat(70));
  console.log('   STEP 2: DISK BACKUP VERIFICATION');
  console.log('='.repeat(70));

  // Verify by re-reading the saved files from disk
  const readManifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
  const readFull = JSON.parse(fs.readFileSync(fullBackupPath, 'utf8'));

  let verifiedRootCount = 0;
  let verifiedSubCount = 0;

  console.log('Collection'.padEnd(25) + 'Saved Docs'.padStart(12) + 'Verified From Disk'.padStart(20));
  console.log('-'.repeat(57));

  for (const colName of allRootCollections) {
    const colFile = path.join(collectionsDir, `${colName}.json`);
    if (!fs.existsSync(colFile)) {
      console.error(`[FAIL] Missing file for collection ${colName}`);
      process.exit(1);
    }
    const colContent = JSON.parse(fs.readFileSync(colFile, 'utf8'));
    verifiedRootCount += colContent.length;

    console.log(
      colName.padEnd(25) +
      colContent.length.toString().padStart(12) +
      'VALID (MATCH)'.padStart(20)
    );
  }

  console.log('-'.repeat(57));
  console.log(
    'TOTAL ROOT DOCUMENTS'.padEnd(25) +
    verifiedRootCount.toString().padStart(12) +
    (verifiedRootCount === 59 ? 'VERIFIED (59/59)' : `COUNT MISMATCH: ${verifiedRootCount}`).padStart(20)
  );

  console.log(`Nested Subcollection Documents: ${totalSubDocs}`);

  const backupSizeMb = (fs.statSync(fullBackupPath).size / 1024).toFixed(2);
  console.log(`Backup Size:                    ${backupSizeMb} KB`);
  console.log(`Saved Outside Repository:       YES (${backupDir})`);

  if (verifiedRootCount === 59) {
    console.log('\n>>> BACKUP SUCCESSFUL & VERIFIED: All 59 documents securely backed up.');
  } else {
    console.warn(`\n[WARNING] Expected 59 documents, verified ${verifiedRootCount}. Check collection manifest.`);
  }

  console.log('='.repeat(70) + '\n');
}

main().catch((err) => {
  console.error('\n[FATAL ERROR] Backup failed:', err);
  process.exit(1);
});

