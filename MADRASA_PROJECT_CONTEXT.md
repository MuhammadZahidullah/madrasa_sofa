# MADRASA MANAGEMENT SYSTEM (MADRASA SOFFA)
## Comprehensive Technical Project Context & Architecture Reference

> **Document Purpose**: This document serves as the single source of truth for the Madrasa Management System (`madrasa_soffa`) project. It is authored for collaboration between the lead developer, **ChatGPT** (as architectural reviewer, task planner, and code reviewer), and **Antigravity** (as local coding and execution agent). It provides an exhaustive, verified analysis of the application's domain, codebase, architecture, state management, security rules, current completion state, technical debt, and forward roadmap.

---

## 1. Project Overview

### 1.1 Mission & Purpose
The **Madrasa Management System (Madrasa Sofa / مدرسہ صفہ)** is a cross-platform Flutter application tailored specifically to the operational, administrative, and academic needs of Islamic educational institutions (Madaris / مدارس). 

Traditional school management systems fail to address unique madrasa realities, such as:
- Class progression by Islamic syllabus (e.g., Dars-e-Nizami, Hifz, Nazra, Tajweed, Arabic Grammar, Fiqh, Hadith).
- Non-standard enrollment tracking (father name as primary identity, roll numbers per section, pending approval workflows for admissions).
- Trilingual requirement: Urdu (traditional medium of instruction in South Asia), Arabic (primary scriptural language), and English (administrative and international standard).
- Multi-tier role permissions where teachers manage classroom attendance, student admissions, and marks for their authorized subjects, while administrators oversee accounts, finances, and institutions.

### 1.2 Intended User Personas
1. **Administrator (مہتمم / ناظم / Admin)**:
   - Full institutional control over the academic hierarchy: classes, subjects, teachers, and student rosters.
   - Manages teaching assignments linking specific teachers to classes and subjects.
   - Approves student admissions submitted by teachers and provisions user accounts.
   - Oversees daily attendance across all classes and reviews madrasa-wide analytics.
   - Manages exam cycles, result announcements, fee collection, and book/syllabus progress.
2. **Teacher (استاذ / معلّم / Teacher)**:
   - Accesses only classes and subjects assigned by the administrator.
   - Takes daily attendance (present, absent, leave).
   - Enters marks for authorized exams and subjects with automatic grading and validation.
   - Registers new prospective students for admission (subject to administrative approval).
   - Tracks syllabus and lesson completion for their assigned subjects.
3. **Student / Parent (طالب علم / سرپرست / Student)**:
   - Authenticated access using student credentials.
   - Views academic report cards with total marks, percentage, grades (A+, A, B, etc.), status, and teacher remarks.
   - Tracks personal attendance records, monthly progress, and fee dues.

---

## 2. Technology Stack

### 2.1 Core Platform & Framework
- **Framework**: Flutter SDK (Dart SDK `^3.8.1`, targeting Flutter 3.29+)
- **Design System**: Material Design 3 (`uses-material-design: true`), with custom brand palette (`AppTheme.lightTheme` & `AppTheme.darkTheme`)
- **Primary Package Name**: `madrasa_soffa`
- **Application ID / Namespace**: `com.example.madrasa_soffa` (default placeholder, pending production update)

### 2.2 Backend & Cloud Infrastructure
- **Firebase Core (`^4.14.0`)**: Central platform initialization (`Firebase.initializeApp`)
- **Firebase Authentication (`^6.6.1`)**: Email/password authentication, multi-app secondary initialization pattern for admin account provisioning without disrupting the admin session.
- **Cloud Firestore (`^6.9.0`)**: NoSQL document database storing user profiles, classes, subjects, teachers, teaching assignments, authorization indexes, students, attendance, exams, and marks.
- **Firebase Project ID**: `madrasa-sofa-app-pk`
- **Storage & Hosting**: Configured in `firebase.json` for Firestore and Emulators.

### 2.3 State Management
- **Provider (`^6.0.3`)**: `ChangeNotifier` and `ChangeNotifierProvider` across the entire application.
- Follows the unidirectional data flow pattern (UI -> Provider -> Use Case -> Repository -> Remote Data Source -> Firestore).
- **Strict Architecture Rule**: No Bloc, Riverpod, or GetX allowed per project guidelines.

### 2.4 Localization & Internationalization
- **Packages**: `flutter_localizations` (Flutter SDK), `intl` (`^0.20.3`)
- **Configuration**: Defined in `l10n.yaml` with code generation (`generate: true`).
- **Template ARB**: `lib/l10n/app_en.arb`
- **Supported Locales**:
  - `en` (English)
  - `ur` (Urdu - اردو) with RTL text direction
  - `ar` (Arabic - العربية) with RTL text direction
- **Parity Status**: 330 translation keys across all three languages with 100% key parity.

### 2.5 Local Database & Legacy Stack (Co-existing)
- **sqflite (`^2.0.3`)** & **path_provider (`^2.0.11`)**: Used in an earlier local-only version (`madrasa.db`).
- **Legacy Files**: Still present in `lib/models/`, `lib/providers/`, `lib/repositories/`, and `lib/screens/`. The Clean Architecture Firestore implementation has superseded almost all modules except for in-memory fee and lesson bridging.

### 2.6 Dependencies Reference (`pubspec.yaml`)
```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.0.3
  sqflite: ^2.0.3
  path_provider: ^2.0.11
  cupertino_icons: ^1.0.8
  intl: ^0.20.3
  flutter_localizations:
    sdk: flutter
  path: ^1.9.1
  firebase_core: ^4.14.0
  firebase_auth: ^6.6.1
  cloud_firestore: ^6.9.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
```

---

## 3. Complete Folder Structure

```
madrasa_soffa/
├── .github/                       # Workflows and CI configuration
├── android/                       # Android native project (Kotlin Gradle .kts)
│   ├── app/
│   │   ├── src/main/AndroidManifest.xml
│   │   ├── build.gradle.kts       # App-level build config (namespace, SDKs, release signing)
│   │   └── google-services.json   # Android Firebase credentials
│   ├── build.gradle.kts           # Project-level Gradle config
│   ├── gradle.properties          # JVM and AndroidX settings
│   └── settings.gradle.kts        # Plugin management & dependencies
├── firestore.rules                # Production Firestore Security Rules (503 lines)
├── firebase.json                  # Firebase configuration & emulator ports
├── l10n.yaml                      # Flutter Localization configuration
├── pubspec.yaml                   # Project dependencies and asset definitions
├── AGENTS.md                      # Permanent development rules for Antigravity & AI agents
├── MADRASA_PROJECT_CONTEXT.md     # This comprehensive technical reference
│
├── test/                          # Unit and widget test suites (18 test files)
│   ├── features/
│   │   ├── attendance/            # Admin attendance screen & provider tests
│   │   ├── auth/                  # AuthProvider tests
│   │   ├── books/                 # Book progress calculator, provider & screen tests
│   │   ├── fees/                  # Fee calculator, admin fee provider & screen tests
│   │   ├── results/               # Marks calculator, entities, providers & screens tests
│   │   ├── students/              # StudentProvider tests
│   │   └── teachers/              # TeacherProvider tests
│   └── widget_test.dart           # Legacy default counter smoke test (needs update)
│
├── test_rules/                    # Emulator-based Firestore Security Rules tests (Node.js)
│   ├── firestore.rules            # Mirror of firestore.rules for testing
│   ├── firestore_rules_test.js    # Security rules unit tests
│   ├── marks_authorization_test.js
│   ├── marks_security_e2e_test.js
│   └── student_security_test.js
│
├── lib/
│   ├── main.dart                  # Application entry point, multi-provider wiring, theme setup
│   ├── firebase_options.dart      # FlutterFire generated platform configurations
│   │
│   ├── core/                      # Cross-cutting foundational modules
│   │   ├── localization/
│   │   │   └── locale_provider.dart  # Manages active Locale ('en', 'ur', 'ar')
│   │   └── theme/
│   │       └── app_theme.dart     # Material 3 light/dark palettes, typography, card shapes
│   │
│   ├── l10n/                      # Localization translation resources
│   │   ├── app_en.arb             # English template ARB (330 keys)
│   │   ├── app_ur.arb             # Urdu translation ARB (330 keys)
│   │   ├── app_ar.arb             # Arabic translation ARB (330 keys)
│   │   ├── app_localizations.dart # Generated localization delegates
│   │   ├── app_localizations_en.dart
│   │   ├── app_localizations_ur.dart
│   │   └── app_localizations_ar.dart
│   │
│   ├── features/                  # Clean Architecture Modular Features
│   │   │
│   │   ├── auth/                  # Authentication & Profile Management
│   │   │   ├── data/
│   │   │   │   ├── datasources/auth_remote_data_source.dart
│   │   │   │   ├── models/app_user_model.dart
│   │   │   │   └── repositories/auth_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/app_user.dart
│   │   │   │   ├── repositories/auth_repository.dart
│   │   │   │   └── usecases/{login_user, logout_user, get_current_user}.dart
│   │   │   └── presentation/
│   │   │       ├── providers/auth_provider.dart
│   │   │       └── screens/
│   │   │           ├── auth_wrapper.dart   # Role-based route dispatcher
│   │   │           └── login_screen.dart   # Authentication login UI
│   │   │
│   │   ├── dashboard/             # Role-specific Dashboards & Shared Widgets
│   │   │   └── presentation/
│   │   │       ├── screens/
│   │   │       │   ├── admin_dashboard.dart         # Admin command center
│   │   │       │   ├── teacher_dashboard.dart       # Teacher navigation hub
│   │   │       │   ├── student_dashboard.dart       # Student portal
│   │   │       │   └── teacher_my_classes_screen.dart# Teacher assigned classes list
│   │   │       └── widgets/
│   │   │           ├── admin_stat_card.dart
│   │   │           ├── management_tile.dart
│   │   │           └── quick_action_card.dart
│   │   │
│   │   ├── classes/               # Academic Classes Management
│   │   │   ├── data/
│   │   │   │   ├── datasources/class_remote_data_source.dart
│   │   │   │   ├── models/madrasa_class_model.dart
│   │   │   │   └── repositories/class_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/madrasa_class.dart
│   │   │   │   ├── repositories/class_repository.dart
│   │   │   │   └── usecases/{get_classes, add_class, update_class, delete_class, seed_classes, check_class_has_students}.dart
│   │   │   └── presentation/
│   │   │       ├── providers/madrasa_class_provider.dart
│   │   │       └── screens/classes_screen.dart
│   │   │
│   │   ├── subjects/              # Academic Subjects Management
│   │   │   ├── data/
│   │   │   │   ├── datasources/subject_remote_data_source.dart
│   │   │   │   ├── models/subject_model.dart
│   │   │   │   └── repositories/subject_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/subject.dart
│   │   │   │   ├── repositories/subject_repository.dart
│   │   │   │   └── usecases/{get_subjects, add_subject, update_subject, delete_subject}.dart
│   │   │   └── presentation/
│   │   │       ├── providers/subject_provider.dart
│   │   │       └── screens/
│   │   │           ├── subjects_screen.dart
│   │   │           └── add_edit_subject_screen.dart
│   │   │
│   │   ├── teachers/              # Teacher Profile & Account Management
│   │   │   ├── data/
│   │   │   │   ├── datasources/teacher_remote_data_source.dart
│   │   │   │   ├── models/teacher_model.dart
│   │   │   │   └── repositories/teacher_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/teacher.dart
│   │   │   │   ├── repositories/teacher_repository.dart
│   │   │   │   └── usecases/{get_teachers, get_teacher_by_id, add_teacher, update_teacher, delete_teacher, create_teacher_with_account}.dart
│   │   │   └── presentation/
│   │   │       ├── providers/teacher_provider.dart
│   │   │       └── screens/
│   │   │           ├── teachers_screen.dart
│   │   │           └── add_edit_teacher_screen.dart
│   │   │
│   │   ├── teaching_assignments/  # Teacher-Class-Subject Linking & Access Indexing
│   │   │   ├── data/
│   │   │   │   ├── datasources/teaching_assignment_remote_data_source.dart
│   │   │   │   ├── models/
│   │   │   │   │   ├── teaching_assignment_model.dart
│   │   │   │   │   └── teacher_class_access_model.dart
│   │   │   │   └── repositories/teaching_assignment_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/teaching_assignment.dart
│   │   │   │   ├── repositories/teaching_assignment_repository.dart
│   │   │   │   └── usecases/{get_assignments_by_teacher, save_teacher_assignments, delete_assignments_by_teacher, backfill_teacher_class_access}.dart
│   │   │   └── presentation/
│   │   │       └── providers/teaching_assignment_provider.dart
│   │   │
│   │   ├── students/              # Student Records & Admission Approval
│   │   │   ├── data/
│   │   │   │   ├── datasources/student_remote_data_source.dart
│   │   │   │   ├── models/student_model.dart
│   │   │   │   └── repositories/student_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/student.dart
│   │   │   │   ├── repositories/student_repository.dart
│   │   │   │   └── usecases/{get_students, get_students_by_class_id, get_pending_students, add_student, update_student, delete_student, create_student_with_account, approve_student_account}.dart
│   │   │   └── presentation/
│   │   │       ├── providers/student_provider.dart
│   │   │       └── screens/
│   │   │           ├── students_screen.dart
│   │   │           ├── add_edit_student_screen.dart
│   │   │           └── pending_students_screen.dart
│   │   │
│   │   ├── attendance/            # Daily Attendance Marking & Monitoring
│   │   │   ├── data/
│   │   │   │   ├── datasources/attendance_remote_data_source.dart
│   │   │   │   ├── models/attendance_model.dart
│   │   │   │   └── repositories/attendance_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/attendance.dart
│   │   │   │   ├── repositories/attendance_repository.dart
│   │   │   │   └── usecases/{get_attendance_for_class_and_date, get_attendance_for_student, save_attendance_records}.dart
│   │   │   └── presentation/
│   │   │       ├── providers/attendance_provider.dart
│   │   │       └── screens/
│   │   │           ├── admin_attendance_screen.dart
│   │   │           ├── teacher_attendance_classes_screen.dart
│   │   │           └── mark_attendance_screen.dart
│   │   │
│   │   ├── results/               # Examination Cycles & Marks Management
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   ├── exam_remote_data_source.dart
│   │   │   │   │   └── marks_remote_data_source.dart
│   │   │   │   ├── models/
│   │   │   │   │   ├── exam_model.dart
│   │   │   │   │   └── mark_model.dart
│   │   │   │   └── repositories/
│   │   │   │       ├── exam_repository_impl.dart
│   │   │   │       └── marks_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/{exam, mark}.dart
│   │   │   │   ├── repositories/{exam_repository, marks_repository}.dart
│   │   │   │   ├── services/marks_calculator.dart   # Pure domain calculation engine
│   │   │   │   └── usecases/{get_exams, add_exam, update_exam, delete_exam, get_marks_for_class_subject_exam, get_marks_for_student, get_marks_for_class_and_exam, save_marks}.dart
│   │   │   └── presentation/
│   │   │       ├── providers/{exam_provider, marks_provider}.dart
│   │   │       └── screens/
│   │   │           ├── admin/
│   │   │           │   ├── admin_exams_screen.dart
│   │   │           │   └── add_edit_exam_screen.dart
│   │   │           ├── teacher/
│   │   │           │   ├── teacher_marks_classes_screen.dart
│   │   │           │   └── enter_marks_screen.dart
│   │   │           └── student/
│   │   │               └── student_results_screen.dart
│   │   │
│   │   ├── books/                 # Syllabus & Lesson Progress Tracking
│   │   │   ├── domain/
│   │   │   │   ├── entities/book_progress.dart
│   │   │   │   └── services/book_progress_calculator.dart
│   │   │   └── presentation/
│   │   │       ├── providers/book_progress_provider.dart
│   │   │       └── screens/admin_book_progress_screen.dart
│   │   │
│   │   └── fees/                  # Fee Tracking & Accounting
│   │       ├── domain/
│   │       │   ├── entities/fee_record.dart
│   │       │   └── services/fee_calculator.dart
│   │       └── presentation/
│   │           ├── providers/admin_fee_provider.dart
│   │           └── screens/admin_fees_screen.dart
│   │
│   ├── models/                    # [LEGACY] SQLite Models (attendance, class, fee, lesson, student, teacher)
│   ├── providers/                 # [LEGACY] SQLite Providers (attendance, class, fee, lesson, student, teacher)
│   ├── repositories/              # [LEGACY] SQLite Repositories
│   ├── screens/                   # [LEGACY] SQLite Screens (home_screen, student/, teacher/, class/, fees/, lessons/)
│   └── services/                  # [LEGACY] sqflite database_service.dart
```

---

## 4. Architecture & Data Flow

### 4.1 Layered Clean Architecture Pattern
Every modern feature in `lib/features/` adheres to a strict 3-tier Clean Architecture model:

```
┌────────────────────────────────────────────────────────┐
│                   PRESENTATION LAYER                   │
│   Screens, Dialogs, Consumer Widgets, ChangeNotifiers  │
└───────────────────────────┬────────────────────────────┘
                            │ Calls use cases
                            ▼
┌────────────────────────────────────────────────────────┐
│                      DOMAIN LAYER                      │
│   Entities, Repository Interfaces, Use Cases, Services │
└───────────────────────────▲────────────────────────────┘
                            │ Implemented by
                            │
┌────────────────────────────────────────────────────────┐
│                       DATA LAYER                       │
│   Models (JSON / Firestore), Remote Data Sources,      │
│   Repository Implementations                           │
└───────────────────────────┬────────────────────────────┘
                            │ Reads & writes
                            ▼
┌────────────────────────────────────────────────────────┐
│                   FIREBASE BACKEND                     │
│   Cloud Firestore, Firebase Authentication             │
└────────────────────────────────────────────────────────┘
```

1. **Domain Layer**:
   - Pure Dart containing zero Flutter UI dependencies.
   - **Entities**: Business models (`AppUser`, `MadrasaClass`, `Subject`, `Teacher`, `TeachingAssignment`, `Student`, `Attendance`, `Exam`, `Mark`, `FeeRecord`, `BookProgress`).
   - **Use Cases**: Encapsulate individual business operations (e.g., `AddStudent`, `ApproveStudentAccount`, `SaveAttendanceRecords`, `SaveMarks`).
   - **Domain Services**: Pure business logic calculators (`MarksCalculator`, `BookProgressCalculator`, `FeeCalculator`).
2. **Data Layer**:
   - **Models**: Extend domain entities with `fromJson`, `toJson`, `fromFirestore`, and `toFirestore` serialization methods.
   - **Remote Data Sources**: Direct interaction with `FirebaseFirestore` and `FirebaseAuth`.
   - **Repository Implementations**: Implement domain repository contracts and handle mapping, error handling, and Firestore batch operations.
3. **Presentation Layer**:
   - **Providers**: `ChangeNotifier` classes exposing immutable state, reactive getters, and business action methods.
   - **Screens**: Handle UI rendering, local form controllers, and user interactions. Use `Consumer` and `Provider.of` to access state.

### 4.2 State Management & Initialization Workflow
In `lib/main.dart`:
1. `WidgetsFlutterBinding.ensureInitialized()` is executed.
2. `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` connects the app to Firebase.
3. `MultiProvider` instantiates all providers, injecting required repository and use-case instances.
4. `Consumer<LocaleProvider>` wraps `MaterialApp` to enable real-time dynamic switching between English, Urdu, and Arabic.
5. `home: const AuthWrapper()` serves as the reactive entry point.

### 4.3 Navigation & Routing
- Uses Flutter standard Navigator 1.0 (`MaterialPageRoute`).
- **Entry Dispatcher (`AuthWrapper`)**:
  - Listens to `FirebaseAuth.instance.authStateChanges()`.
  - If unauthenticated -> displays `LoginScreen`.
  - If authenticated -> calls `AuthProvider.fetchProfile(uid)`.
  - Validates `user.isActive == true`.
  - Routes based on `user.role`:
    - `'admin'` -> `AdminDashboard`
    - `'teacher'` -> `TeacherDashboard`
    - `'student'` -> `StudentDashboard`
    - Any invalid role or disabled account -> displays localized error screen with logout button.

---

## 5. User Roles and Permissions Matrix

| Feature / Operation | Admin | Teacher | Student |
|---|:---:|:---:|:---:|
| **Login / Logout** | Full | Full | Full |
| **Manage Classes (Create / Edit / Delete)** | Full | Read Only | Read Only |
| **Manage Subjects (Create / Edit / Delete)** | Full | Read Only | Read Only |
| **Manage Teachers & Teaching Assignments** | Full | View Self Profile | None |
| **Create Teacher Account** | Full (Secondary Auth) | None | None |
| **View Student Directory** | All Students | Assigned Classes Only | Self Profile Only |
| **Register New Student** | Full (Immediate Active) | Pending Approval Only | None |
| **Edit Student Basic Information** | Any Student | Assigned Classes Only | None |
| **Delete Student Record** | Full | Blocked (Admin Only) | None |
| **Approve Pending Students** | Full (Sets Password & Auth) | None | None |
| **Mark Class Attendance** | Full (All Classes) | Assigned Classes Only | None |
| **View Attendance History** | Full Dashboard & Filters | Assigned Classes Only | Planned (`comingSoon`) |
| **Manage Exams (Create / Edit / Delete)** | Full | Read Only | Read Only |
| **Enter / Edit Exam Marks** | Full | Assigned Class & Subject | None |
| **View Student Report Card / Results** | Full | Assigned Class & Subject | Self Only |
| **View Book / Syllabus Progress** | Full (Admin Screen) | Planned (`comingSoon`) | Planned (`comingSoon`) |
| **Manage Fee Records** | Full (Admin Screen) | None | Planned (`comingSoon`) |

---

## 6. Comprehensive Screen Inventory

| Screen Name | File Path | Purpose | State Management / Providers | Backend Integration | Status |
|---|---|---|---|---|---|
| **AuthWrapper** | `lib/features/auth/presentation/screens/auth_wrapper.dart` | Reactive auth state gatekeeper & role dispatcher | `AuthProvider`, `FirebaseAuth` | Firebase Auth & Firestore `/users` | **Completed** |
| **LoginScreen** | `lib/features/auth/presentation/screens/login_screen.dart` | Email/password sign-in with validation | `AuthProvider` | Firebase Auth | **Completed** |
| **AdminDashboard** | `lib/features/dashboard/presentation/screens/admin_dashboard.dart` | Admin command center with stat cards & navigation tiles | `AuthProvider`, `LocaleProvider` | Firestore (indirectly via sub-screens) | **Completed** (Stat cards static) |
| **TeacherDashboard** | `lib/features/dashboard/presentation/screens/teacher_dashboard.dart` | Teacher menu hub for attendance, marks, and classes | `AuthProvider`, `LocaleProvider` | Firestore | **Completed** (2 tiles pending) |
| **StudentDashboard** | `lib/features/dashboard/presentation/screens/student_dashboard.dart` | Student portal for results and attendance | `AuthProvider`, `LocaleProvider` | Firestore | **Completed** (3 tiles pending) |
| **ClassesScreen** | `lib/features/classes/presentation/screens/classes_screen.dart` | Lists classes, displays enrolled student count, add/edit modal, delete safety check | `MadrasaClassProvider`, `StudentProvider` | Firestore `/classes` | **Completed** |
| **SubjectsScreen** | `lib/features/subjects/presentation/screens/subjects_screen.dart` | Searchable list of subjects, add/edit/delete actions | `SubjectProvider` | Firestore `/subjects` | **Completed** |
| **AddEditSubjectScreen** | `lib/features/subjects/presentation/screens/add_edit_subject_screen.dart` | Form to create or update trilingual subject details | `SubjectProvider` | Firestore `/subjects` | **Completed** |
| **TeachersScreen** | `lib/features/teachers/presentation/screens/teachers_screen.dart` | Teacher directory with status toggle, edit, and delete | `TeacherProvider`, `TeachingAssignmentProvider` | Firestore `/teachers`, `/users`, `/teachingAssignments` | **Completed** |
| **AddEditTeacherScreen** | `lib/features/teachers/presentation/screens/add_edit_teacher_screen.dart` | Creates teacher profile, secondary Firebase Auth account, and assigns classes/subjects | `TeacherProvider`, `MadrasaClassProvider`, `SubjectProvider`, `TeachingAssignmentProvider` | Firestore `/teachers`, `/users`, `/teachingAssignments`, `/teacherClassAccess` | **Completed** |
| **StudentsScreen** | `lib/features/students/presentation/screens/students_screen.dart` | Searchable student roster (filtered by class for teachers) | `StudentProvider`, `MadrasaClassProvider`, `AuthProvider` | Firestore `/students` | **Completed** |
| **AddEditStudentScreen** | `lib/features/students/presentation/screens/add_edit_student_screen.dart` | Student registration form (handles admin direct creation vs teacher pending submission) | `StudentProvider`, `MadrasaClassProvider`, `AuthProvider` | Firestore `/students`, `/users` | **Completed** |
| **PendingStudentsScreen** | `lib/features/students/presentation/screens/pending_students_screen.dart` | Admin inbox to approve teacher-submitted admissions and set student credentials | `StudentProvider`, `MadrasaClassProvider` | Firestore `/students`, `/users`, Secondary Auth | **Completed** |
| **TeacherMyClassesScreen** | `lib/features/dashboard/presentation/screens/teacher_my_classes_screen.dart` | Displays classes and subjects assigned to current teacher | `TeachingAssignmentProvider`, `MadrasaClassProvider`, `SubjectProvider`, `AuthProvider` | Firestore `/teachingAssignments` | **Completed** |
| **AdminAttendanceScreen** | `lib/features/attendance/presentation/screens/admin_attendance_screen.dart` | Institution-wide attendance monitoring, date picker, status filter tabs, class metrics | `AttendanceProvider`, `MadrasaClassProvider` | Firestore `/attendance`, `/students` | **Completed** |
| **TeacherAttendanceClassesScreen** | `lib/features/attendance/presentation/screens/teacher_attendance_classes_screen.dart` | Teacher class selection screen for marking attendance | `TeachingAssignmentProvider`, `MadrasaClassProvider`, `AuthProvider` | Firestore `/teachingAssignments` | **Completed** |
| **MarkAttendanceScreen** | `lib/features/attendance/presentation/screens/mark_attendance_screen.dart` | Daily attendance sheet (Present, Absent, Leave) with batch save | `AttendanceProvider`, `AuthProvider` | Firestore `/attendance` | **Completed** |
| **AdminExamsScreen** | `lib/features/results/presentation/screens/admin/admin_exams_screen.dart` | Exam cycle list (term, dates, status) with add/edit/delete | `ExamProvider` | Firestore `/exams` | **Completed** |
| **AddEditExamScreen** | `lib/features/results/presentation/screens/admin/add_edit_exam_screen.dart` | Exam setup form with trilingual titles and date range | `ExamProvider` | Firestore `/exams` | **Completed** |
| **TeacherMarksClassesScreen** | `lib/features/results/presentation/screens/teacher/teacher_marks_classes_screen.dart` | Class & subject picker for teacher marks entry | `TeachingAssignmentProvider`, `MadrasaClassProvider`, `SubjectProvider`, `AuthProvider` | Firestore `/teachingAssignments` | **Completed** |
| **EnterMarksScreen** | `lib/features/results/presentation/screens/teacher/enter_marks_screen.dart` | Spreadsheet-like marks entry sheet with instant calculation, grade tiers, absent flags | `MarksProvider`, `StudentProvider`, `ExamProvider` | Firestore `/marks` | **Completed** |
| **StudentResultsScreen** | `lib/features/results/presentation/screens/student/student_results_screen.dart` | Academic report card for logged-in student with GPA, percentage, status, and remarks | `MarksProvider`, `ExamProvider`, `SubjectProvider`, `AuthProvider` | Firestore `/marks`, `/exams`, `/subjects` | **Completed** |
| **AdminBookProgressScreen** | `lib/features/books/presentation/screens/admin_book_progress_screen.dart` | Class-level syllabus and lesson tracking with student progress percentages and behind alerts | `BookProgressProvider`, `MadrasaClassProvider`, `StudentProvider`, `SubjectProvider`, `LessonProvider` | In-memory computed (Legacy SQLite bridge) | **Partially Completed** |
| **AdminFeesScreen** | `lib/features/fees/presentation/screens/admin_fees_screen.dart` | Class-level fee ledger with status filters (Paid, Partial, Unpaid) and search | `AdminFeeProvider`, `MadrasaClassProvider`, `StudentProvider`, `FeeProvider` | In-memory computed (Legacy SQLite bridge) | **Partially Completed** |
| **Legacy Screens** | `lib/screens/**` (11 screens: `HomeScreen`, `ClassListScreen`, `FeeListScreen`, `StudentListScreen`, etc.) | Early prototype screens using local SQLite database | Legacy Providers | Local SQLite (`madrasa.db`) | **Legacy / Deprecated** |

---

## 7. Completed Features

1. **Authentication & Multi-Role Dispatch**:
   - Secure login via Firebase Auth.
   - User profile hydration from Firestore `/users/{uid}`.
   - Automatic routing based on verified roles (`admin`, `teacher`, `student`).
   - Account active status enforcement (`isActive == true`).
   - Verified in `lib/features/auth/`.
2. **Academic Class Hierarchy**:
   - Create, read, update, and soft-delete classes with trilingual names (`nameEn`, `nameUr`, `nameAr`).
   - Deletion protection ensuring classes with enrolled students cannot be deleted.
   - Default class seeding utility.
   - Verified in `lib/features/classes/`.
3. **Subject Management**:
   - Trilingual subject definitions (`nameEn`, `nameUr`, `nameAr`), subject codes, and active status toggles.
   - Full CRUD operations.
   - Verified in `lib/features/subjects/`.
4. **Teacher Management & Secure Secondary Auth Creation**:
   - Full teacher profile management (name, father name, phone, address, qualification).
   - Duplicate teacher detection based on name and father name.
   - Admin-initiated teacher account provisioning using a secondary Firebase Auth instance (`Firebase.initializeApp(name: 'TeacherAccountCreationApp')`), preventing the admin from being logged out during creation.
   - Automatic rollback and cleanup if Firestore user profile creation fails.
   - Verified in `lib/features/teachers/`.
5. **Teaching Assignments & Authorization Indexing**:
   - Admin assigns specific classes and subjects to teachers.
   - Stored in `/teachingAssignments` collection.
   - Simultaneously updates `/teacherClassAccess/{teacherId_classId}` with authorized `subjectIds` array, serving as a high-performance authorization index for Firestore Security Rules.
   - Includes backfill use case for data consistency.
   - Verified in `lib/features/teaching_assignments/`.
6. **Student Management & Two-Tier Admission Workflow**:
   - Admin direct admission: creates student profile immediately active.
   - Teacher admission request: allows authorized teachers to submit new student applications for their classes with `accountStatus: 'pending'` and `requestedByTeacherId`.
   - Admin approval queue (`PendingStudentsScreen`): admin reviews pending students, sets initial passwords, provisions Firebase Auth accounts, creates `/users/{uid}` student accounts, and transitions student status to `active`.
   - Verified in `lib/features/students/`.
7. **Attendance Module**:
   - Teacher attendance marking for authorized classes on any selected date (`YYYY-MM-DD`).
   - Statuses supported: `present`, `absent`, `leave`.
   - Admin institution-wide attendance monitor (`AdminAttendanceScreen`) with class selector, date step controls, summary cards, and filter tabs.
   - Strict Firestore Security Rules ensuring teachers can only save attendance for their assigned classes and students enrolled in those classes.
   - Verified in `lib/features/attendance/`.
8. **Examination & Results Module**:
   - Exam cycle creation by admin (`AdminExamsScreen`, `AddEditExamScreen`).
   - Teacher marks entry sheet (`EnterMarksScreen`) restricted to assigned classes and subjects.
   - Pure domain calculation engine (`MarksCalculator`) validating score boundaries, computing percentages, evaluating grades (`A+`, `A`, `B`, `C`, `D`, `F`), pass/fail determinations, and absent handling.
   - Deterministic Firestore document IDs: `{examId}_{classId}_{subjectId}_{studentId}`.
   - Student academic report card screen (`StudentResultsScreen`) displaying individual performance breakdowns.
   - Verified in `lib/features/results/`.
9. **Trilingual Localization Engine**:
   - Complete support for English (`en`), Urdu (`ur`), and Arabic (`ar`).
   - 330 translation keys with 100% parity across all `.arb` files.
   - In-app language picker popup available on all major app bars.
   - Proper RTL handling and bidirectional text formatting.
   - Verified in `lib/core/localization/` and `lib/l10n/`.

---

## 8. Partially Completed Features & Limitations

1. **Fee Management (`lib/features/fees/`)**:
   - **Current State**: UI (`AdminFeesScreen`) and calculation logic (`FeeCalculator`, `AdminFeeProvider`) are implemented.
   - **Limitation**: Calculations run strictly in-memory by reading students from `StudentProvider` and linking legacy SQLite fee records from `FeeProvider`. There is **no dedicated Cloud Firestore collection**, no remote data source, no repository implementation, and no Firestore security rules for fees.
2. **Book / Syllabus Progress Tracking (`lib/features/books/`)**:
   - **Current State**: UI (`AdminBookProgressScreen`), domain entity (`BookProgress`), and calculator (`BookProgressCalculator`, `BookProgressProvider`) are implemented.
   - **Limitation**: Like fees, it operates in-memory by linking `StudentProvider`, `SubjectProvider`, and legacy SQLite `LessonProvider`. There is no Firestore collection for student syllabus tracking.
3. **Student Dashboard Incomplete Links**:
   - In `lib/features/dashboard/presentation/screens/student_dashboard.dart`:
     - `myResults` -> Navigates to `StudentResultsScreen` (Working).
     - `myAttendance` -> Taps trigger `comingSoon` snackbar.
     - `myProgress` -> Taps trigger `comingSoon` snackbar.
     - `myHistory` -> Taps trigger `comingSoon` snackbar.
4. **Teacher Dashboard Incomplete Links**:
   - In `lib/features/dashboard/presentation/screens/teacher_dashboard.dart`:
     - `myStudents`, `myClasses`, `takeAttendance`, `enterMarks` -> Fully wired and working.
     - `bookProgress` -> Taps trigger `comingSoon` snackbar.
     - `studentHistory` -> Taps trigger `comingSoon` snackbar.
5. **Admin Dashboard Placeholders**:
   - Stat cards display static placeholder values (`0` for students, teachers, classes; `--` for attendance rate).
   - Bottom navigation items (Notifications, Profile) change tab index but have no screen implementations.
   - "View All" on Quick Actions shows `comingSoon`.

---

## 9. Missing Features for Production Readiness

### 9.1 Essential Production Features
1. **Firestore Backend for Fees**:
   - Firestore collection `/feeStructures/{classId}` and `/feePayments/{paymentId}`.
   - Remote data source, repository, and use cases.
   - Firestore security rules (Admin full access; Student read-own-fees).
   - Fee payment collection dialog with receipt generation.
2. **Firestore Backend for Syllabus / Book Progress**:
   - Firestore collection `/syllabus/{subjectId}` (chapters/lessons) and `/studentLessonProgress/{studentId_subjectId}`.
   - Teacher screen to update daily lesson completion (e.g., Para/Surah/Ruku for Hifz, Chapter/Page for Dars-e-Nizami).
   - Student view of their personal syllabus progress.
3. **Student Personal Attendance View**:
   - Dedicated screen for students to view their personal monthly attendance calendar, total attended days, leaves, and attendance percentage.
4. **User Profile & Password Management**:
   - Profile view for logged-in Admin, Teacher, and Student.
   - Self-service password change and credential recovery flows.
5. **PDF / Printable Report Generation**:
   - Export student term report cards to printable PDF.
   - Export monthly fee vouchers / payment receipts.
6. **Push Notifications**:
   - Firebase Cloud Messaging (FCM) integration for absence alerts to parents, fee due notifications, and exam announcements.

---

## 10. Database Structure & Security Rules

### 10.1 Cloud Firestore Collections Reference

#### 1. `users/{uid}`
- **Document ID**: Firebase Auth UID
- **Fields**:
  - `uid`: `string`
  - `name`: `string`
  - `email`: `string`
  - `role`: `string` (`'admin'`, `'teacher'`, `'student'`)
  - `isActive`: `boolean`
  - `teacherId`: `string?` (Required if role == 'teacher')
  - `studentId`: `string?` (Required if role == 'student')
  - `classId`: `string?` (Associated class if role == 'student')

#### 2. `classes/{classId}`
- **Document ID**: Auto-generated or seeded (e.g. `class_1`)
- **Fields**:
  - `id`: `string`
  - `nameEn`: `string`
  - `nameUr`: `string`
  - `nameAr`: `string`
  - `order`: `number`
  - `isActive`: `boolean`
  - `createdAt`: `timestamp`

#### 3. `subjects/{subjectId}`
- **Document ID**: Auto-generated (e.g. `subject_quran`)
- **Fields**:
  - `id`: `string`
  - `nameEn`: `string`
  - `nameUr`: `string`
  - `nameAr`: `string`
  - `code`: `string?`
  - `isActive`: `boolean`
  - `createdAt`: `timestamp`

#### 4. `teachers/{teacherId}`
- **Document ID**: Auto-generated Firestore ID
- **Fields**:
  - `id`: `string`
  - `name`: `string`
  - `fatherName`: `string`
  - `phone`: `string?`
  - `address`: `string?`
  - `qualification`: `string?`
  - `isActive`: `boolean`
  - `authUid`: `string?`
  - `email`: `string?`
  - `assignedClassIds`: `list<string>` (Deprecated, preserved for backward compatibility)
  - `createdAt`: `timestamp`

#### 5. `teachingAssignments/{assignmentId}`
- **Document ID**: Auto-generated Firestore ID
- **Fields**:
  - `id`: `string`
  - `teacherId`: `string`
  - `classId`: `string`
  - `subjectId`: `string`
  - `createdAt`: `timestamp`

#### 6. `teacherClassAccess/{teacherId_classId}`
- **Document ID**: Composite key `{teacherId}_{classId}` (e.g., `V2xU2I5M2uc4VVfwSTGK_class_1`)
- **Purpose**: High-performance authorization index queried by Firestore security rules.
- **Fields**:
  - `teacherId`: `string`
  - `classId`: `string`
  - `isActive`: `boolean`
  - `subjectIds`: `list<string>` (All subject IDs assigned to this teacher for this class)
  - `updatedAt`: `timestamp`

#### 7. `students/{studentId}`
- **Document ID**: Auto-generated Firestore ID
- **Fields**:
  - `id`: `string`
  - `name`: `string`
  - `fatherName`: `string`
  - `classId`: `string`
  - `rollNumber`: `string`
  - `phone`: `string?`
  - `address`: `string?`
  - `email`: `string?`
  - `isActive`: `boolean`
  - `accountStatus`: `string` (`'active'`, `'pending'`)
  - `requestedByTeacherId`: `string?`
  - `authUid`: `string?`
  - `createdAt`: `timestamp`

#### 8. `attendance/{attendanceId}`
- **Document ID**: Auto-generated Firestore ID
- **Fields**:
  - `id`: `string`
  - `studentId`: `string`
  - `classId`: `string`
  - `teacherId`: `string`
  - `dateKey`: `string` (Format: `YYYY-MM-DD`)
  - `status`: `string` (`'present'`, `'absent'`, `'leave'`)
  - `createdAt`: `timestamp`
  - `updatedAt`: `timestamp`

#### 9. `exams/{examId}`
- **Document ID**: Auto-generated Firestore ID
- **Fields**:
  - `id`: `string`
  - `titleEn`: `string`
  - `titleUr`: `string`
  - `titleAr`: `string`
  - `startDate`: `timestamp`
  - `endDate`: `timestamp`
  - `isActive`: `boolean`
  - `createdAt`: `timestamp`

#### 10. `marks/{markId}`
- **Document ID**: Composite key `{examId}_{classId}_{subjectId}_{studentId}`
- **Fields**:
  - `id`: `string`
  - `examId`: `string`
  - `classId`: `string`
  - `subjectId`: `string`
  - `studentId`: `string`
  - `teacherId`: `string`
  - `obtainedMarks`: `number`
  - `totalMarks`: `number`
  - `percentage`: `number`
  - `grade`: `string`
  - `isPassed`: `boolean`
  - `isAbsent`: `boolean`
  - `remarks`: `string?`
  - `createdAt`: `timestamp`
  - `updatedAt`: `timestamp`

---

### 10.2 Firestore Security Rules Analysis (`firestore.rules`)
The security rules file is 503 lines long, implementing fine-grained role-based security:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Helper functions inspect request.auth.uid in /users/{uid}
    function isAdmin() { ... }
    function isActiveTeacher() { ... }
    function isActiveStudent() { ... }
    function canTeacherAccessClass(classId) { ... }
    function canTeacherAccessClassAndSubject(classId, subjectId) { ... }
    ...
  }
}
```

#### Security Strengths:
1. **Teacher Isolation**: Teachers can only read student records, take attendance, and view/enter marks for classes where an active `teacherClassAccess/{teacherId_classId}` document exists.
2. **Subject-Level Marks Locking**: Even if a teacher has access to a class, `canTeacherAccessClassAndSubject(classId, subjectId)` verifies that `subjectId in accessData.subjectIds`.
3. **Data Integrity Checks**:
   - `isValidAttendanceData(data)` checks strict key lists, valid statuses (`present`, `absent`, `leave`), and validates that the student is actually enrolled in the class via `isStudentEnrolledInClass(...)`.
   - `isValidMarkScore(data)` enforces `totalMarks > 0`, `0 <= obtainedMarks <= totalMarks`, and forces `obtainedMarks == 0` when `isAbsent == true`.
   - Marks document ID must match the schema: `markId == examId + '_' + classId + '_' + subjectId + '_' + studentId`.
4. **Admission Protection**: Teachers can create student profiles only with `accountStatus == 'pending'`, their own `teacherId`, and `authUid == null`. Teachers cannot delete students.

#### Resolved Security Deficiencies:
1. **Student Profile Read Rule (Resolved in Task 1.1)**:
   - Added `isSelfStudentProfile(studentId)` helper verifying `isActiveStudent() && currentStudentId() == studentId`.
   - Updated `match /students/{studentId}` `allow read:` to permit `isSelfStudentProfile(studentId)`.
   - Verified via emulator security test suite (37 tests passing): students can read ONLY their own profile; reads to other profiles, queries across students, inactive accounts, and unauthenticated requests are strictly denied. Writes/updates/deletes remain admin-only or teacher-restricted.

2. **Account Deactivation and Deletion (Resolved in Task E1)**:
   - Deactivation is server-side through the `setAccountStatus` callable Cloud Function (`functions/account_management.js`). It sets `isActive=false` on the teacher/student profile and every linked `users/{uid}` document, turns off the teacher's `teacherClassAccess` records, disables the Firebase Auth account and revokes refresh tokens. Reactivation reverses this and rebuilds class access from active `teachingAssignments`.
   - "Delete" in the app is now a soft deactivation; attendance, marks, fees and progress are kept.
   - Permanent deletion runs only through the `permanentlyDeleteAccount` Cloud Function: Admin of the same institution, account already deactivated, explicit confirmation, and refused when any attendance/marks/fee/progress history exists.
   - Rules: clients can no longer delete `teachers`, `students` or `users` documents, and teachers can no longer change a student's `isActive`.
   - Verified by `test_rules/account_lifecycle_security_test.js` (Firestore + Auth emulators) and `test/features/auth/account_lifecycle_test.dart`.

#### Critical Security Rule Omissions (Technical Debt):
1. **Missing Collections in Rules**:
   - There are **no security rules** for fees (e.g. `/fees`, `/feeRecords`, `/feeStructures`).
   - There are **no security rules** for syllabus / book progress.

---

## 11. Current Errors, Technical Debt & Codebase Cleanliness

### 11.1 Confirmed Technical Debt
1. **Leftover Diagnostic Code**:
   - In `lib/features/students/data/datasources/student_remote_data_source.dart` (lines 46–77): Hardcoded diagnostic test reads referencing test student ID `uTm6W6fAJDeUx6nifBPF` and verbose `debugPrint` statements.
   - In `lib/features/dashboard/presentation/screens/teacher_dashboard.dart` (lines 40–46): Debug builder printing `AppUser.teacherId` to console.
2. **Dead Legacy SQLite Codebase**:
   - The entire legacy SQLite architecture (`lib/models/`, `lib/providers/`, `lib/repositories/`, `lib/screens/`, `lib/services/database_service.dart`) remains in the project.
   - Legacy providers (`legacy.StudentProvider`, `legacy_teacher.TeacherProvider`, `legacy_attendance.AttendanceProvider`, `ClassProvider`, `FeeProvider`, `LessonProvider`) are still registered in `MyApp` inside `lib/main.dart`, consuming memory and confusing developers.
3. **Outdated Boilerplate Test**:
   - `test/widget_test.dart` still contains the original Flutter counter test (`Counter increments smoke test`), which attempts to tap `Icons.add` on `MyApp`. This fails because `MyApp` does not contain a counter.
4. **Sandbox Host Path Access during CLI Commands**:
   - Running `flutter test` directly from Windows PowerShell inside sandboxed environments can block due to Flutter attempting to delete/write telemetry files in `AppData\Roaming\.dart-tool\dart-flutter-telemetry.log`.
   - *Verification note*: Static analysis with Dart analysis tools verified **0 compilation errors and 0 lint warnings** across the codebase.

---

## 12. Testing & Publishing Readiness

### 12.1 Existing Test Suites (18 Test Files)
The test suite covers providers, domain calculators, entities, and screens:
- **Attendance**: `attendance_provider_test.dart`, `admin_attendance_screen_test.dart`
- **Auth**: `auth_provider_test.dart`
- **Books**: `book_progress_calculator_test.dart`, `book_progress_provider_test.dart`, `admin_book_progress_screen_test.dart`
- **Fees**: `fee_calculator_test.dart`, `admin_fee_provider_test.dart`, `admin_fees_screen_test.dart`
- **Results**: `marks_calculator_test.dart`, `marks_entities_test.dart`, `marks_provider_test.dart`, `exam_provider_test.dart`, `enter_marks_screen_test.dart`, `student_results_screen_test.dart`
- **Students & Teachers**: `student_provider_test.dart`, `teacher_provider_test.dart`
- **Security Rules**: 5 Node.js test scripts in `test_rules/` utilizing `@firebase/rules-unit-testing`.

### 12.2 Android Release Readiness Assessment
- **Application ID**: Currently `com.example.madrasa_soffa` in `android/app/build.gradle.kts`. Must be changed to a production bundle ID (e.g. `com.madrasasoffa.app`).
- **Release Signing**: `buildTypes.release` currently uses `signingConfigs.getByName("debug")`. A release keystore (`key.jks`) and `key.properties` must be configured.
- **Min / Target SDK**: `compileSdk = flutter.compileSdkVersion`, `minSdk = flutter.minSdkVersion` (21+), `targetSdk = flutter.targetSdkVersion` (34+).
- **NDK Version**: Configured to `27.0.12077973`.
- **App Launcher Icons**: Currently uses default Flutter icon (`@mipmap/ic_launcher`). Production icons for MDPI through XXXHDPI must be generated.

---

## 13. Phased Development Roadmap

```
┌────────────────────────────────────────────────────────┐
│ PHASE 1: Code Cleanliness, Security & Stabilization    │
│ Fix rule omissions, purge debug prints, update tests   │
└───────────────────────────┬────────────────────────────┘
                            ▼
┌────────────────────────────────────────────────────────┐
│ PHASE 2: Firestore Backend for Fees & Book Progress    │
│ Replace in-memory calculations with Firestore tables   │
└───────────────────────────┬────────────────────────────┘
                            ▼
┌────────────────────────────────────────────────────────┐
│ PHASE 3: Complete Student & Teacher Dashboards         │
│ Student attendance, teacher syllabus tracking, profiles│
└───────────────────────────┬────────────────────────────┘
                            ▼
┌────────────────────────────────────────────────────────┐
│ PHASE 4: PDF Exporting, Receipts & Reports             │
│ Printable report cards, fee vouchers, notifications    │
└───────────────────────────┬────────────────────────────┘
                            ▼
┌────────────────────────────────────────────────────────┐
│ PHASE 5: Android Production Signing & Store Release    │
│ Bundle ID, release keystore, splash screens, publish   │
└───────────────────────────┬────────────────────────────┘
```

### Phase 1: Stabilization, Security Rule Patch & Code Cleanliness
- **Goals**: Resolve identified technical debt without introducing new features.
- **Tasks**:
  1. [x] **Task 1.1 - Student Firestore Access Fix**: Patch `firestore.rules` allowing active students to read only their own `/students/{studentId}` document. Verified with 37 passing emulator tests.
  2. [ ] **Task 1.2 - Purge Diagnostic Artifacts**: Clean up leftover diagnostic prints in `student_remote_data_source.dart` and `teacher_dashboard.dart`.
  3. [ ] **Task 1.3 - Default Test Fix**: Replace the obsolete counter test in `test/widget_test.dart` with an `AuthWrapper` smoke test.
  4. [ ] **Task 1.4 - Full Test Verification**: Ensure all unit and widget tests pass.
- **Files**: `firestore.rules`, `lib/features/students/data/datasources/student_remote_data_source.dart`, `lib/features/dashboard/presentation/screens/teacher_dashboard.dart`, `test/widget_test.dart`.
- **Acceptance Criteria**: Static analysis reports 0 issues; tests pass cleanly; students can load personal data without permission errors.

### Phase 2: Firestore Backend for Fees & Book Progress
- **Goals**: Transition `fees` and `books` from in-memory / SQLite bridges to native Cloud Firestore Clean Architecture.
- **Tasks**:
  1. Design and implement Firestore data sources and repositories for `/feeStructures` and `/feePayments`.
  2. Implement Firestore security rules for fees.
  3. Wire `AdminFeeProvider` to the new repository and build the "Collect Fee" dialog.
  4. Design and implement Firestore data sources and repositories for `/bookProgress` or `/studentLessonProgress`.
  5. Safely deprecate legacy SQLite models and remove legacy providers from `lib/main.dart`.
- **Files**: `lib/features/fees/**`, `lib/features/books/**`, `firestore.rules`, `lib/main.dart`.
- **Acceptance Criteria**: Admin can record real fee payments to Firestore and track lesson progress without legacy SQLite dependencies.

### Phase 3: Complete Student & Teacher Dashboards
- **Goals**: Activate all placeholder tiles currently displaying `comingSoon`.
- **Tasks**:
  1. Implement `StudentAttendanceScreen` showing personal monthly attendance calendar and statistics.
  2. Implement Teacher Syllabus Progress screen allowing teachers to update daily lesson completion.
  3. Wire dynamic counts (real student count, teacher count, class count, today's attendance rate) to `AdminStatCard` in `AdminDashboard`.
  4. Build User Profile screen with password change functionality.
- **Files**: `lib/features/dashboard/presentation/screens/**`, `lib/features/attendance/**`, `lib/features/books/**`.
- **Acceptance Criteria**: No tile in the Teacher or Student dashboard triggers `comingSoon`.

### Phase 4: PDF Exporting, Receipts & Reports
- **Goals**: Enable printing and offline sharing of official madrasa documents.
- **Tasks**:
  1. Integrate `pdf` and `printing` packages.
  2. Implement printable Trilingual Report Card generator with madrasa header, student details, exam marks, grades, and teacher signature box.
  3. Implement printable Fee Receipt voucher generator.
- **Files**: `lib/features/results/presentation/**`, `lib/features/fees/presentation/**`.
- **Acceptance Criteria**: Admin and students can generate and download/print high-quality PDF report cards and fee slips.

### Phase 5: Android Production Signing & Store Release
- **Goals**: Package and prepare the application for Google Play Store release.
- **Tasks**:
  1. Update package namespace and application ID from `com.example.madrasa_soffa` to `com.madrasasoffa.app`.
  2. Generate release upload keystore (`upload-keystore.jks`) and configure `android/key.properties`.
  3. Update app name, launcher icons, and splash screen.
  4. Build and test release app bundle (`flutter build appbundle`).
- **Files**: `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`, `pubspec.yaml`.
- **Acceptance Criteria**: Signed `.aab` passes all Google Play Console pre-launch checks.

---

## 14. Immediate Next Task Recommendation

### Completed Task: **Task 1.1 - Student Firestore Access Fix** (Verified)
- **Status**: Completed and verified against Firestore emulator (37/37 tests passed).
- **Rule Changes**: `isSelfStudentProfile(studentId)` implemented and integrated into `students/{studentId}` read rule. Students can read only their own documents; write, update, delete, and reading other profiles remain strictly blocked.

### Recommended Next Task: **Task 1.2 - Purge Diagnostic Artifacts & Fix Boilerplate Test**

**Why this should be completed next**:
1. **Elimination of Diagnostic Artifacts**: Production files (`student_remote_data_source.dart` and `teacher_dashboard.dart`) still contain hardcoded test IDs (`uTm6W6fAJDeUx6nifBPF`) and debug statements from earlier emulator testing.
2. **Broken Default Test**: `test/widget_test.dart` is broken because it tests a non-existent counter widget, obstructing automated test passes.
3. **Completing Phase 1**: Completing these two cleanup items concludes Phase 1 Stabilization, providing a clean, verified foundation for Phase 2 (Firestore Backend for Fees and Book Progress).

---

## 15. CHATGPT + ANTIGRAVITY DEVELOPMENT WORKFLOW

To achieve a production-ready, published Madrasa Management System, follow this collaborative development process:

```
┌────────────────────────────────────────────────────────┐
│                   DEVELOPER (YOU)                      │
│   Transfers prompts, copies code, verifies deliverables│
└───────────────▲────────────────────────────┬───────────┘
                │                            │
      Transfers context & plan     Executes approved tasks
                │                            │
┌───────────────┴───────────────┐  ┌─────────▼───────────┐
│            CHATGPT            │  │     ANTIGRAVITY     │
│  - Architecture Reviewer      │  │  - Codebase Reader  │
│  - Phase & Task Planner       │  │  - Code Editor      │
│  - Security Rule Reviewer     │  │  - Test Runner      │
│  - Localization Verifier      │  │  - Verification     │
└───────────────────────────────┘  └─────────────────────┘
```

### Roles & Responsibilities
- **ChatGPT**:
  - Serves as the **Development Architect and Planner**.
  - Analyzes architecture, plans incremental steps according to the roadmap, reviews code diffs, verifies localization completeness, and designs test cases.
- **Antigravity**:
  - Serves as the **Hands-on Execution Agent**.
  - Reads actual workspace files, applies targeted code edits, runs Flutter static analysis and tests, verifies compilation, and updates this documentation.
- **Developer**:
  - Directs development, coordinates prompts between ChatGPT and Antigravity, and tests physical device runtime behaviors.

### Operating Rules
1. **Strict Adherence to `AGENTS.md`**:
   - **Mandatory Localization**: Every new string must be added to `app_en.arb`, `app_ur.arb`, and `app_ar.arb`.
   - **Preserve Clean Architecture**: Maintain existing providers, repositories, use cases, and entities. Do not introduce new state management packages.
   - **Firebase Security**: Never weaken Firestore rules to resolve permission errors.
   - **Testing First**: Run analysis and relevant tests after every modification.
2. **Small, Verifiable Batches**:
   - Work must proceed in small, self-contained tasks (one feature or fix per step).
   - After each step, a task report must specify: files changed, localization keys added, tests run, and results.
3. **Continuous Documentation Updates**:
   - As new features move from "Partially Completed" or "Missing" to "Completed", `MADRASA_PROJECT_CONTEXT.md` must be updated to maintain an accurate source of truth.

