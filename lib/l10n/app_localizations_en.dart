// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Suffah Education';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get students => 'Students';

  @override
  String get teachers => 'Teachers';

  @override
  String get classes => 'Classes';

  @override
  String get attendance => 'Attendance';

  @override
  String get results => 'Results';

  @override
  String get books => 'Books';

  @override
  String get fees => 'Fees';

  @override
  String get english => 'English';

  @override
  String get urdu => 'Urdu';

  @override
  String get arabic => 'Arabic';

  @override
  String get welcome => 'Welcome';

  @override
  String get signIn => 'Sign In';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get enterEmail => 'Enter email';

  @override
  String get enterPassword => 'Enter password';

  @override
  String get invalidEmail => 'Invalid email';

  @override
  String get invalidCredentials => 'Invalid credentials';

  @override
  String get loginFailed => 'Login failed';

  @override
  String get logout => 'Logout';

  @override
  String get loading => 'Loading';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get admin => 'Admin';

  @override
  String get teacher => 'Teacher';

  @override
  String get student => 'Student';

  @override
  String get accountDisabled => 'Account disabled';

  @override
  String get accountNotConfigured =>
      'Account profile not configured. Contact the administrator.';

  @override
  String get institutionNotAssigned =>
      'No institution assigned to this account. Contact the administrator.';

  @override
  String get unknownRole => 'Unknown role';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get bookProgress => 'Book Progress';

  @override
  String get studentHistory => 'Student History';

  @override
  String get myStudents => 'My Students';

  @override
  String get myClasses => 'My Classes';

  @override
  String get takeAttendance => 'Take Attendance';

  @override
  String get enterMarks => 'Enter Marks';

  @override
  String get myAttendance => 'My Attendance';

  @override
  String get myResults => 'My Results';

  @override
  String get myProgress => 'My Progress';

  @override
  String get myHistory => 'My History';

  @override
  String get manageTeachers => 'Manage Teachers';

  @override
  String get manageStudents => 'Manage Students';

  @override
  String get manageClasses => 'Manage Classes';

  @override
  String get profileFetchFailed =>
      'Unable to load your account profile. Please try again or contact the administrator.';

  @override
  String get overviewSubtitle => 'Here\'s today\'s madrasa overview';

  @override
  String assalamuAlaikum(String name) {
    return 'Assalamu Alaikum, $name';
  }

  @override
  String get totalEnrolled => 'Total enrolled';

  @override
  String get activeTeachers => 'Active teachers';

  @override
  String get totalClassesSubtitle => 'Total classes';

  @override
  String get todaysAttendance => 'Today\'s attendance';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get viewAll => 'View All';

  @override
  String get addStudent => 'Add Student';

  @override
  String get addTeacher => 'Add Teacher';

  @override
  String get registerNewStudent => 'Register a new student';

  @override
  String get registerNewTeacher => 'Register a new teacher';

  @override
  String get management => 'Management';

  @override
  String get viewManageStudents => 'View and manage all students';

  @override
  String get viewManageTeachers => 'View and manage all teachers';

  @override
  String get manageClassesSections => 'Manage classes and sections';

  @override
  String get viewManageAttendance => 'View and manage attendance';

  @override
  String get manageExamResults => 'Manage exam results';

  @override
  String get trackBookProgress => 'Track book and lesson progress';

  @override
  String get manageFeeRecords => 'Manage fee records';

  @override
  String get homeNav => 'Home';

  @override
  String get notificationsNav => 'Notifications';

  @override
  String get profileNav => 'Profile';

  @override
  String get searchStudents => 'Search by name, father name, roll...';

  @override
  String get noStudentsFound => 'No students found';

  @override
  String get noStudentsYet => 'No students added yet';

  @override
  String get errorLoadingStudents => 'Failed to load students';

  @override
  String get retry => 'Retry';

  @override
  String get rollNumber => 'Roll Number';

  @override
  String get rollNumberPrefix => 'Roll #';

  @override
  String get fatherName => 'Father Name';

  @override
  String get classId => 'Class ID';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get phone => 'Phone';

  @override
  String get address => 'Address';

  @override
  String get addNewStudent => 'Add New Student';

  @override
  String get editStudent => 'Edit Student';

  @override
  String get studentName => 'Student Name';

  @override
  String get enterStudentName => 'Enter student name';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get enterFatherName => 'Enter father\'s name';

  @override
  String get fatherNameRequired => 'Father\'s name is required';

  @override
  String get enterRollNumber => 'Enter roll number';

  @override
  String get rollNumberRequired => 'Roll number is required';

  @override
  String get enterClassId => 'Enter class ID';

  @override
  String get classIdRequired => 'Class ID is required';

  @override
  String get enterPhone => 'Enter phone (optional)';

  @override
  String get enterAddress => 'Enter address (optional)';

  @override
  String get status => 'Status';

  @override
  String get saveStudent => 'Save Student';

  @override
  String get updateStudent => 'Update Student';

  @override
  String get studentAddedSuccess => 'Student added successfully';

  @override
  String get studentUpdatedSuccess => 'Student updated successfully';

  @override
  String get studentDeletedSuccess => 'Student deleted successfully';

  @override
  String get deleteStudentTitle => 'Delete Student';

  @override
  String deleteStudentConfirmation(String name) {
    return 'Are you sure you want to delete $name? This action cannot be undone.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get unassignedStudents => 'Unassigned Students';

  @override
  String unassignedStudentsSubtitle(int count) {
    return '$count students need a class';
  }

  @override
  String get noClassesFound => 'No classes found';

  @override
  String get selectClass => 'Select Class';

  @override
  String get addClass => 'Add Class';

  @override
  String get editClass => 'Edit Class';

  @override
  String get deleteClass => 'Delete Class';

  @override
  String deleteClassConfirmation(String name) {
    return 'Are you sure you want to delete $name? This action cannot be undone.';
  }

  @override
  String get classNameEn => 'Class Name (English)';

  @override
  String get classNameUr => 'Class Name (Urdu)';

  @override
  String get classNameAr => 'Class Name (Arabic)';

  @override
  String get sortOrder => 'Sort Order';

  @override
  String get enterSortOrder => 'Enter sort order';

  @override
  String cannotDeleteClassWithStudents(int count) {
    return 'Cannot delete this class because $count students are enrolled in it. Reassign or remove the students first.';
  }

  @override
  String get classAddedSuccess => 'Class added successfully';

  @override
  String get classUpdatedSuccess => 'Class updated successfully';

  @override
  String get classDeletedSuccess => 'Class deleted successfully';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get invalidNumber => 'Please enter a valid number';

  @override
  String get save => 'Save';

  @override
  String get classRequired => 'Class is required';

  @override
  String get noClassesAvailableCreateFirst =>
      'No active classes available. Please create a class first.';

  @override
  String get searchTeachers => 'Search by name, father name, phone...';

  @override
  String get noTeachersFound => 'No teachers found';

  @override
  String get noTeachersYet => 'No teachers added yet';

  @override
  String get errorLoadingTeachers => 'Failed to load teachers';

  @override
  String get teacherName => 'Teacher Name';

  @override
  String get enterTeacherName => 'Enter teacher name';

  @override
  String get addNewTeacher => 'Add New Teacher';

  @override
  String get editTeacher => 'Edit Teacher';

  @override
  String get saveTeacher => 'Save Teacher';

  @override
  String get updateTeacher => 'Update Teacher';

  @override
  String get teacherAddedSuccess => 'Teacher added successfully';

  @override
  String get teacherUpdatedSuccess => 'Teacher updated successfully';

  @override
  String get teacherDeletedSuccess => 'Teacher deleted successfully';

  @override
  String get deleteTeacherTitle => 'Delete Teacher';

  @override
  String deleteTeacherConfirmation(String name) {
    return 'Are you sure you want to delete $name? This action cannot be undone.';
  }

  @override
  String get qualification => 'Qualification';

  @override
  String get enterQualification => 'Enter qualification (optional)';

  @override
  String get assignedClasses => 'Assigned Classes';

  @override
  String get noClassesAssigned => 'No classes assigned';

  @override
  String get selectAssignedClasses => 'Select classes taught by this teacher';

  @override
  String get subjects => 'Subjects';

  @override
  String get viewManageSubjects => 'View and manage subjects';

  @override
  String get addSubject => 'Add Subject';

  @override
  String get editSubject => 'Edit Subject';

  @override
  String get deleteSubject => 'Delete Subject';

  @override
  String get deleteSubjectTitle => 'Delete Subject';

  @override
  String deleteSubjectConfirmation(String name) {
    return 'Are you sure you want to delete $name? This action cannot be undone.';
  }

  @override
  String get subjectNameEn => 'Subject Name (English)';

  @override
  String get subjectNameUr => 'Subject Name (Urdu)';

  @override
  String get subjectNameAr => 'Subject Name (Arabic)';

  @override
  String get enterSubjectNameEn => 'Enter subject name in English';

  @override
  String get enterSubjectNameUr => 'Enter subject name in Urdu';

  @override
  String get enterSubjectNameAr => 'Enter subject name in Arabic';

  @override
  String get subjectAddedSuccess => 'Subject added successfully';

  @override
  String get subjectUpdatedSuccess => 'Subject updated successfully';

  @override
  String get subjectDeletedSuccess => 'Subject deleted successfully';

  @override
  String get searchSubjects => 'Search subjects...';

  @override
  String get noSubjectsFound => 'No subjects found';

  @override
  String get noSubjectsYet => 'No subjects added yet';

  @override
  String get errorLoadingSubjects => 'Failed to load subjects';

  @override
  String get activeStatus => 'Active Status';

  @override
  String get teachingAssignments => 'Teaching Assignments';

  @override
  String get addAssignment => 'Add Assignment';

  @override
  String get removeAssignment => 'Remove Assignment';

  @override
  String get duplicateAssignmentError =>
      'Duplicate assignment found. Please remove or change.';

  @override
  String get noAssignmentsAdded => 'No teaching assignments added.';

  @override
  String get assignment => 'Assignment';

  @override
  String get teacherNotLinked =>
      'Teacher account is not linked to a profile. Please contact the administrator.';

  @override
  String get teacherProfileNotFound =>
      'Teacher profile not found. Contact administrator.';

  @override
  String get teacherAccountInactive =>
      'Teacher account is inactive. Contact administrator.';

  @override
  String get permissionDenied => 'Access denied. Contact administrator.';

  @override
  String get noClassesAssignedToYou =>
      'No classes have been assigned to you yet.';

  @override
  String get present => 'Present';

  @override
  String get absent => 'Absent';

  @override
  String get leave => 'Leave';

  @override
  String get saveAttendance => 'Save Attendance';

  @override
  String get attendanceSavedSuccess => 'Attendance saved successfully.';

  @override
  String get markAtLeastOneStudent => 'Please mark at least one student.';

  @override
  String attendanceDate(String date) {
    return 'Attendance Date: $date';
  }

  @override
  String get duplicateTeacherWarningTitle => 'Possible Duplicate Teacher';

  @override
  String duplicateTeacherWarningMessage(
    String existingName,
    String existingFatherName,
  ) {
    return 'A teacher with a similar name already exists:\n\nName: $existingName\nFather Name: $existingFatherName\n\nDo you still want to create this teacher?';
  }

  @override
  String get createAnyway => 'Create Anyway';

  @override
  String get accountDetails => 'Account Credentials';

  @override
  String get accountDetailsSubtitle => 'Set login credentials for the teacher';

  @override
  String get emailAlreadyInUse =>
      'This email is already in use by another account.';

  @override
  String get weakPassword =>
      'The password provided is too weak. Please use at least 6 characters.';

  @override
  String get teacherAccountCreatedSuccess =>
      'Teacher account created successfully';

  @override
  String get teacherAccountCreationFailed =>
      'Failed to create teacher account. Please try again.';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get emailRequired => 'Email is required';

  @override
  String get teacherCreationUncertain =>
      'Network issue occurred during creation. Account credentials were preserved. Please check your connection and tap Save again to complete.';

  @override
  String get studentAccountDetailsSubtitle =>
      'Set login credentials for the student';

  @override
  String get studentAccountCreatedSuccess =>
      'Student account created successfully';

  @override
  String get studentAccountCreationFailed =>
      'Failed to create student account. Please try again.';

  @override
  String get studentCreationUncertain =>
      'Network issue occurred during creation. Account credentials were preserved. Please check your connection and tap Save again to complete.';

  @override
  String get pendingStudentAccounts => 'Pending Student Accounts';

  @override
  String get pendingAccountsSubtitle =>
      'Review and approve student accounts registered by teachers';

  @override
  String get approveAccount => 'Approve Account';

  @override
  String get pending => 'Pending Approval';

  @override
  String get studentRegistrationPending =>
      'Student registered successfully. Account is pending Admin approval.';

  @override
  String get accountApprovedSuccess =>
      'Student account approved and activated successfully.';

  @override
  String get accountApprovalFailed =>
      'Failed to approve student account. Please try again.';

  @override
  String get noPendingAccounts => 'No pending student accounts';

  @override
  String get initialPassword => 'Initial Password';

  @override
  String get enterInitialPassword => 'Enter initial password for student login';

  @override
  String get confirmApproveTitle => 'Approve Student Account';

  @override
  String get studentDetails => 'Student Details';

  @override
  String get exams => 'Exams';

  @override
  String get manageExams => 'Manage Exams';

  @override
  String get createExam => 'Create Exam';

  @override
  String get editExam => 'Edit Exam';

  @override
  String get deleteExam => 'Delete Exam';

  @override
  String deleteExamConfirmation(String title) {
    return 'Are you sure you want to delete $title? This action cannot be undone.';
  }

  @override
  String get examTitleEn => 'Exam Title (English)';

  @override
  String get examTitleUr => 'Exam Title (Urdu)';

  @override
  String get examTitleAr => 'Exam Title (Arabic)';

  @override
  String get enterExamTitleEn => 'Enter exam title in English';

  @override
  String get enterExamTitleUr => 'Enter exam title in Urdu';

  @override
  String get enterExamTitleAr => 'Enter exam title in Arabic';

  @override
  String get examType => 'Exam Type';

  @override
  String get academicYear => 'Academic Year';

  @override
  String get enterAcademicYear => 'e.g. 2026-2027';

  @override
  String get startDate => 'Start Date';

  @override
  String get endDate => 'End Date';

  @override
  String get totalMarks => 'Total Marks';

  @override
  String get passingMarks => 'Passing Marks';

  @override
  String get obtainedMarks => 'Obtained Marks';

  @override
  String get marks => 'Marks';

  @override
  String get percentage => 'Percentage';

  @override
  String get grade => 'Grade';

  @override
  String get passed => 'Passed';

  @override
  String get failed => 'Failed';

  @override
  String get saveMarks => 'Save Marks';

  @override
  String get marksSavedSuccess => 'Marks saved successfully';

  @override
  String get invalidMarksError =>
      'Obtained marks cannot exceed total marks or be negative';

  @override
  String get noExamsFound => 'No exams found';

  @override
  String get noExamsAvailable => 'No active exams available';

  @override
  String get selectExam => 'Select Exam';

  @override
  String get selectSubject => 'Select Subject';

  @override
  String get noStudentsInClass => 'No students found in this class';

  @override
  String get noMarksRecorded => 'No marks recorded yet';

  @override
  String get marksRemarks => 'Remarks (Optional)';

  @override
  String get termExam => 'Term Exam';

  @override
  String get monthlyExam => 'Monthly Test';

  @override
  String get finalExam => 'Final Exam';

  @override
  String get examAddedSuccess => 'Exam created successfully';

  @override
  String get examUpdatedSuccess => 'Exam updated successfully';

  @override
  String get examDeletedSuccess => 'Exam deleted successfully';

  @override
  String get markAbsent => 'Absent';

  @override
  String get selectExamToViewResults => 'Select an exam to view results';

  @override
  String get search => 'Search';

  @override
  String get searchExams => 'Search exams...';

  @override
  String get adminAttendance => 'Attendance Management';

  @override
  String get selectSection => 'Select Section';

  @override
  String get section => 'Section';

  @override
  String get allSections => 'All Sections';

  @override
  String get sectionA => 'Section A';

  @override
  String get totalStudents => 'Total Students';

  @override
  String get presentStudents => 'Present Students';

  @override
  String get absentStudents => 'Absent Students';

  @override
  String get leaveStudents => 'On Leave';

  @override
  String get unmarkedStudents => 'Not Marked';

  @override
  String get attendanceRate => 'Attendance Rate';

  @override
  String get all => 'All';

  @override
  String get noAttendanceRecords => 'No attendance records found for this date';

  @override
  String get attendanceSummary => 'Attendance Summary';

  @override
  String get selectDate => 'Select Date';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get noPresentStudents => 'No present students found';

  @override
  String get noAbsentStudents => 'No absent students found';

  @override
  String get noLeaveStudents => 'No students on leave';

  @override
  String get noUnmarkedStudents => 'All students have attendance recorded';

  @override
  String get attendanceReports => 'Attendance Reports';

  @override
  String get daily => 'Daily';

  @override
  String get monthly => 'Monthly';

  @override
  String get yearly => 'Yearly';

  @override
  String get searchStudentPrompt => 'Search student by name or roll number...';

  @override
  String get sortHighestFirst => 'Highest Attendance First';

  @override
  String get sortLowestFirst => 'Lowest Attendance First';

  @override
  String get totalSessions => 'Recorded Sessions';

  @override
  String get totalPresent => 'Total Present';

  @override
  String get totalAbsent => 'Total Absent';

  @override
  String get totalLeave => 'Total Leave';

  @override
  String get selectMonth => 'Select Month';

  @override
  String get selectYear => 'Select Year';

  @override
  String get previousMonth => 'Previous Month';

  @override
  String get nextMonth => 'Next Month';

  @override
  String get previousYear => 'Previous Year';

  @override
  String get nextYear => 'Next Year';

  @override
  String get adminBookProgress => 'Book Progress Management';

  @override
  String get progressOverview => 'Progress Overview';

  @override
  String get studentProgress => 'Student Progress';

  @override
  String get bookWiseProgress => 'Book-wise Progress';

  @override
  String get classSummary => 'Class Summary';

  @override
  String get averageProgress => 'Average Progress';

  @override
  String get studentsBehind => 'Students Behind';

  @override
  String get onTrack => 'On Track';

  @override
  String get behind => 'Behind';

  @override
  String get completedLessons => 'Completed Lessons';

  @override
  String get remainingLessons => 'Remaining Lessons';

  @override
  String get totalLessons => 'Total Lessons';

  @override
  String get lessonDetails => 'Lesson Details';

  @override
  String get noLessonsRecorded => 'No lesson progress recorded yet';

  @override
  String get noBooksAvailable =>
      'No books or subjects available for this class';

  @override
  String get selectStudentToViewDetails =>
      'Select a student to view detailed progress';

  @override
  String get studentProgressDetails => 'Student Progress Details';

  @override
  String get searchStudentsPrompt => 'Search by student name or roll number...';

  @override
  String get allStudents => 'All Students';

  @override
  String get behindStudentsOnly => 'Behind Only';

  @override
  String lessonsCompletedOutOf(String completed, String total) {
    return '$completed of $total lessons completed';
  }

  @override
  String get zeroLessonsNotice => 'Lesson breakdown not yet recorded';

  @override
  String get noStudentsMatchingSearch => 'No students matching your search';

  @override
  String progressPercentageLabel(String percentage) {
    return 'Progress: $percentage%';
  }

  @override
  String get booksCount => 'Books';

  @override
  String get close => 'Close';

  @override
  String get adminFeesManagement => 'Fees Management';

  @override
  String get feeOverview => 'Fee Overview';

  @override
  String get studentFees => 'Student Fees';

  @override
  String get totalFees => 'Total Fees';

  @override
  String get paidAmount => 'Paid Amount';

  @override
  String get remainingAmount => 'Remaining Amount';

  @override
  String get paidStudents => 'Paid Students';

  @override
  String get outstandingStudents => 'Outstanding Students';

  @override
  String get feeStatus => 'Fee Status';

  @override
  String get paid => 'Paid';

  @override
  String get partial => 'Partial';

  @override
  String get unpaid => 'Unpaid';

  @override
  String get feeNotSet => 'Not Set';

  @override
  String get feeStructureNotSet => 'Fee structure not set for this student';

  @override
  String get noFeeRecordsFound => 'No fee records found for this class';

  @override
  String get noPaymentsRecorded => 'No payment history recorded yet';

  @override
  String get studentFeeDetails => 'Student Fee Details';

  @override
  String get searchFeesPrompt => 'Search by student name or roll number...';

  @override
  String get paymentHistory => 'Payment History';

  @override
  String currencyFormat(String amount) {
    return 'Rs. $amount';
  }

  @override
  String get noStudentsMatchingFeeSearch => 'No students matching your search';

  @override
  String recordedPaymentsCount(String count) {
    return 'Recorded Payments: $count';
  }

  @override
  String get recordPayment => 'Record Payment';

  @override
  String get enterAmount => 'Enter amount';

  @override
  String get amount => 'Amount';

  @override
  String get selectStudent => 'Select Student';

  @override
  String get paymentRecordedSuccess => 'Payment recorded successfully';

  @override
  String get paymentRecordFailed => 'Failed to record payment';

  @override
  String get invalidAmount => 'Please enter a valid amount greater than 0';

  @override
  String get pleaseSelectStudent => 'Please select a student';

  @override
  String get teacherLessonProgress => 'Teacher Lesson Progress';

  @override
  String get updateLessonProgress => 'Update Lesson Progress';

  @override
  String get progressUpdatedSuccess => 'Lesson progress updated successfully';

  @override
  String get progressUpdateFailed => 'Failed to update lesson progress';

  @override
  String get invalidLessonCount =>
      'Completed lessons cannot exceed total lessons';

  @override
  String get noSubjectsAssigned => 'No subjects assigned for this class';

  @override
  String get overallProgress => 'Overall Progress';

  @override
  String get noProgressRecordedYet => 'No progress recorded yet';

  @override
  String get totalDays => 'Total Days';

  @override
  String get attendanceHistory => 'Attendance History';

  @override
  String get noAttendanceHistory => 'No attendance records found yet';

  @override
  String get studentNotLinked =>
      'Student profile is not linked to your account';

  @override
  String get overallAttendance => 'Overall Attendance';

  @override
  String get myFeeHistory => 'My Fee History';

  @override
  String get totalPaid => 'Total Paid';

  @override
  String get paymentDate => 'Payment Date';

  @override
  String get name => 'Name';

  @override
  String get role => 'Role';

  @override
  String get teacherId => 'Teacher ID';

  @override
  String get studentId => 'Student ID';

  @override
  String get language => 'Language';

  @override
  String get notAssigned => 'Not Assigned';

  @override
  String get security => 'Security';

  @override
  String get changePassword => 'Change Password';

  @override
  String get currentPassword => 'Current Password';

  @override
  String get enterCurrentPassword => 'Enter current password';

  @override
  String get newPassword => 'New Password';

  @override
  String get enterNewPassword => 'Enter new password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get enterConfirmPassword => 'Re-enter new password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get passwordChangedSuccess => 'Password changed successfully';

  @override
  String get wrongCurrentPassword => 'Incorrect current password';

  @override
  String get passwordChangeFailed =>
      'Failed to change password. Please try again.';

  @override
  String get requiresRecentLogin =>
      'Please log out and log in again before changing password';

  @override
  String get newPasswordSameAsCurrent =>
      'New password must be different from current password';

  @override
  String get monthlyFee => 'Monthly Fee (PKR)';

  @override
  String get enterMonthlyFee => 'Enter monthly fee (optional)';

  @override
  String get setMonthlyFee => 'Set Monthly Fee';

  @override
  String get invalidFeeAmount =>
      'Please enter a valid, non-negative fee amount';

  @override
  String get classFeeUpdatedSuccess => 'Class monthly fee updated successfully';

  @override
  String get setFee => 'Set Fee';

  @override
  String get editFee => 'Edit Fee';

  @override
  String get customFee => 'Custom Fee';

  @override
  String get setCustomFee => 'Set Custom Fee';

  @override
  String get editCustomFee => 'Edit Custom Fee';

  @override
  String get resetToClassFee => 'Reset to Class Fee';

  @override
  String classDefaultFee(String amount) {
    return 'Class Default: $amount';
  }

  @override
  String get customFeeUpdatedSuccess => 'Student fee updated successfully';

  @override
  String get feeResetSuccess => 'Custom fee removed. Reset to class fee.';

  @override
  String get feeWaiver => 'Fee Waiver (100%)';

  @override
  String get allActivities => 'All Activities';

  @override
  String get studentRegistration => 'Student Registration';

  @override
  String get feePayment => 'Fee Payment';

  @override
  String get lessonProgress => 'Lesson Progress';

  @override
  String get lessons => 'Lessons';

  @override
  String get noActivitiesFound => 'No activities found';

  @override
  String get noActivitiesDescription =>
      'Recent registrations, payments, and lesson updates will appear here.';

  @override
  String get failedToLoadActivities => 'Failed to load activities';

  @override
  String get accessDeniedAdminOnly =>
      'Access denied. Admin privileges required.';

  @override
  String get classLabel => 'Class';

  @override
  String get superAdmin => 'Super Admin';

  @override
  String get superAdminDashboard => 'Super Admin Dashboard';

  @override
  String get superAdminPlaceholderMessage =>
      'Welcome to the Super Admin Portal. Multi-institution management features are coming soon.';

  @override
  String get manageInstitutions => 'Manage Institutions';

  @override
  String get institutionsTitle => 'Institutions';

  @override
  String get searchInstitutions => 'Search institutions by name or code...';

  @override
  String get noInstitutionsFound => 'No institutions found';

  @override
  String get noInstitutionsDescription =>
      'Try searching with a different keyword.';

  @override
  String get noInstitutionsYet => 'No institutions registered yet.';

  @override
  String get institutionCode => 'Code';

  @override
  String get accessDeniedSuperAdminOnly =>
      'Access restricted. Super Admin privileges required.';

  @override
  String get failedToLoadInstitutions => 'Failed to load institutions';

  @override
  String get clearSearch => 'Clear Search';

  @override
  String get back => 'Back';

  @override
  String get addInstitution => 'Add Institution';

  @override
  String get institutionName => 'Institution Name';

  @override
  String get institutionNameRequired => 'Institution name is required';

  @override
  String get institutionCodeOptional => 'Institution Code (Optional)';

  @override
  String get contactEmail => 'Contact Email';

  @override
  String get contactEmailRequired => 'Contact email is required';

  @override
  String get phoneOptional => 'Phone Number (Optional)';

  @override
  String get institutionCreatedSuccess => 'Institution added successfully!';

  @override
  String get failedToCreateInstitution => 'Failed to add institution';

  @override
  String get saveInstitution => 'Save Institution';

  @override
  String get createAdmin => 'Create Admin';

  @override
  String get createInstitutionAdmin => 'Create Institution Admin';

  @override
  String get adminName => 'Admin Name';

  @override
  String get adminNameRequired => 'Admin name is required';

  @override
  String get adminEmail => 'Admin Email';

  @override
  String get adminEmailRequired => 'Admin email is required';

  @override
  String get adminCreatedSuccess => 'Institution admin created successfully!';

  @override
  String get failedToCreateAdmin => 'Failed to create institution admin';

  @override
  String get inactiveInstitutionCannotAddAdmin =>
      'Cannot create admin for an inactive institution';

  @override
  String get institutionAdminDescription =>
      'Create a dedicated Admin account for this institution. The user will be assigned the \'admin\' role with full tenant access.';

  @override
  String get suspend => 'Suspend';

  @override
  String get activate => 'Activate';

  @override
  String get suspendInstitution => 'Suspend Institution';

  @override
  String get activateInstitution => 'Activate Institution';

  @override
  String get suspendInstitutionConfirm =>
      'Are you sure you want to suspend this institution? Users belonging to it will immediately lose access to tenant data.';

  @override
  String get activateInstitutionConfirm =>
      'Are you sure you want to activate this institution?';

  @override
  String get institutionSuspendedSuccess =>
      'Institution suspended successfully.';

  @override
  String get institutionActivatedSuccess =>
      'Institution activated successfully.';

  @override
  String get failedToUpdateInstitutionStatus =>
      'Failed to update institution status.';

  @override
  String get statusPending => 'Pending Approval';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get approveInstitution => 'Approve Institution';

  @override
  String get rejectInstitution => 'Reject Institution';

  @override
  String get approveInstitutionConfirm =>
      'Are you sure you want to approve this institution? It will immediately gain access to tenant features.';

  @override
  String get rejectInstitutionConfirm =>
      'Are you sure you want to reject this institution? Its users will not be able to access the system.';

  @override
  String get institutionApprovedSuccess => 'Institution approved successfully.';

  @override
  String get institutionRejectedSuccess => 'Institution rejected successfully.';

  @override
  String get pendingInstitutions => 'Pending Institutions';

  @override
  String get pendingSync => 'Pending Sync';

  @override
  String get synced => 'Synced';

  @override
  String get syncError => 'Sync Error';

  @override
  String get syncRejected => 'Synchronization rejected by server.';

  @override
  String get noOfflineDataAvailable => 'No offline data available';

  @override
  String get registerYourInstitution => 'Register Your Institution';

  @override
  String get registerInstitutionTitle => 'Register Your Institution';

  @override
  String get registerInstitutionDescription =>
      'Submit a registration request for your madrasa or school. Once reviewed and approved by Super Admin, you will be contacted to complete setup.';

  @override
  String get contactPerson => 'Contact Person';

  @override
  String get contactPersonRequired => 'Contact person is required';

  @override
  String get addressRequired => 'Physical address is required';

  @override
  String get phoneRequired => 'Phone number is required';

  @override
  String get institutionType => 'Institution Type';

  @override
  String get madrasa => 'Madrasa';

  @override
  String get school => 'School';

  @override
  String get submitRegistrationRequest => 'Submit Request';

  @override
  String get submittingRequest => 'Submitting...';

  @override
  String get requestSubmittedSuccessTitle => 'Request Submitted';

  @override
  String get requestSubmittedSuccessMessage =>
      'Your registration request has been submitted successfully. Our team will review your application and contact you soon.';

  @override
  String get requestSubmissionFailed =>
      'Failed to submit request. Please try again.';

  @override
  String get institutionRequests => 'Registration Requests';

  @override
  String get allRequests => 'All';

  @override
  String get pendingRequests => 'Pending';

  @override
  String get approvedRequests => 'Approved';

  @override
  String get rejectedRequests => 'Rejected';

  @override
  String get noRequestsFound => 'No registration requests found';

  @override
  String get noRequestsDescription =>
      'Registration requests submitted by institutions will appear here.';

  @override
  String get approveRequestTitle => 'Approve Registration Request';

  @override
  String get approveRequestConfirm =>
      'Are you sure you want to approve this request? An active institution record will be created immediately.';

  @override
  String get rejectRequestTitle => 'Reject Registration Request';

  @override
  String get rejectRequestConfirm =>
      'Are you sure you want to reject this request?';

  @override
  String get rejectionReasonOptional => 'Rejection Reason (Optional)';

  @override
  String get requestApprovedSuccess =>
      'Request approved and institution created successfully.';

  @override
  String get requestRejectedSuccess => 'Request rejected successfully.';

  @override
  String get failedToApproveRequest => 'Failed to approve request.';

  @override
  String get failedToRejectRequest => 'Failed to reject request.';

  @override
  String get alreadyApproved => 'This request has already been approved.';

  @override
  String get requestDetails => 'Request Details';

  @override
  String get submittedOn => 'Submitted on';

  @override
  String get dontHaveInstitutionAccount =>
      'Don\'t have an institution account?';

  @override
  String get registrationSubmittedWaitApproval =>
      'Registration submitted. Please wait for approval.';

  @override
  String get ok => 'OK';

  @override
  String get accessDenied => 'Access Denied';

  @override
  String get refresh => 'Refresh';

  @override
  String get classReports => 'Class Reports';

  @override
  String get totalExpected => 'Total Expected';

  @override
  String get totalCollected => 'Total Collected';

  @override
  String get totalOutstanding => 'Total Outstanding';

  @override
  String get collectionRate => 'Collection Rate';

  @override
  String get allTime => 'All Time';

  @override
  String get filterByMonth => 'Filter by Month';

  @override
  String get editPayment => 'Edit Payment';

  @override
  String get deletePayment => 'Delete Payment';

  @override
  String get deletePaymentConfirm =>
      'Are you sure you want to delete this payment?';

  @override
  String get paymentUpdatedSuccess => 'Payment updated successfully';

  @override
  String get paymentDeletedSuccess => 'Payment deleted successfully';

  @override
  String get allClasses => 'All Classes';

  @override
  String get academicCalendar => 'Academic Calendar';

  @override
  String get academicCalendarSubtitle =>
      'Configure weekly off-days and vacations';

  @override
  String get weeklyOffDays => 'Weekly Off-Days';

  @override
  String get weeklyOffDaysSubtitle =>
      'Select days when the institution is closed';

  @override
  String get holidaysAndVacations => 'Holidays & Vacations';

  @override
  String get addHoliday => 'Add Holiday / Vacation';

  @override
  String get editHoliday => 'Edit Holiday / Vacation';

  @override
  String get deleteHoliday => 'Delete Holiday';

  @override
  String get holidayTitle => 'Title';

  @override
  String get holidayTitleHint => 'e.g. Eid ul-Fitr, Summer Vacation';

  @override
  String get singleDay => 'Single Day';

  @override
  String get dateRange => 'Date Range';

  @override
  String get noHolidaysConfigured => 'No holidays or vacations configured yet';

  @override
  String get deleteHolidayConfirmation =>
      'Are you sure you want to delete this holiday?';

  @override
  String get calendarSavedSuccess => 'Academic calendar updated successfully';

  @override
  String get readOnlyCalendarNotice =>
      'This calendar is managed by institution administration (View Only)';

  @override
  String get workingDay => 'Working Day';

  @override
  String get holiday => 'Holiday';

  @override
  String get offDay => 'Off-Day';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get monday => 'Monday';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get wednesday => 'Wednesday';

  @override
  String get thursday => 'Thursday';

  @override
  String get friday => 'Friday';

  @override
  String get saturday => 'Saturday';

  @override
  String get sunday => 'Sunday';

  @override
  String get recordingCompleteness => 'Recording Completeness';

  @override
  String get recordingCompletenessSubtitle => 'Recorded working sessions ratio';

  @override
  String get workingDays => 'Working Days';

  @override
  String get notMarked => 'Not Marked';

  @override
  String get nonWorkingDay => 'Non-Working Day';

  @override
  String get weeklyOffDayNotice => 'This day is a scheduled weekly off-day.';

  @override
  String holidayNotice(String title) {
    return 'Holiday: $title';
  }

  @override
  String get noWorkingDaysInRange =>
      'No working days in the selected date range.';

  @override
  String get previousDay => 'Previous Day';

  @override
  String get nextDay => 'Next Day';

  @override
  String get notApplicable => 'N/A';

  @override
  String get futureDateAttendanceBlocked =>
      'Attendance cannot be marked for future dates.';

  @override
  String get holidayAttendanceBlocked =>
      'Attendance cannot be marked during holidays and vacations.';

  @override
  String get weeklyOffDayAttendanceBlocked =>
      'Attendance cannot be marked on weekly off-days.';

  @override
  String get calendarNotLoadedNotice =>
      'Academic calendar is not resolved yet. Attendance cannot be saved.';

  @override
  String get attendanceUnavailable => 'Attendance Unavailable';

  @override
  String get presenceCoverage => 'Presence Coverage';

  @override
  String get confirmLogout => 'Confirm Logout';

  @override
  String get logoutConfirmationMessage => 'Are you sure you want to log out?';

  @override
  String overpaymentNotAllowed(String remaining) {
    return 'Payment exceeds remaining fee of $remaining.';
  }

  @override
  String get noRemainingFeeDue => 'No remaining fee due for this month.';

  @override
  String get allTimePaid => 'All-Time Paid';

  @override
  String get feeOverrides => 'Fee Overrides';

  @override
  String get addFeeOverride => 'Add Override';

  @override
  String get editFeeOverride => 'Edit Override';

  @override
  String get feeCategory => 'Fee Category';

  @override
  String get selectFeeCategory => 'Select Fee Category';

  @override
  String get noFeeCategoriesFound => 'No fee categories configured yet.';

  @override
  String get noFeeOverridesYet => 'No category overrides set for this student.';

  @override
  String get customAmountOptional => 'Custom Amount (optional)';

  @override
  String get discountAmount => 'Discount Amount';

  @override
  String get fullFeeExemption => 'Full Fee Exemption (Fee = 0)';

  @override
  String get overrideSavedSuccess => 'Fee override saved successfully';

  @override
  String get overrideUpdatedSuccess => 'Fee override updated';

  @override
  String get invalidOverrideInput => 'Enter a valid non-negative amount.';

  @override
  String get manageFeeCategories => 'Manage Fee Categories';

  @override
  String get addFeeCategory => 'Add Category';

  @override
  String get editFeeCategory => 'Edit Category';

  @override
  String get categoryNameEn => 'Name (English)';

  @override
  String get categoryNameUr => 'Name (Urdu)';

  @override
  String get categoryNameAr => 'Name (Arabic)';

  @override
  String get recurringMonthly => 'Recurring Monthly';

  @override
  String get oneTimeFee => 'One-Time';

  @override
  String get categorySuggestions => 'Suggestions';

  @override
  String get categorySavedSuccess => 'Fee category saved successfully';

  @override
  String get categoryUpdatedSuccess => 'Fee category updated';

  @override
  String get categoryNameRequired => 'English category name is required';

  @override
  String get customCategory => 'Custom';

  @override
  String get manageClassFeeStructures => 'Manage Class Fee Structures';

  @override
  String get feeStructureSavedSuccess =>
      'Class fee structure saved successfully';

  @override
  String get feeStructureUpdatedSuccess => 'Class fee structure updated';

  @override
  String get amountRequired => 'Please enter a valid non-negative amount';

  @override
  String unclassifiedLegacyPaymentsNotice(int count, String amount) {
    return '$count unclassified legacy payment(s) ($amount) — Review';
  }

  @override
  String get studentAttendanceReport => 'Student Attendance Report';

  @override
  String get reportingPeriod => 'Reporting Period';

  @override
  String reportPeriodRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String get dailyAttendanceRecords => 'Daily Attendance Records';

  @override
  String get reportDate => 'Date';

  @override
  String get reportDay => 'Day';

  @override
  String reportGeneratedOn(String date) {
    return 'Generated on $date';
  }

  @override
  String reportPageOf(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get changePeriod => 'Change Period';

  @override
  String get shareReport => 'Share Report';

  @override
  String get noAttendanceInPeriod =>
      'No working days or attendance records in this period.';

  @override
  String get attendanceReportLoadError =>
      'Could not load the attendance report. Please check your connection and try again.';

  @override
  String get institutionDetailsUnavailable =>
      'Institution details could not be loaded.';

  @override
  String get studentHasNoClassForReport =>
      'This student is not assigned to a class, so an attendance report cannot be generated.';

  @override
  String get pdfGenerationError => 'Could not create the PDF report.';

  @override
  String get reportShareError => 'Could not share the report.';

  @override
  String get studentBookProgressReport => 'Book Progress Report';

  @override
  String get reportAsOf => 'As of';

  @override
  String get progressSnapshotNote =>
      'Shows current progress as recorded at the time above; this is not a reporting period.';

  @override
  String get reportTeacherBooksOnly =>
      'Includes only the books assigned to you in this class.';

  @override
  String get reportBook => 'Book';

  @override
  String get reportProgress => 'Progress';

  @override
  String get lastUpdated => 'Last Updated';

  @override
  String get bookProgressReportLoadError =>
      'Could not load book progress. Please check your connection and try again.';

  @override
  String get studentHasNoClassForProgressReport =>
      'This student is not assigned to a class, so a progress report cannot be generated.';

  @override
  String get noAssignedBooksForStudentClass =>
      'You are not assigned any books in this student\'s class.';

  @override
  String get studentFeeReport => 'Fee Report';

  @override
  String get reportBillingMonth => 'Billing Month';

  @override
  String get feeReportScopeNote =>
      'Monthly fees count payments recorded for the billing month. One-time fees and all-time paid count all payments in the current class.';

  @override
  String get reportFeeType => 'Type';

  @override
  String get reportClassFee => 'Class Fee';

  @override
  String get reportPayableFee => 'Payable';

  @override
  String get monthlyTuition => 'Monthly Tuition';

  @override
  String get feeReportNoFeeSetup =>
      'No fee is set up for this student\'s class.';

  @override
  String get noPaymentsInBillingMonth =>
      'No payments recorded for this billing month.';

  @override
  String reportUnclassifiedPaymentsNote(int count, String amount) {
    return '$count payment(s) this month ($amount) have no fee category and are counted toward the monthly fee.';
  }

  @override
  String get studentHasNoClassForFeeReport =>
      'This student is not assigned to a class, so a fee report cannot be generated.';

  @override
  String get feeReportLoadError =>
      'Could not load fee records. Please check your connection and try again.';

  @override
  String get attendancePdf => 'Attendance PDF';

  @override
  String get bookProgressPdf => 'Book Progress PDF';

  @override
  String get feePdf => 'Fee PDF';

  @override
  String get deactivate => 'Deactivate';

  @override
  String get reactivate => 'Reactivate';

  @override
  String get deletePermanently => 'Delete permanently';

  @override
  String get deactivateTeacherTitle => 'Deactivate Teacher';

  @override
  String deactivateTeacherConfirmation(String name) {
    return '$name will be signed out and lose access to all classes. Their attendance, marks and progress records are kept, and you can reactivate the account later.';
  }

  @override
  String get teacherDeactivatedSuccess => 'Teacher deactivated';

  @override
  String get deactivateStudentTitle => 'Deactivate Student';

  @override
  String deactivateStudentConfirmation(String name) {
    return '$name will be signed out and can no longer use the app. Attendance, marks and fee records are kept, and you can reactivate the account later.';
  }

  @override
  String get studentDeactivatedSuccess => 'Student deactivated';

  @override
  String get reactivateAccountTitle => 'Reactivate Account';

  @override
  String reactivateAccountConfirmation(String name) {
    return 'Reactivate $name? They will be able to sign in again.';
  }

  @override
  String get accountReactivatedSuccess => 'Account reactivated';

  @override
  String get permanentDeleteTitle => 'Delete Permanently';

  @override
  String permanentDeleteWarning(String name) {
    return 'This permanently deletes $name\'s profile and login. It cannot be undone. Accounts with attendance, marks, fee or progress records cannot be deleted; keep them deactivated instead.';
  }

  @override
  String typeNameToConfirm(String name) {
    return 'Type \"$name\" to confirm';
  }

  @override
  String get accountPermanentlyDeletedSuccess => 'Account permanently deleted';

  @override
  String get accountHasHistoryError =>
      'This account has attendance, marks, fee or progress records and cannot be permanently deleted. Keep it deactivated.';

  @override
  String get accountMustBeDeactivatedError =>
      'Deactivate the account before deleting it permanently.';

  @override
  String get accountNotFoundError => 'Account not found in your institution.';

  @override
  String get accountActionFailed =>
      'Could not update the account. Check your connection and try again.';

  @override
  String get deleteMyAccount => 'Delete my account';

  @override
  String get deleteMyAccountSubtitle =>
      'Open the account deletion request page in your browser';

  @override
  String get deleteAccountPageOpenFailed =>
      'Could not open the account deletion page. Visit muhammadzahidullah.github.io/madrasa_sofa/delete-account in your browser.';

  @override
  String get deleteAccountDialogTitle => 'Delete your account?';

  @override
  String get deleteAccountDialogMessage =>
      'Your sign-in will be turned off immediately and you will be signed out. Your institution\'s admin will complete the deletion, or it will be completed automatically within 30 days.\n\nDeleted: your login, your user profile and your personal details (name, father\'s name, phone, address and email).\n\nKept by your institution for its records for up to 5 years, without your name: attendance, marks, fee and lesson-progress records.';

  @override
  String get deleteAccountConfirmCheckbox =>
      'I understand that this cannot be undone';

  @override
  String get requestDeletion => 'Request deletion';

  @override
  String get deletionRequestedTitle => 'Deletion requested';

  @override
  String get deletionRequestedMessage =>
      'Your account deletion request has been received and your sign-in has been turned off. You will now be signed out.';

  @override
  String get lastAdminDeletionError =>
      'You are the only active admin of this institution. Add another admin first, or contact support.';

  @override
  String get deletionRequestedReactivateError =>
      'This user has requested account deletion, so the account cannot be reactivated.';

  @override
  String get accountDeletedError =>
      'This account has been deleted and cannot be reactivated.';

  @override
  String get adminRequestNeedsSuperAdminError =>
      'Deletion requests from admin accounts are handled by the super admin.';

  @override
  String get requestNotPendingError =>
      'This request has already been completed.';

  @override
  String get accountDeletionRequests => 'Account Deletion Requests';

  @override
  String get accountDeletionRequestsSubtitle =>
      'Review and complete users\' deletion requests';

  @override
  String get noPendingDeletionRequests => 'No pending deletion requests';

  @override
  String deletionRequestedOn(String date) {
    return 'Requested: $date';
  }

  @override
  String deletionDueOn(String date) {
    return 'Automatic deletion: $date';
  }

  @override
  String get completeDeletion => 'Delete now';

  @override
  String get completeDeletionTitle => 'Delete this account now?';

  @override
  String completeDeletionMessage(String name) {
    return '$name\'s login and personal details will be deleted. Attendance, marks and fee records are kept without the name. This cannot be undone.';
  }

  @override
  String get accountDeletionCompleted => 'Account deleted';
}
