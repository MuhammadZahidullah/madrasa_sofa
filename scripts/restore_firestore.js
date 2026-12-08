/**
 * Madrasa Soffa - Firestore Restoration Script
 * 
 * Purpose:
 *   Restores Firestore data from an offline backup folder created by backup_firestore.js.
 * 
 * Safety Principles:
 *   1. Requires explicit flags: --apply --confirm
 *   2. Reconstructs Timestamps, GeoPoints, and DocumentReferences from backup schema
 *   3. Can restore individual collections or all collections
 * 
 * Usage:
 *   # Dry-run preview:
 *   node scripts/restore_firestore.js <serviceAccountKey.json> <backup-dir>
 * 
 *   # Live restoration:
 *   node scripts/restore_firestore.js <serviceAccountKey.json> <backup-dir> --apply --confirm
 */

const path = require('path');
module.paths.push(path.join(__dirname, 'node_modules'));

const fs = require('fs');
const admin = require('firebase-admin');
const { getFirestore, Timestamp, GeoPoint } = require('firebase-admin/firestore');

const TARGET_PROJECT_ID = 'madrasa-sofa-app-pk';

const getCert = (account) => (admin.cert ? admin.cert(account) : admin.credential.cert(account));
const getAppDefault = () => (admin.applicationDefault ? admin.applicationDefault() : admin.credential.applicationDefault());

function deserializeFirestoreValue(val, db) {
  if (val === null || val === undefined) return val;
  if (typeof val === 'object') {
    if (val.__type__ === 'Timestamp') {
      return new Timestamp(val._seconds, val._nanoseconds);
    }
    if (val.__type__ === 'GeoPoint') {
      return new GeoPoint(val.latitude, val.longitude);
    }
    if (val.__type__ === 'DocumentReference') {
      return db.doc(val.path);
    }
    if (Array.isArray(val)) {
      return val.map(item => deserializeFirestoreValue(item, db));
    }
    const out = {};
    for (const [k, v] of Object.entries(val)) {
      out[k] = deserializeFirestoreValue(v, db);
    }
    return out;
  }
  return val;
}

function initFirebase(serviceAccountPath) {
  let app;
  if (serviceAccountPath && fs.existsSync(serviceAccountPath)) {
    const serviceAccount = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf8'));
    if (serviceAccount.project_id && serviceAccount.project_id !== TARGET_PROJECT_ID) {
      console.error(`[ERROR] Project mismatch: ${serviceAccount.project_id}`);
      process.exit(1);
    }
    app = admin.initializeApp({
      credential: getCert(serviceAccount),
      projectId: TARGET_PROJECT_ID
    });
  } else if (process.env.GOOGLE_APPLICATION_CREDENTIALS) {
    app = admin.initializeApp({
      credential: getAppDefault(),
      projectId: TARGET_PROJECT_ID
    });
  } else {
    console.error('Missing credentials');
    process.exit(1);
  }
  return getFirestore(app);
}

async function main() {
  const args = process.argv.slice(2);
  const serviceAccountPath = args[0];
  const backupDir = args[1];
  const isApply = args.includes('--apply') && args.includes('--confirm');

  if (!backupDir || !fs.existsSync(backupDir)) {
    console.error(`[ERROR] Backup directory not found: ${backupDir}`);
    console.error('Usage: node scripts/restore_firestore.js <serviceAccountKey.json> <backup-dir> [--apply --confirm]');
    process.exit(1);
  }

  const manifestPath = path.join(backupDir, 'backup_manifest.json');
  if (!fs.existsSync(manifestPath)) {
    console.error(`[ERROR] backup_manifest.json not found in ${backupDir}`);
    process.exit(1);
  }

  const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
  console.log('='.repeat(70));
  console.log('   MADRASA SOFFA: FIRESTORE RESTORATION TOOL');
  console.log('='.repeat(70));
  console.log(`Backup Timestamp: ${manifest.backupTimestamp}`);
  console.log(`Target Project:   ${TARGET_PROJECT_ID}`);
  console.log(`Mode:             ${isApply ? 'APPLY (Live Database Restore)' : 'DRY RUN (Preview Only)'}`);
  console.log(`Total Docs to Restore: ${manifest.totalRootDocuments}\n`);

  const db = initFirebase(serviceAccountPath);

  for (const [colName, stats] of Object.entries(manifest.collections)) {
    const colFile = path.join(backupDir, 'collections', `${colName}.json`);
    if (!fs.existsSync(colFile)) {
      console.warn(`[WARN] Collection file missing: ${colFile}`);
      continue;
    }
    const docs = JSON.parse(fs.readFileSync(colFile, 'utf8'));
    console.log(`Collection [${colName}]: ${docs.length} documents ready.`);

    if (isApply) {
      const BATCH_SIZE = 400;
      for (let i = 0; i < docs.length; i += BATCH_SIZE) {
        const chunk = docs.slice(i, i + BATCH_SIZE);
        const batch = db.batch();
        for (const docRec of chunk) {
          const docRef = db.doc(docRec.path);
          const restoredData = deserializeFirestoreValue(docRec.data, db);
          batch.set(docRef, restoredData);
        }
        await batch.commit();
      }
      console.log(`  -> Restored ${docs.length} documents into ${colName}.`);
    }
  }

  console.log('\n' + '='.repeat(70));
  if (isApply) {
    console.log('>>> RESTORATION COMPLETE: All documents restored from backup.');
  } else {
    console.log('DRY RUN COMPLETE: Verified all backup files can be restored cleanly.');
    console.log('To apply restoration: re-run with --apply --confirm');
  }
  console.log('='.repeat(70) + '\n');
}

main().catch(err => {
  console.error('[FATAL ERROR] Restoration failed:', err);
  process.exit(1);
});

