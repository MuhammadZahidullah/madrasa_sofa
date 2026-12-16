import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('ur'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Suffah Education'**
  String get appTitle;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @students.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get students;

  /// No description provided for @teachers.
  ///
  /// In en, this message translates to:
  /// **'Teachers'**
  String get teachers;

  /// No description provided for @classes.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get classes;

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// No description provided for @books.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get books;

  /// No description provided for @fees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get fees;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @urdu.
  ///
  /// In en, this message translates to:
  /// **'Urdu'**
  String get urdu;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter email'**
  String get enterEmail;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get enterPassword;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get invalidEmail;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid credentials'**
  String get invalidCredentials;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed'**
  String get loginFailed;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get admin;

  /// No description provided for @teacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get teacher;

  /// No description provided for @student.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get student;

  /// No description provided for @accountDisabled.
  ///
  /// In en, this message translates to:
  /// **'Account disabled'**
  String get accountDisabled;

  /// No description provided for @accountNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Account profile not configured. Contact the administrator.'**
  String get accountNotConfigured;

  /// No description provided for @institutionNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'No institution assigned to this account. Contact the administrator.'**
  String get institutionNotAssigned;

  /// No description provided for @unknownRole.
  ///
  /// In en, this message translates to:
  /// **'Unknown role'**
  String get unknownRole;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @bookProgress.
  ///
  /// In en, this message translates to:
  /// **'Book Progress'**
  String get bookProgress;

  /// No description provided for @studentHistory.
  ///
  /// In en, this message translates to:
  /// **'Student History'**
  String get studentHistory;

  /// No description provided for @myStudents.
  ///
  /// In en, this message translates to:
  /// **'My Students'**
  String get myStudents;

  /// No description provided for @myClasses.
  ///
  /// In en, this message translates to:
  /// **'My Classes'**
  String get myClasses;

  /// No description provided for @takeAttendance.
  ///
  /// In en, this message translates to:
  /// **'Take Attendance'**
  String get takeAttendance;

  /// No description provided for @enterMarks.
  ///
  /// In en, this message translates to:
  /// **'Enter Marks'**
  String get enterMarks;

  /// No description provided for @myAttendance.
  ///
  /// In en, this message translates to:
  /// **'My Attendance'**
  String get myAttendance;

  /// No description provided for @myResults.
  ///
  /// In en, this message translates to:
  /// **'My Results'**
  String get myResults;

  /// No description provided for @myProgress.
  ///
  /// In en, this message translates to:
  /// **'My Progress'**
  String get myProgress;

  /// No description provided for @myHistory.
  ///
  /// In en, this message translates to:
  /// **'My History'**
  String get myHistory;

  /// No description provided for @manageTeachers.
  ///
  /// In en, this message translates to:
  /// **'Manage Teachers'**
  String get manageTeachers;

  /// No description provided for @manageStudents.
  ///
  /// In en, this message translates to:
  /// **'Manage Students'**
  String get manageStudents;

  /// No description provided for @manageClasses.
  ///
  /// In en, this message translates to:
  /// **'Manage Classes'**
  String get manageClasses;

  /// No description provided for @profileFetchFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your account profile. Please try again or contact the administrator.'**
  String get profileFetchFailed;

  /// No description provided for @overviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Here\'s today\'s madrasa overview'**
  String get overviewSubtitle;

  /// No description provided for @assalamuAlaikum.
  ///
  /// In en, this message translates to:
  /// **'Assalamu Alaikum, {name}'**
  String assalamuAlaikum(String name);

  /// No description provided for @totalEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Total enrolled'**
  String get totalEnrolled;

  /// No description provided for @activeTeachers.
  ///
  /// In en, this message translates to:
  /// **'Active teachers'**
  String get activeTeachers;

  /// No description provided for @totalClassesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Total classes'**
  String get totalClassesSubtitle;

  /// No description provided for @todaysAttendance.
  ///
  /// In en, this message translates to:
  /// **'Today\'s attendance'**
  String get todaysAttendance;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @addStudent.
  ///
  /// In en, this message translates to:
  /// **'Add Student'**
  String get addStudent;

  /// No description provided for @addTeacher.
  ///
  /// In en, this message translates to:
  /// **'Add Teacher'**
  String get addTeacher;

  /// No description provided for @registerNewStudent.
  ///
  /// In en, this message translates to:
  /// **'Register a new student'**
  String get registerNewStudent;

  /// No description provided for @registerNewTeacher.
  ///
  /// In en, this message translates to:
  /// **'Register a new teacher'**
  String get registerNewTeacher;

  /// No description provided for @management.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get management;

  /// No description provided for @viewManageStudents.
  ///
  /// In en, this message translates to:
  /// **'View and manage all students'**
  String get viewManageStudents;

  /// No description provided for @viewManageTeachers.
  ///
  /// In en, this message translates to:
  /// **'View and manage all teachers'**
  String get viewManageTeachers;

  /// No description provided for @manageClassesSections.
  ///
  /// In en, this message translates to:
  /// **'Manage classes and sections'**
  String get manageClassesSections;

  /// No description provided for @viewManageAttendance.
  ///
  /// In en, this message translates to:
  /// **'View and manage attendance'**
  String get viewManageAttendance;

  /// No description provided for @manageExamResults.
  ///
  /// In en, this message translates to:
  /// **'Manage exam results'**
  String get manageExamResults;

  /// No description provided for @trackBookProgress.
  ///
  /// In en, this message translates to:
  /// **'Track book and lesson progress'**
  String get trackBookProgress;

  /// No description provided for @manageFeeRecords.
  ///
  /// In en, this message translates to:
  /// **'Manage fee records'**
  String get manageFeeRecords;

  /// No description provided for @homeNav.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeNav;

  /// No description provided for @notificationsNav.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsNav;

  /// No description provided for @profileNav.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileNav;

  /// No description provided for @searchStudents.
  ///
  /// In en, this message translates to:
  /// **'Search by name, father name, roll...'**
  String get searchStudents;

  /// No description provided for @noStudentsFound.
  ///
  /// In en, this message translates to:
  /// **'No students found'**
  String get noStudentsFound;

  /// No description provided for @noStudentsYet.
  ///
  /// In en, this message translates to:
  /// **'No students added yet'**
  String get noStudentsYet;

  /// No description provided for @errorLoadingStudents.
  ///
  /// In en, this message translates to:
  /// **'Failed to load students'**
  String get errorLoadingStudents;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @rollNumber.
  ///
  /// In en, this message translates to:
  /// **'Roll Number'**
  String get rollNumber;

  /// No description provided for @rollNumberPrefix.
  ///
  /// In en, this message translates to:
  /// **'Roll #'**
  String get rollNumberPrefix;

  /// No description provided for @fatherName.
  ///
  /// In en, this message translates to:
  /// **'Father Name'**
  String get fatherName;

  /// No description provided for @classId.
  ///
  /// In en, this message translates to:
  /// **'Class ID'**
  String get classId;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @addNewStudent.
  ///
  /// In en, this message translates to:
  /// **'Add New Student'**
  String get addNewStudent;

  /// No description provided for @editStudent.
  ///
  /// In en, this message translates to:
  /// **'Edit Student'**
  String get editStudent;

  /// No description provided for @studentName.
  ///
  /// In en, this message translates to:
  /// **'Student Name'**
  String get studentName;

  /// No description provided for @enterStudentName.
  ///
  /// In en, this message translates to:
  /// **'Enter student name'**
  String get enterStudentName;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @enterFatherName.
  ///
  /// In en, this message translates to:
  /// **'Enter father\'s name'**
  String get enterFatherName;

  /// No description provided for @fatherNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Father\'s name is required'**
  String get fatherNameRequired;

  /// No description provided for @enterRollNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter roll number'**
  String get enterRollNumber;

  /// No description provided for @rollNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Roll number is required'**
  String get rollNumberRequired;

  /// No description provided for @enterClassId.
  ///
  /// In en, this message translates to:
  /// **'Enter class ID'**
  String get enterClassId;

  /// No description provided for @classIdRequired.
  ///
  /// In en, this message translates to:
  /// **'Class ID is required'**
  String get classIdRequired;

  /// No description provided for @enterPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter phone (optional)'**
  String get enterPhone;

  /// No description provided for @enterAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter address (optional)'**
  String get enterAddress;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @saveStudent.
  ///
  /// In en, this message translates to:
  /// **'Save Student'**
  String get saveStudent;

  /// No description provided for @updateStudent.
  ///
  /// In en, this message translates to:
  /// **'Update Student'**
  String get updateStudent;

  /// No description provided for @studentAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Student added successfully'**
  String get studentAddedSuccess;

  /// No description provided for @studentUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Student updated successfully'**
  String get studentUpdatedSuccess;

  /// No description provided for @studentDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Student deleted successfully'**
  String get studentDeletedSuccess;

  /// No description provided for @deleteStudentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Student'**
  String get deleteStudentTitle;

  /// No description provided for @deleteStudentConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}? This action cannot be undone.'**
  String deleteStudentConfirmation(String name);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @unassignedStudents.
  ///
  /// In en, this message translates to:
  /// **'Unassigned Students'**
  String get unassignedStudents;

  /// No description provided for @unassignedStudentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} students need a class'**
  String unassignedStudentsSubtitle(int count);

  /// No description provided for @noClassesFound.
  ///
  /// In en, this message translates to:
  /// **'No classes found'**
  String get noClassesFound;

  /// No description provided for @selectClass.
  ///
  /// In en, this message translates to:
  /// **'Select Class'**
  String get selectClass;

  /// No description provided for @addClass.
  ///
  /// In en, this message translates to:
  /// **'Add Class'**
  String get addClass;

  /// No description provided for @editClass.
  ///
  /// In en, this message translates to:
  /// **'Edit Class'**
  String get editClass;

  /// No description provided for @deleteClass.
  ///
  /// In en, this message translates to:
  /// **'Delete Class'**
  String get deleteClass;

  /// No description provided for @deleteClassConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}? This action cannot be undone.'**
  String deleteClassConfirmation(String name);

  /// No description provided for @classNameEn.
  ///
  /// In en, this message translates to:
  /// **'Class Name (English)'**
  String get classNameEn;

  /// No description provided for @classNameUr.
  ///
  /// In en, this message translates to:
  /// **'Class Name (Urdu)'**
  String get classNameUr;

  /// No description provided for @classNameAr.
  ///
  /// In en, this message translates to:
  /// **'Class Name (Arabic)'**
  String get classNameAr;

  /// No description provided for @sortOrder.
  ///
  /// In en, this message translates to:
  /// **'Sort Order'**
  String get sortOrder;

  /// No description provided for @enterSortOrder.
  ///
  /// In en, this message translates to:
  /// **'Enter sort order'**
  String get enterSortOrder;

  /// No description provided for @cannotDeleteClassWithStudents.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete this class because {count} students are enrolled in it. Reassign or remove the students first.'**
  String cannotDeleteClassWithStudents(int count);

  /// No description provided for @classAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Class added successfully'**
  String get classAddedSuccess;

  /// No description provided for @classUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Class updated successfully'**
  String get classUpdatedSuccess;

  /// No description provided for @classDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Class deleted successfully'**
  String get classDeletedSuccess;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number'**
  String get invalidNumber;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @classRequired.
  ///
  /// In en, this message translates to:
  /// **'Class is required'**
  String get classRequired;

  /// No description provided for @noClassesAvailableCreateFirst.
  ///
  /// In en, this message translates to:
  /// **'No active classes available. Please create a class first.'**
  String get noClassesAvailableCreateFirst;

  /// No description provided for @searchTeachers.
  ///
  /// In en, this message translates to:
  /// **'Search by name, father name, phone...'**
  String get searchTeachers;

  /// No description provided for @noTeachersFound.
  ///
  /// In en, this message translates to:
  /// **'No teachers found'**
  String get noTeachersFound;

  /// No description provided for @noTeachersYet.
  ///
  /// In en, this message translates to:
  /// **'No teachers added yet'**
  String get noTeachersYet;

  /// No description provided for @errorLoadingTeachers.
  ///
  /// In en, this message translates to:
  /// **'Failed to load teachers'**
  String get errorLoadingTeachers;

  /// No description provided for @teacherName.
  ///
  /// In en, this message translates to:
  /// **'Teacher Name'**
  String get teacherName;

  /// No description provided for @enterTeacherName.
  ///
  /// In en, this message translates to:
  /// **'Enter teacher name'**
  String get enterTeacherName;

  /// No description provided for @addNewTeacher.
  ///
  /// In en, this message translates to:
  /// **'Add New Teacher'**
  String get addNewTeacher;

  /// No description provided for @editTeacher.
  ///
  /// In en, this message translates to:
  /// **'Edit Teacher'**
  String get editTeacher;

  /// No description provided for @saveTeacher.
  ///
  /// In en, this message translates to:
  /// **'Save Teacher'**
  String get saveTeacher;

  /// No description provided for @updateTeacher.
  ///
  /// In en, this message translates to:
  /// **'Update Teacher'**
  String get updateTeacher;

  /// No description provided for @teacherAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Teacher added successfully'**
  String get teacherAddedSuccess;

  /// No description provided for @teacherUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Teacher updated successfully'**
  String get teacherUpdatedSuccess;

  /// No description provided for @teacherDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Teacher deleted successfully'**
  String get teacherDeletedSuccess;

  /// No description provided for @deleteTeacherTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Teacher'**
  String get deleteTeacherTitle;

  /// No description provided for @deleteTeacherConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}? This action cannot be undone.'**
  String deleteTeacherConfirmation(String name);

  /// No description provided for @qualification.
  ///
  /// In en, this message translates to:
  /// **'Qualification'**
  String get qualification;

  /// No description provided for @enterQualification.
  ///
  /// In en, this message translates to:
  /// **'Enter qualification (optional)'**
  String get enterQualification;

  /// No description provided for @assignedClasses.
  ///
  /// In en, this message translates to:
  /// **'Assigned Classes'**
  String get assignedClasses;

  /// No description provided for @noClassesAssigned.
  ///
  /// In en, this message translates to:
  /// **'No classes assigned'**
  String get noClassesAssigned;

  /// No description provided for @selectAssignedClasses.
  ///
  /// In en, this message translates to:
  /// **'Select classes taught by this teacher'**
  String get selectAssignedClasses;

  /// No description provided for @subjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get subjects;

  /// No description provided for @viewManageSubjects.
  ///
  /// In en, this message translates to:
  /// **'View and manage subjects'**
  String get viewManageSubjects;

  /// No description provided for @addSubject.
  ///
  /// In en, this message translates to:
  /// **'Add Subject'**
  String get addSubject;

  /// No description provided for @editSubject.
  ///
  /// In en, this message translates to:
  /// **'Edit Subject'**
  String get editSubject;

  /// No description provided for @deleteSubject.
  ///
  /// In en, this message translates to:
  /// **'Delete Subject'**
  String get deleteSubject;

  /// No description provided for @deleteSubjectTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Subject'**
  String get deleteSubjectTitle;

  /// No description provided for @deleteSubjectConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}? This action cannot be undone.'**
  String deleteSubjectConfirmation(String name);

  /// No description provided for @subjectNameEn.
  ///
  /// In en, this message translates to:
  /// **'Subject Name (English)'**
  String get subjectNameEn;

  /// No description provided for @subjectNameUr.
  ///
  /// In en, this message translates to:
  /// **'Subject Name (Urdu)'**
  String get subjectNameUr;

  /// No description provided for @subjectNameAr.
  ///
  /// In en, this message translates to:
  /// **'Subject Name (Arabic)'**
  String get subjectNameAr;

  /// No description provided for @enterSubjectNameEn.
  ///
  /// In en, this message translates to:
  /// **'Enter subject name in English'**
  String get enterSubjectNameEn;

  /// No description provided for @enterSubjectNameUr.
  ///
  /// In en, this message translates to:
  /// **'Enter subject name in Urdu'**
  String get enterSubjectNameUr;

  /// No description provided for @enterSubjectNameAr.
  ///
  /// In en, this message translates to:
  /// **'Enter subject name in Arabic'**
  String get enterSubjectNameAr;

  /// No description provided for @subjectAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Subject added successfully'**
  String get subjectAddedSuccess;

  /// No description provided for @subjectUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Subject updated successfully'**
  String get subjectUpdatedSuccess;

  /// No description provided for @subjectDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Subject deleted successfully'**
  String get subjectDeletedSuccess;

  /// No description provided for @searchSubjects.
  ///
  /// In en, this message translates to:
  /// **'Search subjects...'**
  String get searchSubjects;

  /// No description provided for @noSubjectsFound.
  ///
  /// In en, this message translates to:
  /// **'No subjects found'**
  String get noSubjectsFound;

  /// No description provided for @noSubjectsYet.
  ///
  /// In en, this message translates to:
  /// **'No subjects added yet'**
  String get noSubjectsYet;

  /// No description provided for @errorLoadingSubjects.
  ///
  /// In en, this message translates to:
  /// **'Failed to load subjects'**
  String get errorLoadingSubjects;

  /// No description provided for @activeStatus.
  ///
  /// In en, this message translates to:
  /// **'Active Status'**
  String get activeStatus;

  /// No description provided for @teachingAssignments.
  ///
  /// In en, this message translates to:
  /// **'Teaching Assignments'**
  String get teachingAssignments;

  /// No description provided for @addAssignment.
  ///
  /// In en, this message translates to:
  /// **'Add Assignment'**
  String get addAssignment;

  /// No description provided for @removeAssignment.
  ///
  /// In en, this message translates to:
  /// **'Remove Assignment'**
  String get removeAssignment;

  /// No description provided for @duplicateAssignmentError.
  ///
  /// In en, this message translates to:
  /// **'Duplicate assignment found. Please remove or change.'**
  String get duplicateAssignmentError;

  /// No description provided for @noAssignmentsAdded.
  ///
  /// In en, this message translates to:
  /// **'No teaching assignments added.'**
  String get noAssignmentsAdded;

  /// No description provided for @assignment.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get assignment;

  /// No description provided for @teacherNotLinked.
  ///
  /// In en, this message translates to:
  /// **'Teacher account is not linked to a profile. Please contact the administrator.'**
  String get teacherNotLinked;

  /// No description provided for @teacherProfileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Teacher profile not found. Contact administrator.'**
  String get teacherProfileNotFound;

  /// No description provided for @teacherAccountInactive.
  ///
  /// In en, this message translates to:
  /// **'Teacher account is inactive. Contact administrator.'**
  String get teacherAccountInactive;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Access denied. Contact administrator.'**
  String get permissionDenied;

  /// No description provided for @noClassesAssignedToYou.
  ///
  /// In en, this message translates to:
  /// **'No classes have been assigned to you yet.'**
  String get noClassesAssignedToYou;

  /// No description provided for @present.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get present;

  /// No description provided for @absent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get absent;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @saveAttendance.
  ///
  /// In en, this message translates to:
  /// **'Save Attendance'**
  String get saveAttendance;

  /// No description provided for @attendanceSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Attendance saved successfully.'**
  String get attendanceSavedSuccess;

  /// No description provided for @markAtLeastOneStudent.
  ///
  /// In en, this message translates to:
  /// **'Please mark at least one student.'**
  String get markAtLeastOneStudent;

  /// No description provided for @attendanceDate.
  ///
  /// In en, this message translates to:
  /// **'Attendance Date: {date}'**
  String attendanceDate(String date);

  /// No description provided for @duplicateTeacherWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Possible Duplicate Teacher'**
  String get duplicateTeacherWarningTitle;

  /// No description provided for @duplicateTeacherWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'A teacher with a similar name already exists:\n\nName: {existingName}\nFather Name: {existingFatherName}\n\nDo you still want to create this teacher?'**
  String duplicateTeacherWarningMessage(
    String existingName,
    String existingFatherName,
  );

  /// No description provided for @createAnyway.
  ///
  /// In en, this message translates to:
  /// **'Create Anyway'**
  String get createAnyway;

  /// No description provided for @accountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account Credentials'**
  String get accountDetails;

  /// No description provided for @accountDetailsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set login credentials for the teacher'**
  String get accountDetailsSubtitle;

  /// No description provided for @emailAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already in use by another account.'**
  String get emailAlreadyInUse;

  /// No description provided for @weakPassword.
  ///
  /// In en, this message translates to:
  /// **'The password provided is too weak. Please use at least 6 characters.'**
  String get weakPassword;

  /// No description provided for @teacherAccountCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Teacher account created successfully'**
  String get teacherAccountCreatedSuccess;

  /// No description provided for @teacherAccountCreationFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create teacher account. Please try again.'**
  String get teacherAccountCreationFailed;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailRequired;

  /// No description provided for @teacherCreationUncertain.
  ///
  /// In en, this message translates to:
  /// **'Network issue occurred during creation. Account credentials were preserved. Please check your connection and tap Save again to complete.'**
  String get teacherCreationUncertain;

  /// No description provided for @studentAccountDetailsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set login credentials for the student'**
  String get studentAccountDetailsSubtitle;

  /// No description provided for @studentAccountCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Student account created successfully'**
  String get studentAccountCreatedSuccess;

  /// No description provided for @studentAccountCreationFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create student account. Please try again.'**
  String get studentAccountCreationFailed;

  /// No description provided for @studentCreationUncertain.
  ///
  /// In en, this message translates to:
  /// **'Network issue occurred during creation. Account credentials were preserved. Please check your connection and tap Save again to complete.'**
  String get studentCreationUncertain;

  /// No description provided for @pendingStudentAccounts.
  ///
  /// In en, this message translates to:
  /// **'Pending Student Accounts'**
  String get pendingStudentAccounts;

  /// No description provided for @pendingAccountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review and approve student accounts registered by teachers'**
  String get pendingAccountsSubtitle;

  /// No description provided for @approveAccount.
  ///
  /// In en, this message translates to:
  /// **'Approve Account'**
  String get approveAccount;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending Approval'**
  String get pending;

  /// No description provided for @studentRegistrationPending.
  ///
  /// In en, this message translates to:
  /// **'Student registered successfully. Account is pending Admin approval.'**
  String get studentRegistrationPending;

  /// No description provided for @accountApprovedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Student account approved and activated successfully.'**
  String get accountApprovedSuccess;

  /// No description provided for @accountApprovalFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to approve student account. Please try again.'**
  String get accountApprovalFailed;

  /// No description provided for @noPendingAccounts.
  ///
  /// In en, this message translates to:
  /// **'No pending student accounts'**
  String get noPendingAccounts;

  /// No description provided for @initialPassword.
  ///
  /// In en, this message translates to:
  /// **'Initial Password'**
  String get initialPassword;

  /// No description provided for @enterInitialPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter initial password for student login'**
  String get enterInitialPassword;

  /// No description provided for @confirmApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve Student Account'**
  String get confirmApproveTitle;

  /// No description provided for @studentDetails.
  ///
  /// In en, this message translates to:
  /// **'Student Details'**
  String get studentDetails;

  /// No description provided for @exams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get exams;

  /// No description provided for @manageExams.
  ///
  /// In en, this message translates to:
  /// **'Manage Exams'**
  String get manageExams;

  /// No description provided for @createExam.
  ///
  /// In en, this message translates to:
  /// **'Create Exam'**
  String get createExam;

  /// No description provided for @editExam.
  ///
  /// In en, this message translates to:
  /// **'Edit Exam'**
  String get editExam;

  /// No description provided for @deleteExam.
  ///
  /// In en, this message translates to:
  /// **'Delete Exam'**
  String get deleteExam;

  /// No description provided for @deleteExamConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {title}? This action cannot be undone.'**
  String deleteExamConfirmation(String title);

  /// No description provided for @examTitleEn.
  ///
  /// In en, this message translates to:
  /// **'Exam Title (English)'**
  String get examTitleEn;

  /// No description provided for @examTitleUr.
  ///
  /// In en, this message translates to:
  /// **'Exam Title (Urdu)'**
  String get examTitleUr;

  /// No description provided for @examTitleAr.
  ///
  /// In en, this message translates to:
  /// **'Exam Title (Arabic)'**
  String get examTitleAr;

  /// No description provided for @enterExamTitleEn.
  ///
  /// In en, this message translates to:
  /// **'Enter exam title in English'**
  String get enterExamTitleEn;

  /// No description provided for @enterExamTitleUr.
  ///
  /// In en, this message translates to:
  /// **'Enter exam title in Urdu'**
  String get enterExamTitleUr;

  /// No description provided for @enterExamTitleAr.
  ///
  /// In en, this message translates to:
  /// **'Enter exam title in Arabic'**
  String get enterExamTitleAr;

  /// No description provided for @examType.
  ///
  /// In en, this message translates to:
  /// **'Exam Type'**
  String get examType;

  /// No description provided for @academicYear.
  ///
  /// In en, this message translates to:
  /// **'Academic Year'**
  String get academicYear;

  /// No description provided for @enterAcademicYear.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2026-2027'**
  String get enterAcademicYear;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// No description provided for @totalMarks.
  ///
  /// In en, this message translates to:
  /// **'Total Marks'**
  String get totalMarks;

  /// No description provided for @passingMarks.
  ///
  /// In en, this message translates to:
  /// **'Passing Marks'**
  String get passingMarks;

  /// No description provided for @obtainedMarks.
  ///
  /// In en, this message translates to:
  /// **'Obtained Marks'**
  String get obtainedMarks;

  /// No description provided for @marks.
  ///
  /// In en, this message translates to:
  /// **'Marks'**
  String get marks;

  /// No description provided for @percentage.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get percentage;

  /// No description provided for @grade.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get grade;

  /// No description provided for @passed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get passed;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @saveMarks.
  ///
  /// In en, this message translates to:
  /// **'Save Marks'**
  String get saveMarks;

  /// No description provided for @marksSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Marks saved successfully'**
  String get marksSavedSuccess;

  /// No description provided for @invalidMarksError.
  ///
  /// In en, this message translates to:
  /// **'Obtained marks cannot exceed total marks or be negative'**
  String get invalidMarksError;

  /// No description provided for @noExamsFound.
  ///
  /// In en, this message translates to:
  /// **'No exams found'**
  String get noExamsFound;

  /// No description provided for @noExamsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No active exams available'**
  String get noExamsAvailable;

  /// No description provided for @selectExam.
  ///
  /// In en, this message translates to:
  /// **'Select Exam'**
  String get selectExam;

  /// No description provided for @selectSubject.
  ///
  /// In en, this message translates to:
  /// **'Select Subject'**
  String get selectSubject;

  /// No description provided for @noStudentsInClass.
  ///
  /// In en, this message translates to:
  /// **'No students found in this class'**
  String get noStudentsInClass;

  /// No description provided for @noMarksRecorded.
  ///
  /// In en, this message translates to:
  /// **'No marks recorded yet'**
  String get noMarksRecorded;

  /// No description provided for @marksRemarks.
  ///
  /// In en, this message translates to:
  /// **'Remarks (Optional)'**
  String get marksRemarks;

  /// No description provided for @termExam.
  ///
  /// In en, this message translates to:
  /// **'Term Exam'**
  String get termExam;

  /// No description provided for @monthlyExam.
  ///
  /// In en, this message translates to:
  /// **'Monthly Test'**
  String get monthlyExam;

  /// No description provided for @finalExam.
  ///
  /// In en, this message translates to:
  /// **'Final Exam'**
  String get finalExam;

  /// No description provided for @examAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Exam created successfully'**
  String get examAddedSuccess;

  /// No description provided for @examUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Exam updated successfully'**
  String get examUpdatedSuccess;

  /// No description provided for @examDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Exam deleted successfully'**
  String get examDeletedSuccess;

  /// No description provided for @markAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get markAbsent;

  /// No description provided for @selectExamToViewResults.
  ///
  /// In en, this message translates to:
  /// **'Select an exam to view results'**
  String get selectExamToViewResults;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchExams.
  ///
  /// In en, this message translates to:
  /// **'Search exams...'**
  String get searchExams;

  /// No description provided for @adminAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance Management'**
  String get adminAttendance;

  /// No description provided for @selectSection.
  ///
  /// In en, this message translates to:
  /// **'Select Section'**
  String get selectSection;

  /// No description provided for @section.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get section;

  /// No description provided for @allSections.
  ///
  /// In en, this message translates to:
  /// **'All Sections'**
  String get allSections;

  /// No description provided for @sectionA.
  ///
  /// In en, this message translates to:
  /// **'Section A'**
  String get sectionA;

  /// No description provided for @totalStudents.
  ///
  /// In en, this message translates to:
  /// **'Total Students'**
  String get totalStudents;

  /// No description provided for @presentStudents.
  ///
  /// In en, this message translates to:
  /// **'Present Students'**
  String get presentStudents;

  /// No description provided for @absentStudents.
  ///
  /// In en, this message translates to:
  /// **'Absent Students'**
  String get absentStudents;

  /// No description provided for @leaveStudents.
  ///
  /// In en, this message translates to:
  /// **'On Leave'**
  String get leaveStudents;

  /// No description provided for @unmarkedStudents.
  ///
  /// In en, this message translates to:
  /// **'Not Marked'**
  String get unmarkedStudents;

  /// No description provided for @attendanceRate.
  ///
  /// In en, this message translates to:
  /// **'Attendance Rate'**
  String get attendanceRate;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @noAttendanceRecords.
  ///
  /// In en, this message translates to:
  /// **'No attendance records found for this date'**
  String get noAttendanceRecords;

  /// No description provided for @attendanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Attendance Summary'**
  String get attendanceSummary;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get selectDate;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @noPresentStudents.
  ///
  /// In en, this message translates to:
  /// **'No present students found'**
  String get noPresentStudents;

  /// No description provided for @noAbsentStudents.
  ///
  /// In en, this message translates to:
  /// **'No absent students found'**
  String get noAbsentStudents;

  /// No description provided for @noLeaveStudents.
  ///
  /// In en, this message translates to:
  /// **'No students on leave'**
  String get noLeaveStudents;

  /// No description provided for @noUnmarkedStudents.
  ///
  /// In en, this message translates to:
  /// **'All students have attendance recorded'**
  String get noUnmarkedStudents;

  /// No description provided for @attendanceReports.
  ///
  /// In en, this message translates to:
  /// **'Attendance Reports'**
  String get attendanceReports;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearly;

  /// No description provided for @searchStudentPrompt.
  ///
  /// In en, this message translates to:
  /// **'Search student by name or roll number...'**
  String get searchStudentPrompt;

  /// No description provided for @sortHighestFirst.
  ///
  /// In en, this message translates to:
  /// **'Highest Attendance First'**
  String get sortHighestFirst;

  /// No description provided for @sortLowestFirst.
  ///
  /// In en, this message translates to:
  /// **'Lowest Attendance First'**
  String get sortLowestFirst;

  /// No description provided for @totalSessions.
  ///
  /// In en, this message translates to:
  /// **'Recorded Sessions'**
  String get totalSessions;

  /// No description provided for @totalPresent.
  ///
  /// In en, this message translates to:
  /// **'Total Present'**
  String get totalPresent;

  /// No description provided for @totalAbsent.
  ///
  /// In en, this message translates to:
  /// **'Total Absent'**
  String get totalAbsent;

  /// No description provided for @totalLeave.
  ///
  /// In en, this message translates to:
  /// **'Total Leave'**
  String get totalLeave;

  /// No description provided for @selectMonth.
  ///
  /// In en, this message translates to:
  /// **'Select Month'**
  String get selectMonth;

  /// No description provided for @selectYear.
  ///
  /// In en, this message translates to:
  /// **'Select Year'**
  String get selectYear;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous Month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next Month'**
  String get nextMonth;

  /// No description provided for @previousYear.
  ///
  /// In en, this message translates to:
  /// **'Previous Year'**
  String get previousYear;

  /// No description provided for @nextYear.
  ///
  /// In en, this message translates to:
  /// **'Next Year'**
  String get nextYear;

  /// No description provided for @adminBookProgress.
  ///
  /// In en, this message translates to:
  /// **'Book Progress Management'**
  String get adminBookProgress;

  /// No description provided for @progressOverview.
  ///
  /// In en, this message translates to:
  /// **'Progress Overview'**
  String get progressOverview;

  /// No description provided for @studentProgress.
  ///
  /// In en, this message translates to:
  /// **'Student Progress'**
  String get studentProgress;

  /// No description provided for @bookWiseProgress.
  ///
  /// In en, this message translates to:
  /// **'Book-wise Progress'**
  String get bookWiseProgress;

  /// No description provided for @classSummary.
  ///
  /// In en, this message translates to:
  /// **'Class Summary'**
  String get classSummary;

  /// No description provided for @averageProgress.
  ///
  /// In en, this message translates to:
  /// **'Average Progress'**
  String get averageProgress;

  /// No description provided for @studentsBehind.
  ///
  /// In en, this message translates to:
  /// **'Students Behind'**
  String get studentsBehind;

  /// No description provided for @onTrack.
  ///
  /// In en, this message translates to:
  /// **'On Track'**
  String get onTrack;

  /// No description provided for @behind.
  ///
  /// In en, this message translates to:
  /// **'Behind'**
  String get behind;

  /// No description provided for @completedLessons.
  ///
  /// In en, this message translates to:
  /// **'Completed Lessons'**
  String get completedLessons;

  /// No description provided for @remainingLessons.
  ///
  /// In en, this message translates to:
  /// **'Remaining Lessons'**
  String get remainingLessons;

  /// No description provided for @totalLessons.
  ///
  /// In en, this message translates to:
  /// **'Total Lessons'**
  String get totalLessons;

  /// No description provided for @lessonDetails.
  ///
  /// In en, this message translates to:
  /// **'Lesson Details'**
  String get lessonDetails;

  /// No description provided for @noLessonsRecorded.
  ///
  /// In en, this message translates to:
  /// **'No lesson progress recorded yet'**
  String get noLessonsRecorded;

  /// No description provided for @noBooksAvailable.
  ///
  /// In en, this message translates to:
  /// **'No books or subjects available for this class'**
  String get noBooksAvailable;

  /// No description provided for @selectStudentToViewDetails.
  ///
  /// In en, this message translates to:
  /// **'Select a student to view detailed progress'**
  String get selectStudentToViewDetails;

  /// No description provided for @studentProgressDetails.
  ///
  /// In en, this message translates to:
  /// **'Student Progress Details'**
  String get studentProgressDetails;

  /// No description provided for @searchStudentsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Search by student name or roll number...'**
  String get searchStudentsPrompt;

  /// No description provided for @allStudents.
  ///
  /// In en, this message translates to:
  /// **'All Students'**
  String get allStudents;

  /// No description provided for @behindStudentsOnly.
  ///
  /// In en, this message translates to:
  /// **'Behind Only'**
  String get behindStudentsOnly;

  /// No description provided for @lessonsCompletedOutOf.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} lessons completed'**
  String lessonsCompletedOutOf(String completed, String total);

  /// No description provided for @zeroLessonsNotice.
  ///
  /// In en, this message translates to:
  /// **'Lesson breakdown not yet recorded'**
  String get zeroLessonsNotice;

  /// No description provided for @noStudentsMatchingSearch.
  ///
  /// In en, this message translates to:
  /// **'No students matching your search'**
  String get noStudentsMatchingSearch;

  /// No description provided for @progressPercentageLabel.
  ///
  /// In en, this message translates to:
  /// **'Progress: {percentage}%'**
  String progressPercentageLabel(String percentage);

  /// No description provided for @booksCount.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get booksCount;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @adminFeesManagement.
  ///
  /// In en, this message translates to:
  /// **'Fees Management'**
  String get adminFeesManagement;

  /// No description provided for @feeOverview.
  ///
  /// In en, this message translates to:
  /// **'Fee Overview'**
  String get feeOverview;

  /// No description provided for @studentFees.
  ///
  /// In en, this message translates to:
  /// **'Student Fees'**
  String get studentFees;

  /// No description provided for @totalFees.
  ///
  /// In en, this message translates to:
  /// **'Total Fees'**
  String get totalFees;

  /// No description provided for @paidAmount.
  ///
  /// In en, this message translates to:
  /// **'Paid Amount'**
  String get paidAmount;

  /// No description provided for @remainingAmount.
  ///
  /// In en, this message translates to:
  /// **'Remaining Amount'**
  String get remainingAmount;

  /// No description provided for @paidStudents.
  ///
  /// In en, this message translates to:
  /// **'Paid Students'**
  String get paidStudents;

  /// No description provided for @outstandingStudents.
  ///
  /// In en, this message translates to:
  /// **'Outstanding Students'**
  String get outstandingStudents;

  /// No description provided for @feeStatus.
  ///
  /// In en, this message translates to:
  /// **'Fee Status'**
  String get feeStatus;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @partial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get partial;

  /// No description provided for @unpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get unpaid;

  /// No description provided for @feeNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not Set'**
  String get feeNotSet;

  /// No description provided for @feeStructureNotSet.
  ///
  /// In en, this message translates to:
  /// **'Fee structure not set for this student'**
  String get feeStructureNotSet;

  /// No description provided for @noFeeRecordsFound.
  ///
  /// In en, this message translates to:
  /// **'No fee records found for this class'**
  String get noFeeRecordsFound;

  /// No description provided for @noPaymentsRecorded.
  ///
  /// In en, this message translates to:
  /// **'No payment history recorded yet'**
  String get noPaymentsRecorded;

  /// No description provided for @studentFeeDetails.
  ///
  /// In en, this message translates to:
  /// **'Student Fee Details'**
  String get studentFeeDetails;

  /// No description provided for @searchFeesPrompt.
  ///
  /// In en, this message translates to:
  /// **'Search by student name or roll number...'**
  String get searchFeesPrompt;

  /// No description provided for @paymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment History'**
  String get paymentHistory;

  /// No description provided for @currencyFormat.
  ///
  /// In en, this message translates to:
  /// **'Rs. {amount}'**
  String currencyFormat(String amount);

  /// No description provided for @noStudentsMatchingFeeSearch.
  ///
  /// In en, this message translates to:
  /// **'No students matching your search'**
  String get noStudentsMatchingFeeSearch;

  /// No description provided for @recordedPaymentsCount.
  ///
  /// In en, this message translates to:
  /// **'Recorded Payments: {count}'**
  String recordedPaymentsCount(String count);

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record Payment'**
  String get recordPayment;

  /// No description provided for @enterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter amount'**
  String get enterAmount;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @selectStudent.
  ///
  /// In en, this message translates to:
  /// **'Select Student'**
  String get selectStudent;

  /// No description provided for @paymentRecordedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded successfully'**
  String get paymentRecordedSuccess;

  /// No description provided for @paymentRecordFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to record payment'**
  String get paymentRecordFailed;

  /// No description provided for @invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid amount greater than 0'**
  String get invalidAmount;

  /// No description provided for @pleaseSelectStudent.
  ///
  /// In en, this message translates to:
  /// **'Please select a student'**
  String get pleaseSelectStudent;

  /// No description provided for @teacherLessonProgress.
  ///
  /// In en, this message translates to:
  /// **'Teacher Lesson Progress'**
  String get teacherLessonProgress;

  /// No description provided for @updateLessonProgress.
  ///
  /// In en, this message translates to:
  /// **'Update Lesson Progress'**
  String get updateLessonProgress;

  /// No description provided for @progressUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Lesson progress updated successfully'**
  String get progressUpdatedSuccess;

  /// No description provided for @progressUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update lesson progress'**
  String get progressUpdateFailed;

  /// No description provided for @invalidLessonCount.
  ///
  /// In en, this message translates to:
  /// **'Completed lessons cannot exceed total lessons'**
  String get invalidLessonCount;

  /// No description provided for @noSubjectsAssigned.
  ///
  /// In en, this message translates to:
  /// **'No subjects assigned for this class'**
  String get noSubjectsAssigned;

  /// No description provided for @overallProgress.
  ///
  /// In en, this message translates to:
  /// **'Overall Progress'**
  String get overallProgress;

  /// No description provided for @noProgressRecordedYet.
  ///
  /// In en, this message translates to:
  /// **'No progress recorded yet'**
  String get noProgressRecordedYet;

  /// No description provided for @totalDays.
  ///
  /// In en, this message translates to:
  /// **'Total Days'**
  String get totalDays;

  /// No description provided for @attendanceHistory.
  ///
  /// In en, this message translates to:
  /// **'Attendance History'**
  String get attendanceHistory;

  /// No description provided for @noAttendanceHistory.
  ///
  /// In en, this message translates to:
  /// **'No attendance records found yet'**
  String get noAttendanceHistory;

  /// No description provided for @studentNotLinked.
  ///
  /// In en, this message translates to:
  /// **'Student profile is not linked to your account'**
  String get studentNotLinked;

  /// No description provided for @overallAttendance.
  ///
  /// In en, this message translates to:
  /// **'Overall Attendance'**
  String get overallAttendance;

  /// No description provided for @myFeeHistory.
  ///
  /// In en, this message translates to:
  /// **'My Fee History'**
  String get myFeeHistory;

  /// No description provided for @totalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total Paid'**
  String get totalPaid;

  /// No description provided for @paymentDate.
  ///
  /// In en, this message translates to:
  /// **'Payment Date'**
  String get paymentDate;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @teacherId.
  ///
  /// In en, this message translates to:
  /// **'Teacher ID'**
  String get teacherId;

  /// No description provided for @studentId.
  ///
  /// In en, this message translates to:
  /// **'Student ID'**
  String get studentId;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @notAssigned.
  ///
  /// In en, this message translates to:
  /// **'Not Assigned'**
  String get notAssigned;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// No description provided for @enterCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter current password'**
  String get enterCurrentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @enterNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get enterNewPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @enterConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Re-enter new password'**
  String get enterConfirmPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @passwordChangedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully'**
  String get passwordChangedSuccess;

  /// No description provided for @wrongCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect current password'**
  String get wrongCurrentPassword;

  /// No description provided for @passwordChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to change password. Please try again.'**
  String get passwordChangeFailed;

  /// No description provided for @requiresRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'Please log out and log in again before changing password'**
  String get requiresRecentLogin;

  /// No description provided for @newPasswordSameAsCurrent.
  ///
  /// In en, this message translates to:
  /// **'New password must be different from current password'**
  String get newPasswordSameAsCurrent;

  /// No description provided for @monthlyFee.
  ///
  /// In en, this message translates to:
  /// **'Monthly Fee (PKR)'**
  String get monthlyFee;

  /// No description provided for @enterMonthlyFee.
  ///
  /// In en, this message translates to:
  /// **'Enter monthly fee (optional)'**
  String get enterMonthlyFee;

  /// No description provided for @setMonthlyFee.
  ///
  /// In en, this message translates to:
  /// **'Set Monthly Fee'**
  String get setMonthlyFee;

  /// No description provided for @invalidFeeAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid, non-negative fee amount'**
  String get invalidFeeAmount;

  /// No description provided for @classFeeUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Class monthly fee updated successfully'**
  String get classFeeUpdatedSuccess;

  /// No description provided for @setFee.
  ///
  /// In en, this message translates to:
  /// **'Set Fee'**
  String get setFee;

  /// No description provided for @editFee.
  ///
  /// In en, this message translates to:
  /// **'Edit Fee'**
  String get editFee;

  /// No description provided for @customFee.
  ///
  /// In en, this message translates to:
  /// **'Custom Fee'**
  String get customFee;

  /// No description provided for @setCustomFee.
  ///
  /// In en, this message translates to:
  /// **'Set Custom Fee'**
  String get setCustomFee;

  /// No description provided for @editCustomFee.
  ///
  /// In en, this message translates to:
  /// **'Edit Custom Fee'**
  String get editCustomFee;

  /// No description provided for @resetToClassFee.
  ///
  /// In en, this message translates to:
  /// **'Reset to Class Fee'**
  String get resetToClassFee;

  /// No description provided for @classDefaultFee.
  ///
  /// In en, this message translates to:
  /// **'Class Default: {amount}'**
  String classDefaultFee(String amount);

  /// No description provided for @customFeeUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Student fee updated successfully'**
  String get customFeeUpdatedSuccess;

  /// No description provided for @feeResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Custom fee removed. Reset to class fee.'**
  String get feeResetSuccess;

  /// No description provided for @feeWaiver.
  ///
  /// In en, this message translates to:
  /// **'Fee Waiver (100%)'**
  String get feeWaiver;

  /// No description provided for @allActivities.
  ///
  /// In en, this message translates to:
  /// **'All Activities'**
  String get allActivities;

  /// No description provided for @studentRegistration.
  ///
  /// In en, this message translates to:
  /// **'Student Registration'**
  String get studentRegistration;

  /// No description provided for @feePayment.
  ///
  /// In en, this message translates to:
  /// **'Fee Payment'**
  String get feePayment;

  /// No description provided for @lessonProgress.
  ///
  /// In en, this message translates to:
  /// **'Lesson Progress'**
  String get lessonProgress;

  /// No description provided for @lessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get lessons;

  /// No description provided for @noActivitiesFound.
  ///
  /// In en, this message translates to:
  /// **'No activities found'**
  String get noActivitiesFound;

  /// No description provided for @noActivitiesDescription.
  ///
  /// In en, this message translates to:
  /// **'Recent registrations, payments, and lesson updates will appear here.'**
  String get noActivitiesDescription;

  /// No description provided for @failedToLoadActivities.
  ///
  /// In en, this message translates to:
  /// **'Failed to load activities'**
  String get failedToLoadActivities;

  /// No description provided for @accessDeniedAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'Access denied. Admin privileges required.'**
  String get accessDeniedAdminOnly;

  /// No description provided for @classLabel.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get classLabel;

  /// No description provided for @superAdmin.
  ///
  /// In en, this message translates to:
  /// **'Super Admin'**
  String get superAdmin;

  /// No description provided for @superAdminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Super Admin Dashboard'**
  String get superAdminDashboard;

  /// No description provided for @superAdminPlaceholderMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the Super Admin Portal. Multi-institution management features are coming soon.'**
  String get superAdminPlaceholderMessage;

  /// No description provided for @manageInstitutions.
  ///
  /// In en, this message translates to:
  /// **'Manage Institutions'**
  String get manageInstitutions;

  /// No description provided for @institutionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Institutions'**
  String get institutionsTitle;

  /// No description provided for @searchInstitutions.
  ///
  /// In en, this message translates to:
  /// **'Search institutions by name or code...'**
  String get searchInstitutions;

  /// No description provided for @noInstitutionsFound.
  ///
  /// In en, this message translates to:
  /// **'No institutions found'**
  String get noInstitutionsFound;

  /// No description provided for @noInstitutionsDescription.
  ///
  /// In en, this message translates to:
  /// **'Try searching with a different keyword.'**
  String get noInstitutionsDescription;

  /// No description provided for @noInstitutionsYet.
  ///
  /// In en, this message translates to:
  /// **'No institutions registered yet.'**
  String get noInstitutionsYet;

  /// No description provided for @institutionCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get institutionCode;

  /// No description provided for @accessDeniedSuperAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'Access restricted. Super Admin privileges required.'**
  String get accessDeniedSuperAdminOnly;

  /// No description provided for @failedToLoadInstitutions.
  ///
  /// In en, this message translates to:
  /// **'Failed to load institutions'**
  String get failedToLoadInstitutions;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear Search'**
  String get clearSearch;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @addInstitution.
  ///
  /// In en, this message translates to:
  /// **'Add Institution'**
  String get addInstitution;

  /// No description provided for @institutionName.
  ///
  /// In en, this message translates to:
  /// **'Institution Name'**
  String get institutionName;

  /// No description provided for @institutionNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Institution name is required'**
  String get institutionNameRequired;

  /// No description provided for @institutionCodeOptional.
  ///
  /// In en, this message translates to:
  /// **'Institution Code (Optional)'**
  String get institutionCodeOptional;

  /// No description provided for @contactEmail.
  ///
  /// In en, this message translates to:
  /// **'Contact Email'**
  String get contactEmail;

  /// No description provided for @contactEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Contact email is required'**
  String get contactEmailRequired;

  /// No description provided for @phoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone Number (Optional)'**
  String get phoneOptional;

  /// No description provided for @institutionCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Institution added successfully!'**
  String get institutionCreatedSuccess;

  /// No description provided for @failedToCreateInstitution.
  ///
  /// In en, this message translates to:
  /// **'Failed to add institution'**
  String get failedToCreateInstitution;

  /// No description provided for @saveInstitution.
  ///
  /// In en, this message translates to:
  /// **'Save Institution'**
  String get saveInstitution;

  /// No description provided for @createAdmin.
  ///
  /// In en, this message translates to:
  /// **'Create Admin'**
  String get createAdmin;

  /// No description provided for @createInstitutionAdmin.
  ///
  /// In en, this message translates to:
  /// **'Create Institution Admin'**
  String get createInstitutionAdmin;

  /// No description provided for @adminName.
  ///
  /// In en, this message translates to:
  /// **'Admin Name'**
  String get adminName;

  /// No description provided for @adminNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Admin name is required'**
  String get adminNameRequired;

  /// No description provided for @adminEmail.
  ///
  /// In en, this message translates to:
  /// **'Admin Email'**
  String get adminEmail;

  /// No description provided for @adminEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Admin email is required'**
  String get adminEmailRequired;

  /// No description provided for @adminCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Institution admin created successfully!'**
  String get adminCreatedSuccess;

  /// No description provided for @failedToCreateAdmin.
  ///
  /// In en, this message translates to:
  /// **'Failed to create institution admin'**
  String get failedToCreateAdmin;

  /// No description provided for @inactiveInstitutionCannotAddAdmin.
  ///
  /// In en, this message translates to:
  /// **'Cannot create admin for an inactive institution'**
  String get inactiveInstitutionCannotAddAdmin;

  /// No description provided for @institutionAdminDescription.
  ///
  /// In en, this message translates to:
  /// **'Create a dedicated Admin account for this institution. The user will be assigned the \'admin\' role with full tenant access.'**
  String get institutionAdminDescription;

  /// No description provided for @suspend.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get suspend;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @suspendInstitution.
  ///
  /// In en, this message translates to:
  /// **'Suspend Institution'**
  String get suspendInstitution;

  /// No description provided for @activateInstitution.
  ///
  /// In en, this message translates to:
  /// **'Activate Institution'**
  String get activateInstitution;

  /// No description provided for @suspendInstitutionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to suspend this institution? Users belonging to it will immediately lose access to tenant data.'**
  String get suspendInstitutionConfirm;

  /// No description provided for @activateInstitutionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to activate this institution?'**
  String get activateInstitutionConfirm;

  /// No description provided for @institutionSuspendedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Institution suspended successfully.'**
  String get institutionSuspendedSuccess;

  /// No description provided for @institutionActivatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Institution activated successfully.'**
  String get institutionActivatedSuccess;

  /// No description provided for @failedToUpdateInstitutionStatus.
  ///
  /// In en, this message translates to:
  /// **'Failed to update institution status.'**
  String get failedToUpdateInstitutionStatus;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending Approval'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApproved;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @approveInstitution.
  ///
  /// In en, this message translates to:
  /// **'Approve Institution'**
  String get approveInstitution;

  /// No description provided for @rejectInstitution.
  ///
  /// In en, this message translates to:
  /// **'Reject Institution'**
  String get rejectInstitution;

  /// No description provided for @approveInstitutionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to approve this institution? It will immediately gain access to tenant features.'**
  String get approveInstitutionConfirm;

  /// No description provided for @rejectInstitutionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reject this institution? Its users will not be able to access the system.'**
  String get rejectInstitutionConfirm;

  /// No description provided for @institutionApprovedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Institution approved successfully.'**
  String get institutionApprovedSuccess;

  /// No description provided for @institutionRejectedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Institution rejected successfully.'**
  String get institutionRejectedSuccess;

  /// No description provided for @pendingInstitutions.
  ///
  /// In en, this message translates to:
  /// **'Pending Institutions'**
  String get pendingInstitutions;

  /// No description provided for @pendingSync.
  ///
  /// In en, this message translates to:
  /// **'Pending Sync'**
  String get pendingSync;

  /// No description provided for @synced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get synced;

  /// No description provided for @syncError.
  ///
  /// In en, this message translates to:
  /// **'Sync Error'**
  String get syncError;

  /// No description provided for @syncRejected.
  ///
  /// In en, this message translates to:
  /// **'Synchronization rejected by server.'**
  String get syncRejected;

  /// No description provided for @noOfflineDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No offline data available'**
  String get noOfflineDataAvailable;

  /// No description provided for @registerYourInstitution.
  ///
  /// In en, this message translates to:
  /// **'Register Your Institution'**
  String get registerYourInstitution;

  /// No description provided for @registerInstitutionTitle.
  ///
  /// In en, this message translates to:
  /// **'Register Your Institution'**
  String get registerInstitutionTitle;

  /// No description provided for @registerInstitutionDescription.
  ///
  /// In en, this message translates to:
  /// **'Submit a registration request for your madrasa or school. Once reviewed and approved by Super Admin, you will be contacted to complete setup.'**
  String get registerInstitutionDescription;

  /// No description provided for @contactPerson.
  ///
  /// In en, this message translates to:
  /// **'Contact Person'**
  String get contactPerson;

  /// No description provided for @contactPersonRequired.
  ///
  /// In en, this message translates to:
  /// **'Contact person is required'**
  String get contactPersonRequired;

  /// No description provided for @addressRequired.
  ///
  /// In en, this message translates to:
  /// **'Physical address is required'**
  String get addressRequired;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get phoneRequired;

  /// No description provided for @institutionType.
  ///
  /// In en, this message translates to:
  /// **'Institution Type'**
  String get institutionType;

  /// No description provided for @madrasa.
  ///
  /// In en, this message translates to:
  /// **'Madrasa'**
  String get madrasa;

  /// No description provided for @school.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get school;

  /// No description provided for @submitRegistrationRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit Request'**
  String get submitRegistrationRequest;

  /// No description provided for @submittingRequest.
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get submittingRequest;

  /// No description provided for @requestSubmittedSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Submitted'**
  String get requestSubmittedSuccessTitle;

  /// No description provided for @requestSubmittedSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Your registration request has been submitted successfully. Our team will review your application and contact you soon.'**
  String get requestSubmittedSuccessMessage;

  /// No description provided for @requestSubmissionFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit request. Please try again.'**
  String get requestSubmissionFailed;

  /// No description provided for @institutionRequests.
  ///
  /// In en, this message translates to:
  /// **'Registration Requests'**
  String get institutionRequests;

  /// No description provided for @allRequests.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allRequests;

  /// No description provided for @pendingRequests.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingRequests;

  /// No description provided for @approvedRequests.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approvedRequests;

  /// No description provided for @rejectedRequests.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejectedRequests;

  /// No description provided for @noRequestsFound.
  ///
  /// In en, this message translates to:
  /// **'No registration requests found'**
  String get noRequestsFound;

  /// No description provided for @noRequestsDescription.
  ///
  /// In en, this message translates to:
  /// **'Registration requests submitted by institutions will appear here.'**
  String get noRequestsDescription;

  /// No description provided for @approveRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve Registration Request'**
  String get approveRequestTitle;

  /// No description provided for @approveRequestConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to approve this request? An active institution record will be created immediately.'**
  String get approveRequestConfirm;

  /// No description provided for @rejectRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject Registration Request'**
  String get rejectRequestTitle;

  /// No description provided for @rejectRequestConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reject this request?'**
  String get rejectRequestConfirm;

  /// No description provided for @rejectionReasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Rejection Reason (Optional)'**
  String get rejectionReasonOptional;

  /// No description provided for @requestApprovedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Request approved and institution created successfully.'**
  String get requestApprovedSuccess;

  /// No description provided for @requestRejectedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Request rejected successfully.'**
  String get requestRejectedSuccess;

  /// No description provided for @failedToApproveRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to approve request.'**
  String get failedToApproveRequest;

  /// No description provided for @failedToRejectRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to reject request.'**
  String get failedToRejectRequest;

  /// No description provided for @alreadyApproved.
  ///
  /// In en, this message translates to:
  /// **'This request has already been approved.'**
  String get alreadyApproved;

  /// No description provided for @requestDetails.
  ///
  /// In en, this message translates to:
  /// **'Request Details'**
  String get requestDetails;

  /// No description provided for @submittedOn.
  ///
  /// In en, this message translates to:
  /// **'Submitted on'**
  String get submittedOn;

  /// No description provided for @dontHaveInstitutionAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an institution account?'**
  String get dontHaveInstitutionAccount;

  /// No description provided for @registrationSubmittedWaitApproval.
  ///
  /// In en, this message translates to:
  /// **'Registration submitted. Please wait for approval.'**
  String get registrationSubmittedWaitApproval;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @accessDenied.
  ///
  /// In en, this message translates to:
  /// **'Access Denied'**
  String get accessDenied;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @classReports.
  ///
  /// In en, this message translates to:
  /// **'Class Reports'**
  String get classReports;

  /// No description provided for @totalExpected.
  ///
  /// In en, this message translates to:
  /// **'Total Expected'**
  String get totalExpected;

  /// No description provided for @totalCollected.
  ///
  /// In en, this message translates to:
  /// **'Total Collected'**
  String get totalCollected;

  /// No description provided for @totalOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Total Outstanding'**
  String get totalOutstanding;

  /// No description provided for @collectionRate.
  ///
  /// In en, this message translates to:
  /// **'Collection Rate'**
  String get collectionRate;

  /// No description provided for @allTime.
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get allTime;

  /// No description provided for @filterByMonth.
  ///
  /// In en, this message translates to:
  /// **'Filter by Month'**
  String get filterByMonth;

  /// No description provided for @editPayment.
  ///
  /// In en, this message translates to:
  /// **'Edit Payment'**
  String get editPayment;

  /// No description provided for @deletePayment.
  ///
  /// In en, this message translates to:
  /// **'Delete Payment'**
  String get deletePayment;

  /// No description provided for @deletePaymentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this payment?'**
  String get deletePaymentConfirm;

  /// No description provided for @paymentUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment updated successfully'**
  String get paymentUpdatedSuccess;

  /// No description provided for @paymentDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment deleted successfully'**
  String get paymentDeletedSuccess;

  /// No description provided for @allClasses.
  ///
  /// In en, this message translates to:
  /// **'All Classes'**
  String get allClasses;

  /// No description provided for @academicCalendar.
  ///
  /// In en, this message translates to:
  /// **'Academic Calendar'**
  String get academicCalendar;

  /// No description provided for @academicCalendarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure weekly off-days and vacations'**
  String get academicCalendarSubtitle;

  /// No description provided for @weeklyOffDays.
  ///
  /// In en, this message translates to:
  /// **'Weekly Off-Days'**
  String get weeklyOffDays;

  /// No description provided for @weeklyOffDaysSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select days when the institution is closed'**
  String get weeklyOffDaysSubtitle;

  /// No description provided for @holidaysAndVacations.
  ///
  /// In en, this message translates to:
  /// **'Holidays & Vacations'**
  String get holidaysAndVacations;

  /// No description provided for @addHoliday.
  ///
  /// In en, this message translates to:
  /// **'Add Holiday / Vacation'**
  String get addHoliday;

  /// No description provided for @editHoliday.
  ///
  /// In en, this message translates to:
  /// **'Edit Holiday / Vacation'**
  String get editHoliday;

  /// No description provided for @deleteHoliday.
  ///
  /// In en, this message translates to:
  /// **'Delete Holiday'**
  String get deleteHoliday;

  /// No description provided for @holidayTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get holidayTitle;

  /// No description provided for @holidayTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Eid ul-Fitr, Summer Vacation'**
  String get holidayTitleHint;

  /// No description provided for @singleDay.
  ///
  /// In en, this message translates to:
  /// **'Single Day'**
  String get singleDay;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get dateRange;

  /// No description provided for @noHolidaysConfigured.
  ///
  /// In en, this message translates to:
  /// **'No holidays or vacations configured yet'**
  String get noHolidaysConfigured;

  /// No description provided for @deleteHolidayConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this holiday?'**
  String get deleteHolidayConfirmation;

  /// No description provided for @calendarSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Academic calendar updated successfully'**
  String get calendarSavedSuccess;

  /// No description provided for @readOnlyCalendarNotice.
  ///
  /// In en, this message translates to:
  /// **'This calendar is managed by institution administration (View Only)'**
  String get readOnlyCalendarNotice;

  /// No description provided for @workingDay.
  ///
  /// In en, this message translates to:
  /// **'Working Day'**
  String get workingDay;

  /// No description provided for @holiday.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get holiday;

  /// No description provided for @offDay.
  ///
  /// In en, this message translates to:
  /// **'Off-Day'**
  String get offDay;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @recordingCompleteness.
  ///
  /// In en, this message translates to:
  /// **'Recording Completeness'**
  String get recordingCompleteness;

  /// No description provided for @recordingCompletenessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recorded working sessions ratio'**
  String get recordingCompletenessSubtitle;

  /// No description provided for @workingDays.
  ///
  /// In en, this message translates to:
  /// **'Working Days'**
  String get workingDays;

  /// No description provided for @notMarked.
  ///
  /// In en, this message translates to:
  /// **'Not Marked'**
  String get notMarked;

  /// No description provided for @nonWorkingDay.
  ///
  /// In en, this message translates to:
  /// **'Non-Working Day'**
  String get nonWorkingDay;

  /// No description provided for @weeklyOffDayNotice.
  ///
  /// In en, this message translates to:
  /// **'This day is a scheduled weekly off-day.'**
  String get weeklyOffDayNotice;

  /// No description provided for @holidayNotice.
  ///
  /// In en, this message translates to:
  /// **'Holiday: {title}'**
  String holidayNotice(String title);

  /// No description provided for @noWorkingDaysInRange.
  ///
  /// In en, this message translates to:
  /// **'No working days in the selected date range.'**
  String get noWorkingDaysInRange;

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous Day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next Day'**
  String get nextDay;

  /// No description provided for @notApplicable.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notApplicable;

  /// No description provided for @futureDateAttendanceBlocked.
  ///
  /// In en, this message translates to:
  /// **'Attendance cannot be marked for future dates.'**
  String get futureDateAttendanceBlocked;

  /// No description provided for @holidayAttendanceBlocked.
  ///
  /// In en, this message translates to:
  /// **'Attendance cannot be marked during holidays and vacations.'**
  String get holidayAttendanceBlocked;

  /// No description provided for @weeklyOffDayAttendanceBlocked.
  ///
  /// In en, this message translates to:
  /// **'Attendance cannot be marked on weekly off-days.'**
  String get weeklyOffDayAttendanceBlocked;

  /// No description provided for @calendarNotLoadedNotice.
  ///
  /// In en, this message translates to:
  /// **'Academic calendar is not resolved yet. Attendance cannot be saved.'**
  String get calendarNotLoadedNotice;

  /// No description provided for @attendanceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Attendance Unavailable'**
  String get attendanceUnavailable;

  /// No description provided for @presenceCoverage.
  ///
  /// In en, this message translates to:
  /// **'Presence Coverage'**
  String get presenceCoverage;

  /// No description provided for @confirmLogout.
  ///
  /// In en, this message translates to:
  /// **'Confirm Logout'**
  String get confirmLogout;

  /// No description provided for @logoutConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logoutConfirmationMessage;

  /// No description provided for @overpaymentNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Payment exceeds remaining fee of {remaining}.'**
  String overpaymentNotAllowed(String remaining);

  /// No description provided for @noRemainingFeeDue.
  ///
  /// In en, this message translates to:
  /// **'No remaining fee due for this month.'**
  String get noRemainingFeeDue;

  /// No description provided for @allTimePaid.
  ///
  /// In en, this message translates to:
  /// **'All-Time Paid'**
  String get allTimePaid;

  /// No description provided for @feeOverrides.
  ///
  /// In en, this message translates to:
  /// **'Fee Overrides'**
  String get feeOverrides;

  /// No description provided for @addFeeOverride.
  ///
  /// In en, this message translates to:
  /// **'Add Override'**
  String get addFeeOverride;

  /// No description provided for @editFeeOverride.
  ///
  /// In en, this message translates to:
  /// **'Edit Override'**
  String get editFeeOverride;

  /// No description provided for @feeCategory.
  ///
  /// In en, this message translates to:
  /// **'Fee Category'**
  String get feeCategory;

  /// No description provided for @selectFeeCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Fee Category'**
  String get selectFeeCategory;

  /// No description provided for @noFeeCategoriesFound.
  ///
  /// In en, this message translates to:
  /// **'No fee categories configured yet.'**
  String get noFeeCategoriesFound;

  /// No description provided for @noFeeOverridesYet.
  ///
  /// In en, this message translates to:
  /// **'No category overrides set for this student.'**
  String get noFeeOverridesYet;

  /// No description provided for @customAmountOptional.
  ///
  /// In en, this message translates to:
  /// **'Custom Amount (optional)'**
  String get customAmountOptional;

  /// No description provided for @discountAmount.
  ///
  /// In en, this message translates to:
  /// **'Discount Amount'**
  String get discountAmount;

  /// No description provided for @fullFeeExemption.
  ///
  /// In en, this message translates to:
  /// **'Full Fee Exemption (Fee = 0)'**
  String get fullFeeExemption;

  /// No description provided for @overrideSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Fee override saved successfully'**
  String get overrideSavedSuccess;

  /// No description provided for @overrideUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Fee override updated'**
  String get overrideUpdatedSuccess;

  /// No description provided for @invalidOverrideInput.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid non-negative amount.'**
  String get invalidOverrideInput;

  /// No description provided for @manageFeeCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage Fee Categories'**
  String get manageFeeCategories;

  /// No description provided for @addFeeCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addFeeCategory;

  /// No description provided for @editFeeCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get editFeeCategory;

  /// No description provided for @categoryNameEn.
  ///
  /// In en, this message translates to:
  /// **'Name (English)'**
  String get categoryNameEn;

  /// No description provided for @categoryNameUr.
  ///
  /// In en, this message translates to:
  /// **'Name (Urdu)'**
  String get categoryNameUr;

  /// No description provided for @categoryNameAr.
  ///
  /// In en, this message translates to:
  /// **'Name (Arabic)'**
  String get categoryNameAr;

  /// No description provided for @recurringMonthly.
  ///
  /// In en, this message translates to:
  /// **'Recurring Monthly'**
  String get recurringMonthly;

  /// No description provided for @oneTimeFee.
  ///
  /// In en, this message translates to:
  /// **'One-Time'**
  String get oneTimeFee;

  /// No description provided for @categorySuggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get categorySuggestions;

  /// No description provided for @categorySavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Fee category saved successfully'**
  String get categorySavedSuccess;

  /// No description provided for @categoryUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Fee category updated'**
  String get categoryUpdatedSuccess;

  /// No description provided for @categoryNameRequired.
  ///
  /// In en, this message translates to:
  /// **'English category name is required'**
  String get categoryNameRequired;

  /// No description provided for @customCategory.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customCategory;

  /// No description provided for @manageClassFeeStructures.
  ///
  /// In en, this message translates to:
  /// **'Manage Class Fee Structures'**
  String get manageClassFeeStructures;

  /// No description provided for @feeStructureSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Class fee structure saved successfully'**
  String get feeStructureSavedSuccess;

  /// No description provided for @feeStructureUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Class fee structure updated'**
  String get feeStructureUpdatedSuccess;

  /// No description provided for @amountRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid non-negative amount'**
  String get amountRequired;

  /// No description provided for @unclassifiedLegacyPaymentsNotice.
  ///
  /// In en, this message translates to:
  /// **'{count} unclassified legacy payment(s) ({amount}) — Review'**
  String unclassifiedLegacyPaymentsNotice(int count, String amount);

  /// No description provided for @studentAttendanceReport.
  ///
  /// In en, this message translates to:
  /// **'Student Attendance Report'**
  String get studentAttendanceReport;

  /// No description provided for @reportingPeriod.
  ///
  /// In en, this message translates to:
  /// **'Reporting Period'**
  String get reportingPeriod;

  /// No description provided for @reportPeriodRange.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String reportPeriodRange(String start, String end);

  /// No description provided for @dailyAttendanceRecords.
  ///
  /// In en, this message translates to:
  /// **'Daily Attendance Records'**
  String get dailyAttendanceRecords;

  /// No description provided for @reportDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get reportDate;

  /// No description provided for @reportDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get reportDay;

  /// No description provided for @reportGeneratedOn.
  ///
  /// In en, this message translates to:
  /// **'Generated on {date}'**
  String reportGeneratedOn(String date);

  /// No description provided for @reportPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String reportPageOf(int current, int total);

  /// No description provided for @changePeriod.
  ///
  /// In en, this message translates to:
  /// **'Change Period'**
  String get changePeriod;

  /// No description provided for @shareReport.
  ///
  /// In en, this message translates to:
  /// **'Share Report'**
  String get shareReport;

  /// No description provided for @noAttendanceInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No working days or attendance records in this period.'**
  String get noAttendanceInPeriod;

  /// No description provided for @attendanceReportLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the attendance report. Please check your connection and try again.'**
  String get attendanceReportLoadError;

  /// No description provided for @institutionDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Institution details could not be loaded.'**
  String get institutionDetailsUnavailable;

  /// No description provided for @studentHasNoClassForReport.
  ///
  /// In en, this message translates to:
  /// **'This student is not assigned to a class, so an attendance report cannot be generated.'**
  String get studentHasNoClassForReport;

  /// No description provided for @pdfGenerationError.
  ///
  /// In en, this message translates to:
  /// **'Could not create the PDF report.'**
  String get pdfGenerationError;

  /// No description provided for @reportShareError.
  ///
  /// In en, this message translates to:
  /// **'Could not share the report.'**
  String get reportShareError;

  /// No description provided for @studentBookProgressReport.
  ///
  /// In en, this message translates to:
  /// **'Book Progress Report'**
  String get studentBookProgressReport;

  /// No description provided for @reportAsOf.
  ///
  /// In en, this message translates to:
  /// **'As of'**
  String get reportAsOf;

  /// No description provided for @progressSnapshotNote.
  ///
  /// In en, this message translates to:
  /// **'Shows current progress as recorded at the time above; this is not a reporting period.'**
  String get progressSnapshotNote;

  /// No description provided for @reportTeacherBooksOnly.
  ///
  /// In en, this message translates to:
  /// **'Includes only the books assigned to you in this class.'**
  String get reportTeacherBooksOnly;

  /// No description provided for @reportBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get reportBook;

  /// No description provided for @reportProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get reportProgress;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last Updated'**
  String get lastUpdated;

  /// No description provided for @bookProgressReportLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load book progress. Please check your connection and try again.'**
  String get bookProgressReportLoadError;

  /// No description provided for @studentHasNoClassForProgressReport.
  ///
  /// In en, this message translates to:
  /// **'This student is not assigned to a class, so a progress report cannot be generated.'**
  String get studentHasNoClassForProgressReport;

  /// No description provided for @noAssignedBooksForStudentClass.
  ///
  /// In en, this message translates to:
  /// **'You are not assigned any books in this student\'s class.'**
  String get noAssignedBooksForStudentClass;

  /// No description provided for @studentFeeReport.
  ///
  /// In en, this message translates to:
  /// **'Fee Report'**
  String get studentFeeReport;

  /// No description provided for @reportBillingMonth.
  ///
  /// In en, this message translates to:
  /// **'Billing Month'**
  String get reportBillingMonth;

  /// No description provided for @feeReportScopeNote.
  ///
  /// In en, this message translates to:
  /// **'Monthly fees count payments recorded for the billing month. One-time fees and all-time paid count all payments in the current class.'**
  String get feeReportScopeNote;

  /// No description provided for @reportFeeType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get reportFeeType;

  /// No description provided for @reportClassFee.
  ///
  /// In en, this message translates to:
  /// **'Class Fee'**
  String get reportClassFee;

  /// No description provided for @reportPayableFee.
  ///
  /// In en, this message translates to:
  /// **'Payable'**
  String get reportPayableFee;

  /// No description provided for @monthlyTuition.
  ///
  /// In en, this message translates to:
  /// **'Monthly Tuition'**
  String get monthlyTuition;

  /// No description provided for @feeReportNoFeeSetup.
  ///
  /// In en, this message translates to:
  /// **'No fee is set up for this student\'s class.'**
  String get feeReportNoFeeSetup;

  /// No description provided for @noPaymentsInBillingMonth.
  ///
  /// In en, this message translates to:
  /// **'No payments recorded for this billing month.'**
  String get noPaymentsInBillingMonth;

  /// No description provided for @reportUnclassifiedPaymentsNote.
  ///
  /// In en, this message translates to:
  /// **'{count} payment(s) this month ({amount}) have no fee category and are counted toward the monthly fee.'**
  String reportUnclassifiedPaymentsNote(int count, String amount);

  /// No description provided for @studentHasNoClassForFeeReport.
  ///
  /// In en, this message translates to:
  /// **'This student is not assigned to a class, so a fee report cannot be generated.'**
  String get studentHasNoClassForFeeReport;

  /// No description provided for @feeReportLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load fee records. Please check your connection and try again.'**
  String get feeReportLoadError;

  /// No description provided for @attendancePdf.
  ///
  /// In en, this message translates to:
  /// **'Attendance PDF'**
  String get attendancePdf;

  /// No description provided for @bookProgressPdf.
  ///
  /// In en, this message translates to:
  /// **'Book Progress PDF'**
  String get bookProgressPdf;

  /// No description provided for @feePdf.
  ///
  /// In en, this message translates to:
  /// **'Fee PDF'**
  String get feePdf;

  /// No description provided for @deactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivate;

  /// No description provided for @reactivate.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get reactivate;

  /// No description provided for @deletePermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deletePermanently;

  /// No description provided for @deactivateTeacherTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate Teacher'**
  String get deactivateTeacherTitle;

  /// No description provided for @deactivateTeacherConfirmation.
  ///
  /// In en, this message translates to:
  /// **'{name} will be signed out and lose access to all classes. Their attendance, marks and progress records are kept, and you can reactivate the account later.'**
  String deactivateTeacherConfirmation(String name);

  /// No description provided for @teacherDeactivatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Teacher deactivated'**
  String get teacherDeactivatedSuccess;

  /// No description provided for @deactivateStudentTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate Student'**
  String get deactivateStudentTitle;

  /// No description provided for @deactivateStudentConfirmation.
  ///
  /// In en, this message translates to:
  /// **'{name} will be signed out and can no longer use the app. Attendance, marks and fee records are kept, and you can reactivate the account later.'**
  String deactivateStudentConfirmation(String name);

  /// No description provided for @studentDeactivatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Student deactivated'**
  String get studentDeactivatedSuccess;

  /// No description provided for @reactivateAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Reactivate Account'**
  String get reactivateAccountTitle;

  /// No description provided for @reactivateAccountConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Reactivate {name}? They will be able to sign in again.'**
  String reactivateAccountConfirmation(String name);

  /// No description provided for @accountReactivatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account reactivated'**
  String get accountReactivatedSuccess;

  /// No description provided for @permanentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Permanently'**
  String get permanentDeleteTitle;

  /// No description provided for @permanentDeleteWarning.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes {name}\'s profile and login. It cannot be undone. Accounts with attendance, marks, fee or progress records cannot be deleted; keep them deactivated instead.'**
  String permanentDeleteWarning(String name);

  /// No description provided for @typeNameToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Type \"{name}\" to confirm'**
  String typeNameToConfirm(String name);

  /// No description provided for @accountPermanentlyDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account permanently deleted'**
  String get accountPermanentlyDeletedSuccess;

  /// No description provided for @accountHasHistoryError.
  ///
  /// In en, this message translates to:
  /// **'This account has attendance, marks, fee or progress records and cannot be permanently deleted. Keep it deactivated.'**
  String get accountHasHistoryError;

  /// No description provided for @accountMustBeDeactivatedError.
  ///
  /// In en, this message translates to:
  /// **'Deactivate the account before deleting it permanently.'**
  String get accountMustBeDeactivatedError;

  /// No description provided for @accountNotFoundError.
  ///
  /// In en, this message translates to:
  /// **'Account not found in your institution.'**
  String get accountNotFoundError;

  /// No description provided for @accountActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the account. Check your connection and try again.'**
  String get accountActionFailed;

  /// No description provided for @deleteMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteMyAccount;

  /// No description provided for @deleteMyAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open the account deletion request page in your browser'**
  String get deleteMyAccountSubtitle;

  /// No description provided for @deleteAccountPageOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the account deletion page. Visit muhammadzahidullah.github.io/madrasa_sofa/delete-account in your browser.'**
  String get deleteAccountPageOpenFailed;

  /// No description provided for @deleteAccountDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountDialogTitle;

  /// No description provided for @deleteAccountDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in will be turned off immediately and you will be signed out. Your institution\'s admin will complete the deletion, or it will be completed automatically within 30 days.\n\nDeleted: your login, your user profile and your personal details (name, father\'s name, phone, address and email).\n\nKept by your institution for its records for up to 5 years, without your name: attendance, marks, fee and lesson-progress records.'**
  String get deleteAccountDialogMessage;

  /// No description provided for @deleteAccountConfirmCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I understand that this cannot be undone'**
  String get deleteAccountConfirmCheckbox;

  /// No description provided for @requestDeletion.
  ///
  /// In en, this message translates to:
  /// **'Request deletion'**
  String get requestDeletion;

  /// No description provided for @deletionRequestedTitle.
  ///
  /// In en, this message translates to:
  /// **'Deletion requested'**
  String get deletionRequestedTitle;

  /// No description provided for @deletionRequestedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account deletion request has been received and your sign-in has been turned off. You will now be signed out.'**
  String get deletionRequestedMessage;

  /// No description provided for @lastAdminDeletionError.
  ///
  /// In en, this message translates to:
  /// **'You are the only active admin of this institution. Add another admin first, or contact support.'**
  String get lastAdminDeletionError;

  /// No description provided for @deletionRequestedReactivateError.
  ///
  /// In en, this message translates to:
  /// **'This user has requested account deletion, so the account cannot be reactivated.'**
  String get deletionRequestedReactivateError;

  /// No description provided for @accountDeletedError.
  ///
  /// In en, this message translates to:
  /// **'This account has been deleted and cannot be reactivated.'**
  String get accountDeletedError;

  /// No description provided for @adminRequestNeedsSuperAdminError.
  ///
  /// In en, this message translates to:
  /// **'Deletion requests from admin accounts are handled by the super admin.'**
  String get adminRequestNeedsSuperAdminError;

  /// No description provided for @requestNotPendingError.
  ///
  /// In en, this message translates to:
  /// **'This request has already been completed.'**
  String get requestNotPendingError;

  /// No description provided for @accountDeletionRequests.
  ///
  /// In en, this message translates to:
  /// **'Account Deletion Requests'**
  String get accountDeletionRequests;

  /// No description provided for @accountDeletionRequestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review and complete users\' deletion requests'**
  String get accountDeletionRequestsSubtitle;

  /// No description provided for @noPendingDeletionRequests.
  ///
  /// In en, this message translates to:
  /// **'No pending deletion requests'**
  String get noPendingDeletionRequests;

  /// No description provided for @deletionRequestedOn.
  ///
  /// In en, this message translates to:
  /// **'Requested: {date}'**
  String deletionRequestedOn(String date);

  /// No description provided for @deletionDueOn.
  ///
  /// In en, this message translates to:
  /// **'Automatic deletion: {date}'**
  String deletionDueOn(String date);

  /// No description provided for @completeDeletion.
  ///
  /// In en, this message translates to:
  /// **'Delete now'**
  String get completeDeletion;

  /// No description provided for @completeDeletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this account now?'**
  String get completeDeletionTitle;

  /// No description provided for @completeDeletionMessage.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s login and personal details will be deleted. Attendance, marks and fee records are kept without the name. This cannot be undone.'**
  String completeDeletionMessage(String name);

  /// No description provided for @accountDeletionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get accountDeletionCompleted;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
