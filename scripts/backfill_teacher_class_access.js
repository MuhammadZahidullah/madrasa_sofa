const admin = require('firebase-admin');
const fs = require('fs');

/**
 * Madrasa Sofa - Safe, Idempotent Teacher Class Access Backfill
 * 
 * USAGE:
 *   node backfill_teacher_class_access.js <path-to-serviceAccountKey.json> [options]
 * 
 * OPTIONS:
 *   --dry-run             Preview changes without writing to Firestore.
 *   --teacher=<teacherId> Backfill only for a specific teacher document ID.
 * 
 * PRINCIPLES:
 *   1. Reads teachingAssignments as sole academic truth (only where isActive == true).
 *   2. NEVER modifies or deletes teachingAssignments.
 *   3. Updates only teacherClassAccess authorization index documents.
 *   4. Preserves existing class attendance access (isActive: true).
 *   5. Idempotent: Skips documents whose subjectIds already match active assignments.
 */

async function main() {
  const args = process.argv.slice(2);
  if (args.length < 1 || args[0].startsWith('--')) {
    console.log("Usage: node backfill_teacher_class_access.js <path-to-serviceAccountKey.json> [--dry-run] [--teacher=<teacherId>]");
    process.exit(1);
  }

  const serviceAccountPath = args[0];
  const isDryRun = args.includes('--dry-run');
  const teacherArg = args.find(a => a.startsWith('--teacher='));
  const specificTeacherId = teacherArg ? teacherArg.split('=')[1] : null;

  if (!fs.existsSync(serviceAccountPath)) {
    console.error(`Error: Service account file not found at: ${serviceAccountPath}`);
    process.exit(1);
  }

  const serviceAccount = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf8'));

  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount)
  });

  const db = admin.firestore();

  console.log("================================================================");
  console.log("   MADRASA SOFA: TEACHER CLASS ACCESS AUTHORIZATION BACKFILL   ");
  console.log("================================================================");
  console.log(`Mode:            ${isDryRun ? "DRY RUN (Read-Only Preview)" : "LIVE UPDATE"}`);
  console.log(`Specific Teacher: ${specificTeacherId || "ALL active teachers"}\n`);

  // 1. Fetch teaching assignments
  let assignmentsQuery = db.collection('teachingAssignments');
  if (specificTeacherId) {
    assignmentsQuery = assignmentsQuery.where('teacherId', '==', specificTeacherId);
  }

  const assignmentsSnap = await assignmentsQuery.get();
  console.log(`Found ${assignmentsSnap.docs.length} total teaching assignment records.`);

  // Group active assignments by teacherId -> classId -> Set<subjectId>
  const teacherClassSubjects = new Map();

  for (const doc of assignmentsSnap.docs) {
    const data = doc.data();
    if (data.isActive !== true) continue;

    const teacherId = data.teacherId;
    const classId = data.classId;
    const subjectId = data.subjectId;

    if (!teacherId || !classId || !subjectId) continue;

    if (!teacherClassSubjects.has(teacherId)) {
      teacherClassSubjects.set(teacherId, new Map());
    }
    const classMap = teacherClassSubjects.get(teacherId);
    if (!classMap.has(classId)) {
      classMap.set(classId, new Set());
    }
    classMap.get(classId).add(subjectId);
  }

  const accessCollection = db.collection('teacherClassAccess');

  let inspectedCount = 0;
  let alreadyUpToDateCount = 0;
  let updatedCount = 0;
  const updatedDocIds = [];

  for (const [teacherId, classMap] of teacherClassSubjects.entries()) {
    for (const [classId, subjectSet] of classMap.entries()) {
      inspectedCount++;
      const accessId = `${teacherId}_${classId}`;
      const expectedSubjectIds = Array.from(subjectSet).sort();

      const docRef = accessCollection.doc(accessId);
      const docSnap = await docRef.get();

      let needsUpdate = true;

      if (docSnap.exists) {
        const existingData = docSnap.data() || {};
        const existingSubjectIds = Array.isArray(existingData.subjectIds)
          ? existingData.subjectIds.slice().sort()
          : [];

        const matches = existingSubjectIds.length === expectedSubjectIds.length &&
          existingSubjectIds.every((id, idx) => id === expectedSubjectIds[idx]);

        if (matches && existingData.isActive === true) {
          needsUpdate = false;
          alreadyUpToDateCount++;
          console.log(`[UP-TO-DATE] ${accessId} already has subjectIds: [${expectedSubjectIds.join(', ')}]`);
        }
      }

      if (needsUpdate) {
        console.log(`[ACTION NEEDED] ${accessId} -> setting subjectIds: [${expectedSubjectIds.join(', ')}]`);
        if (!isDryRun) {
          await docRef.set({
            teacherId: teacherId,
            classId: classId,
            subjectIds: expectedSubjectIds,
            isActive: true,
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          }, { merge: true });
        }
        updatedCount++;
        updatedDocIds.push(accessId);
      }
    }
  }

  console.log("\n================================================================");
  console.log("   BACKFILL SUMMARY                                             ");
  console.log("================================================================");
  console.log(`Total Access Documents Inspected: ${inspectedCount}`);
  console.log(`Already Up-To-Date:               ${alreadyUpToDateCount}`);
  console.log(`Updated Documents:                ${updatedCount} ${isDryRun ? "(simulated)" : ""}`);
  if (updatedDocIds.length > 0) {
    console.log(`Affected Document IDs:            ${updatedDocIds.join(', ')}`);
  }
  console.log("================================================================\n");

  process.exit(0);
}

main().catch(err => {
  console.error("Fatal backfill error:", err);
  process.exit(1);
});
