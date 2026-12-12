/**
 * READ-ONLY production audit: teacher/student accounts affected by the old
 * deletion and status flows (before task E1).
 *
 * Before E1, "Delete" removed only the teachers/{id} or students/{id} profile,
 * and the status switch changed only the profile's isActive. Neither touched
 * users/{uid}, Firebase Auth or (for status changes) teacherClassAccess. This
 * audit finds the accounts left behind in an unsafe or inconsistent state.
 *
 * THIS SCRIPT NEVER WRITES. It only reads Firestore and lists Auth users.
 * As a second safeguard, every Firestore and Auth write method is replaced
 * with one that throws before any query runs (see enableReadOnlyGuard).
 * Recommended third safeguard: run it with an identity that has read-only
 * IAM roles (Cloud Datastore Viewer + Firebase Authentication Viewer).
 *
 * Usage (from the scripts/ folder, after `npm install`):
 *
 *   # Option A (recommended): Application Default Credentials of a
 *   # read-only account, e.g. `gcloud auth application-default login`
 *   node audit_account_lifecycle.js --project <firebase-project-id>
 *
 *   # Option B: a service account key file kept OUTSIDE the repository
 *   node audit_account_lifecycle.js --project <id> --credentials <path-to-key.json>
 *
 * Options:
 *   --project <id>        Required. Must match the credentials' project.
 *   --credentials <path>  Service account key file (optional, see above).
 *   --institution <id>    Only audit one institution.
 *   --out <dir>           Report folder (default: ./audit-reports).
 *   --show-emails         Include full email addresses (masked by default).
 *
 * Output: a summary on screen and a JSON report file. The report contains
 * account identifiers; keep it private and do not commit it.
 */

const fs = require("fs");
const path = require("path");

const SEVERITY_ORDER = { HIGH: 0, MEDIUM: 1, LOW: 2, INFO: 3 };

const FINDINGS = {
  ORPHAN_USER_ACTIVE: {
    severity: "HIGH",
    title: "Login still active for a deleted teacher/student",
    explanation:
      "The users/{uid} record is active but its teacher/student profile was deleted. " +
      "Security rules treat this account as an active teacher/student of the institution.",
    fix:
      "Disable the Auth account, set users/{uid}.isActive=false and revoke refresh tokens. " +
      "Keep the users record (do not delete) until history is reviewed.",
  },
  ORPHAN_CLASS_ACCESS_ACTIVE: {
    severity: "HIGH",
    title: "Active class access for a deleted or inactive teacher",
    explanation:
      "teacherClassAccess grants class-level access in security rules, but the teacher " +
      "profile is missing or deactivated.",
    fix:
      "Set teacherClassAccess.isActive=false (or run setAccountStatus with isActive=false " +
      "for teachers whose profile still exists).",
  },
  STATUS_MISMATCH_LOGIN_ACTIVE: {
    severity: "HIGH",
    title: "Profile shows inactive but the login is still active",
    explanation:
      "The profile was switched to inactive with the old flow; users/{uid}.isActive is " +
      "still true, so the person can still sign in and read data.",
    fix: "Run setAccountStatus with isActive=false for this teacher/student (after deployment).",
  },
  AUTH_ENABLED_FOR_INACTIVE_USER: {
    severity: "MEDIUM",
    title: "Auth login enabled for an inactive account",
    explanation:
      "users/{uid}.isActive is false, so rules already deny data access, but the person can " +
      "still sign in and existing sessions are not revoked.",
    fix: "Disable the Auth account and revoke refresh tokens (setAccountStatus does both).",
  },
  AUTH_WITHOUT_USER_DOC: {
    severity: "MEDIUM",
    title: "Auth account without a users record",
    explanation:
      "A login exists with no users/{uid} document. Rules deny it data access, but it may be " +
      "left over from a deleted account or a failed account creation.",
    fix:
      "Review each one. Disable it if it is not a known account; delete only after review.",
  },
  TENANT_MISMATCH: {
    severity: "MEDIUM",
    title: "users record and profile belong to different institutions",
    explanation:
      "users/{uid}.institutionId differs from the linked profile's institutionId.",
    fix: "Investigate manually before changing anything; do not auto-fix.",
  },
  ORPHAN_ASSIGNMENT: {
    severity: "MEDIUM",
    title: "Teaching assignment for a deleted teacher",
    explanation:
      "teachingAssignments references a teacher profile that no longer exists. Saving " +
      "assignments recreates class access from these records.",
    fix: "Delete or deactivate the assignment after review.",
  },
  PROFILE_ACTIVE_LOGIN_INACTIVE: {
    severity: "LOW",
    title: "Profile shows active but the login is inactive",
    explanation:
      "The app lists this teacher/student as active, but the person cannot access data.",
    fix: "Decide the intended status, then run setAccountStatus with that value.",
  },
  PROFILE_LOGIN_LINK_BROKEN: {
    severity: "LOW",
    title: "Profile points to a missing users record or Auth account",
    explanation: "The profile's authUid has no users/{uid} record or no Auth account.",
    fix: "Review; clear or relink authUid after confirming which login belongs to the person.",
  },
  ORPHAN_USER_INACTIVE: {
    severity: "LOW",
    title: "Leftover inactive users record for a deleted profile",
    explanation:
      "The profile was deleted; the users record is already inactive and the login disabled.",
    fix: "No security action needed. Optionally delete after confirming no history is needed.",
  },
  HISTORY_WITHOUT_PROFILE: {
    severity: "INFO",
    title: "History records reference a deleted teacher/student",
    explanation:
      "Attendance, marks, fee or progress records still reference a profile that was " +
      "hard-deleted. Reports for this person cannot show a name or class.",
    fix:
      "Keep the history. If needed, restore a minimal inactive profile so reports and " +
      "permanent-deletion checks work. Do not delete the history.",
  },
  MISSING_INSTITUTION_ID: {
    severity: "INFO",
    title: "Record without institutionId",
    explanation:
      "Older records without institutionId are invisible to the multi-institution rules and " +
      "were skipped by the old delete flow.",
    fix: "Review and backfill institutionId after approval.",
  },
};

const HISTORY = {
  student: [
    ["attendance", "studentId"],
    ["marks", "studentId"],
    ["feePayments", "studentId"],
    ["studentFeeOverrides", "studentId"],
    ["lessonProgress", "studentId"],
  ],
  teacher: [
    ["attendance", "teacherId"],
    ["marks", "teacherId"],
    ["lessonProgress", "updatedBy"],
  ],
};

/**
 * Replaces every Firestore and Auth write method with one that throws, so a
 * programming mistake cannot change data. Must be called before auditing.
 * The classes are taken from the live instances, so this works with any
 * firebase-admin version.
 */
function enableReadOnlyGuard(db, auth) {
  const fail = (name) =>
    function readOnlyGuard() {
      throw new Error(`Read-only audit: ${name} is disabled.`);
    };
  const patch = (proto, names, label) => {
    for (const name of names) {
      if (proto && typeof proto[name] === "function") {
        proto[name] = fail(`${label}.${name}`);
      }
    }
  };
  // Creating these objects does not write anything.
  const collection = db.collection("__read_only_guard__");
  const docRef = collection.doc("__read_only_guard__");
  const batch = db.batch();

  patch(Object.getPrototypeOf(docRef), ["set", "update", "delete", "create"], "DocumentReference");
  patch(Object.getPrototypeOf(collection), ["add"], "CollectionReference");
  patch(Object.getPrototypeOf(batch), ["set", "update", "delete", "create", "commit"], "WriteBatch");
  patch(Object.getPrototypeOf(db), ["runTransaction", "batch", "bulkWriter", "recursiveDelete"], "Firestore");
  for (const name of [
    "createUser", "updateUser", "deleteUser", "deleteUsers", "importUsers",
    "revokeRefreshTokens", "setCustomUserClaims", "createCustomToken",
  ]) {
    if (typeof auth[name] === "function") {
      auth[name] = fail(`Auth.${name}`);
    }
  }
}

function maskEmail(email) {
  if (typeof email !== "string" || !email.includes("@")) return email || null;
  const [local, domain] = email.split("@");
  return `${local.slice(0, 1)}***@${domain}`;
}

async function readCollection(db, name, institutionId) {
  let query = db.collection(name);
  if (institutionId) query = query.where("institutionId", "==", institutionId);
  const snap = await query.get();
  return new Map(snap.docs.map((d) => [d.id, d.data() || {}]));
}

async function listAllAuthUsers(auth) {
  const users = new Map();
  let pageToken;
  do {
    const page = await auth.listUsers(1000, pageToken);
    page.users.forEach((u) => users.set(u.uid, u));
    pageToken = page.pageToken;
  } while (pageToken);
  return users;
}

async function countHistory(db, type, id, institutionId) {
  const counts = {};
  for (const [collection, field] of HISTORY[type]) {
    let query = db.collection(collection).where(field, "==", id);
    if (institutionId) query = query.where("institutionId", "==", institutionId);
    const snap = await query.count().get();
    const n = snap.data().count;
    if (n > 0) counts[collection] = n;
  }
  return counts;
}

/**
 * Runs the audit. Only reads. Returns { summary, findings }.
 */
async function runAudit({ db, auth, institutionId = null, showEmails = false }) {
  const findings = [];
  const add = (code, details) => findings.push({ code, ...FINDINGS[code], ...details });
  const email = (value) => (showEmails ? value || null : maskEmail(value));

  // Users are read globally so cross-institution mismatches are visible,
  // then filtered to the requested institution.
  const [allUsers, teachers, students, access, assignments, authUsers] = await Promise.all([
    readCollection(db, "users", null),
    readCollection(db, "teachers", null),
    readCollection(db, "students", null),
    readCollection(db, "teacherClassAccess", null),
    readCollection(db, "teachingAssignments", null),
    listAllAuthUsers(auth),
  ]);

  const inScope = (data) => !institutionId || data.institutionId === institutionId;
  const roleConfig = {
    teacher: { profiles: teachers, link: "teacherId", label: "teacher" },
    student: { profiles: students, link: "studentId", label: "student" },
  };

  const usersByProfile = { teacher: new Map(), student: new Map() };
  const historyChecked = { teacher: new Set(), student: new Set() };

  // 1. users records of teachers/students
  for (const [uid, user] of allUsers) {
    const cfg = roleConfig[user.role];
    if (!cfg) continue; // admins and super admins are out of scope
    const profileId = typeof user[cfg.link] === "string" ? user[cfg.link] : "";
    const profile = profileId ? cfg.profiles.get(profileId) : undefined;
    if (!inScope(user) && !(profile && inScope(profile))) continue;

    const authUser = authUsers.get(uid);
    const authState = authUser ? (authUser.disabled ? "disabled" : "enabled") : "missing";
    const base = {
      accountType: user.role,
      uid,
      profileId: profileId || null,
      institutionId: user.institutionId || null,
      email: email(user.email || (authUser && authUser.email)),
      usersIsActive: user.isActive === true,
      authState,
      lastSignIn: authUser ? authUser.metadata.lastSignInTime || null : null,
    };

    if (!user.institutionId) {
      add("MISSING_INSTITUTION_ID", { collection: "users", ...base });
    }

    if (profileId) usersByProfile[user.role].set(profileId, uid);

    if (!profile) {
      const history = profileId
        ? await countHistory(db, user.role, profileId, user.institutionId || null)
        : {};
      historyChecked[user.role].add(profileId);
      if (user.isActive === true) {
        add("ORPHAN_USER_ACTIVE", { ...base, history });
      } else if (authState === "enabled") {
        add("AUTH_ENABLED_FOR_INACTIVE_USER", { ...base, profileMissing: true, history });
      } else {
        add("ORPHAN_USER_INACTIVE", { ...base, history });
      }
      if (Object.keys(history).length > 0) {
        add("HISTORY_WITHOUT_PROFILE", { accountType: user.role, profileId, uid, institutionId: base.institutionId, history });
      }
      continue;
    }

    if (profile.institutionId !== user.institutionId) {
      add("TENANT_MISMATCH", { ...base, profileInstitutionId: profile.institutionId || null });
    }

    const profileActive = profile.isActive !== false;
    if (!profileActive && user.isActive === true) {
      add("STATUS_MISMATCH_LOGIN_ACTIVE", { ...base, profileIsActive: false });
    } else if (profileActive && user.isActive !== true) {
      add("PROFILE_ACTIVE_LOGIN_INACTIVE", { ...base, profileIsActive: true });
    }
    if (user.isActive !== true && authState === "enabled") {
      add("AUTH_ENABLED_FOR_INACTIVE_USER", { ...base, profileMissing: false });
    }
  }

  // 2. Profiles whose authUid points nowhere, and profiles without institutionId
  for (const type of ["teacher", "student"]) {
    for (const [id, profile] of roleConfig[type].profiles) {
      if (!inScope(profile)) continue;
      if (!profile.institutionId) {
        add("MISSING_INSTITUTION_ID", { collection: `${type}s`, accountType: type, profileId: id });
      }
      const authUid = typeof profile.authUid === "string" ? profile.authUid.trim() : "";
      if (!authUid) continue;
      const missingUser = !allUsers.has(authUid);
      const missingAuth = !authUsers.has(authUid);
      if (missingUser || missingAuth) {
        add("PROFILE_LOGIN_LINK_BROKEN", {
          accountType: type,
          profileId: id,
          uid: authUid,
          institutionId: profile.institutionId || null,
          usersRecordMissing: missingUser,
          authAccountMissing: missingAuth,
        });
      }
    }
  }

  // 3. Class access and assignments of missing or inactive teachers
  for (const [accessId, a] of access) {
    if (!inScope(a)) continue;
    if (!a.institutionId) add("MISSING_INSTITUTION_ID", { collection: "teacherClassAccess", accessId });
    const teacher = teachers.get(a.teacherId);
    if (a.isActive === true && (!teacher || teacher.isActive === false)) {
      add("ORPHAN_CLASS_ACCESS_ACTIVE", {
        accessId,
        teacherId: a.teacherId || null,
        classId: a.classId || null,
        institutionId: a.institutionId || null,
        teacherProfile: teacher ? "inactive" : "missing",
      });
    }
  }
  for (const [assignmentId, a] of assignments) {
    if (!inScope(a)) continue;
    if (!teachers.has(a.teacherId)) {
      add("ORPHAN_ASSIGNMENT", {
        assignmentId,
        teacherId: a.teacherId || null,
        classId: a.classId || null,
        institutionId: a.institutionId || null,
      });
    }
  }

  // 4. Auth logins with no users record
  for (const [uid, authUser] of authUsers) {
    if (allUsers.has(uid) || institutionId) continue; // cannot attribute to an institution
    add("AUTH_WITHOUT_USER_DOC", {
      uid,
      email: email(authUser.email),
      authState: authUser.disabled ? "disabled" : "enabled",
      created: authUser.metadata.creationTime || null,
      lastSignIn: authUser.metadata.lastSignInTime || null,
    });
  }

  findings.sort(
    (a, b) => SEVERITY_ORDER[a.severity] - SEVERITY_ORDER[b.severity] || a.code.localeCompare(b.code)
  );

  const byCode = {};
  const bySeverity = { HIGH: 0, MEDIUM: 0, LOW: 0, INFO: 0 };
  for (const f of findings) {
    byCode[f.code] = (byCode[f.code] || 0) + 1;
    bySeverity[f.severity] += 1;
  }

  return {
    summary: {
      scope: institutionId || "all institutions",
      scanned: {
        users: allUsers.size,
        teachers: teachers.size,
        students: students.size,
        teacherClassAccess: access.size,
        teachingAssignments: assignments.size,
        authAccounts: authUsers.size,
      },
      bySeverity,
      byCode,
    },
    findings,
  };
}

function parseArgs(argv) {
  const args = { showEmails: false, out: "audit-reports" };
  for (let i = 0; i < argv.length; i += 1) {
    const key = argv[i];
    const next = () => {
      const value = argv[i + 1];
      if (!value || value.startsWith("--")) throw new Error(`${key} needs a value`);
      i += 1;
      return value;
    };
    if (key === "--project") args.project = next();
    else if (key === "--credentials") args.credentials = next();
    else if (key === "--institution") args.institution = next();
    else if (key === "--out") args.out = next();
    else if (key === "--show-emails") args.showEmails = true;
    else throw new Error(`Unknown option ${key}`);
  }
  if (!args.project) throw new Error("--project <firebase-project-id> is required");
  return args;
}

function printSummary(report) {
  const { summary, findings } = report;
  console.log("\nREAD-ONLY ACCOUNT AUDIT");
  console.log(`Scope: ${summary.scope}`);
  console.log("Scanned:", JSON.stringify(summary.scanned));
  console.log("Findings by severity:", JSON.stringify(summary.bySeverity));
  for (const [code, count] of Object.entries(summary.byCode)) {
    const f = FINDINGS[code];
    console.log(`  [${f.severity}] ${code} x${count}: ${f.title}`);
  }
  const high = findings.filter((f) => f.severity === "HIGH");
  if (high.length) {
    console.log("\nHIGH severity items:");
    for (const f of high) {
      const id = f.uid || f.accessId || f.profileId;
      console.log(`  - ${f.code} ${f.accountType || ""} ${id} (institution ${f.institutionId || "?"})`);
    }
  }
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  const { initializeApp, cert, deleteApp } = require("firebase-admin/app");
  const { getFirestore } = require("firebase-admin/firestore");
  const { getAuth } = require("firebase-admin/auth");

  const options = { projectId: args.project };
  if (args.credentials) {
    const key = JSON.parse(fs.readFileSync(args.credentials, "utf8"));
    if (key.project_id && key.project_id !== args.project) {
      throw new Error(`Credentials are for project ${key.project_id}, not ${args.project}`);
    }
    options.credential = cert(key);
  }
  const app = initializeApp(options);
  const db = getFirestore(app);
  const auth = getAuth(app);
  enableReadOnlyGuard(db, auth);

  const report = await runAudit({
    db,
    auth,
    institutionId: args.institution || null,
    showEmails: args.showEmails,
  });
  report.summary.project = args.project;
  report.summary.generatedAt = new Date().toISOString();

  printSummary(report);
  fs.mkdirSync(args.out, { recursive: true });
  const file = path.join(
    args.out,
    `account-audit-${args.project}-${report.summary.generatedAt.replace(/[:.]/g, "-")}.json`
  );
  fs.writeFileSync(file, JSON.stringify(report, null, 2));
  console.log(`\nFull report written to ${file} (contains account identifiers; keep it private).`);
  await deleteApp(app);
}

if (require.main === module) {
  main().catch((err) => {
    console.error("Audit failed:", err.message || err);
    process.exit(1);
  });
}

module.exports = { runAudit, enableReadOnlyGuard, FINDINGS, maskEmail };
