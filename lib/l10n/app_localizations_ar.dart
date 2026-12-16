// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تعليم الصفة';

  @override
  String get dashboard => 'لوحة التحكم';

  @override
  String get students => 'الطلاب';

  @override
  String get teachers => 'المعلمون';

  @override
  String get classes => 'الفصول';

  @override
  String get attendance => 'الحضور';

  @override
  String get results => 'النتائج';

  @override
  String get books => 'الكتب';

  @override
  String get fees => 'الرسوم';

  @override
  String get english => 'الإنجليزية';

  @override
  String get urdu => 'الأردية';

  @override
  String get arabic => 'العربية';

  @override
  String get welcome => 'مرحباً';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get enterEmail => 'أدخل البريد الإلكتروني';

  @override
  String get enterPassword => 'أدخل كلمة المرور';

  @override
  String get invalidEmail => 'بريد إلكتروني غير صالح';

  @override
  String get invalidCredentials => 'بيانات الاعتماد غير صالحة';

  @override
  String get loginFailed => 'فشل تسجيل الدخول';

  @override
  String get logout => 'تسجيل خروج';

  @override
  String get loading => 'جاري التحميل';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get admin => 'مسؤول';

  @override
  String get teacher => 'معلم';

  @override
  String get student => 'طالب';

  @override
  String get accountDisabled => 'الحساب معطل';

  @override
  String get accountNotConfigured =>
      'لم يتم تكوين ملف تعريف الحساب. اتصل بالمسؤول.';

  @override
  String get institutionNotAssigned =>
      'لم يتم تعيين أي مؤسسة لهذا الحساب. اتصل بالمسؤول.';

  @override
  String get unknownRole => 'دور غير معروف';

  @override
  String get comingSoon => 'قريباً';

  @override
  String get bookProgress => 'تقدم الكتاب';

  @override
  String get studentHistory => 'تاريخ الطالب';

  @override
  String get myStudents => 'طُلابي';

  @override
  String get myClasses => 'فصولي';

  @override
  String get takeAttendance => 'أخذ الحضور';

  @override
  String get enterMarks => 'إدخال الدرجات';

  @override
  String get myAttendance => 'حضوري';

  @override
  String get myResults => 'نتائجي';

  @override
  String get myProgress => 'تقدمي';

  @override
  String get myHistory => 'تاريخي';

  @override
  String get manageTeachers => 'إدارة المعلمين';

  @override
  String get manageStudents => 'إدارة الطلاب';

  @override
  String get manageClasses => 'إدارة الفصول';

  @override
  String get profileFetchFailed =>
      'تعذر تحميل ملف تعريف الحساب الخاص بك. يرجى المحاولة مرة أخرى أو الاتصال بالمسؤول.';

  @override
  String get overviewSubtitle => 'إليك نظرة عامة على المدرسة اليوم';

  @override
  String assalamuAlaikum(String name) {
    return 'السلام عليكم يا $name';
  }

  @override
  String get totalEnrolled => 'إجمالي المسجلين';

  @override
  String get activeTeachers => 'المعلمون النشطون';

  @override
  String get totalClassesSubtitle => 'إجمالي الفصول';

  @override
  String get todaysAttendance => 'حضور اليوم';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get addStudent => 'إضافة طالب';

  @override
  String get addTeacher => 'إضافة معلم';

  @override
  String get registerNewStudent => 'تسجيل طالب جديد';

  @override
  String get registerNewTeacher => 'تسجيل معلم جديد';

  @override
  String get management => 'الإدارة';

  @override
  String get viewManageStudents => 'عرض وإدارة جميع الطلاب';

  @override
  String get viewManageTeachers => 'عرض وإدارة جميع المعلمين';

  @override
  String get manageClassesSections => 'إدارة الفصول والأقسام';

  @override
  String get viewManageAttendance => 'عرض وإدارة الحضور';

  @override
  String get manageExamResults => 'إدارة نتائج الامتحانات';

  @override
  String get trackBookProgress => 'تتبع تقدم الكتب والدروس';

  @override
  String get manageFeeRecords => 'إدارة سجلات الرسوم';

  @override
  String get homeNav => 'الرئيسية';

  @override
  String get notificationsNav => 'الإشعارات';

  @override
  String get profileNav => 'الملف الشخصي';

  @override
  String get searchStudents => 'البحث بالاسم، اسم الأب، رقم القيد...';

  @override
  String get noStudentsFound => 'لم يتم العثور على طلاب';

  @override
  String get noStudentsYet => 'لم تتم إضافة أي طالب حتى الآن';

  @override
  String get errorLoadingStudents => 'فشل في تحميل الطلاب';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get rollNumber => 'رقم القيد';

  @override
  String get rollNumberPrefix => 'رقم: ';

  @override
  String get fatherName => 'اسم الأب';

  @override
  String get classId => 'معرف الفصل';

  @override
  String get active => 'نشط';

  @override
  String get inactive => 'غير نشط';

  @override
  String get edit => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get phone => 'الهاتف';

  @override
  String get address => 'العنوان';

  @override
  String get addNewStudent => 'إضافة طالب جديد';

  @override
  String get editStudent => 'تعديل بيانات الطالب';

  @override
  String get studentName => 'اسم الطالب';

  @override
  String get enterStudentName => 'أدخل اسم الطالب';

  @override
  String get nameRequired => 'الاسم مطلوب';

  @override
  String get enterFatherName => 'أدخل اسم الأب';

  @override
  String get fatherNameRequired => 'اسم الأب مطلوب';

  @override
  String get enterRollNumber => 'أدخل رقم القيد';

  @override
  String get rollNumberRequired => 'رقم القيد مطلوب';

  @override
  String get enterClassId => 'أدخل معرف الفصل';

  @override
  String get classIdRequired => 'معرف الفصل مطلوب';

  @override
  String get enterPhone => 'أدخل رقم الهاتف (اختياري)';

  @override
  String get enterAddress => 'أدخل العنوان (اختياري)';

  @override
  String get status => 'الحالة';

  @override
  String get saveStudent => 'حفظ الطالب';

  @override
  String get updateStudent => 'تحديث بيانات الطالب';

  @override
  String get studentAddedSuccess => 'تمت إضافة الطالب بنجاح';

  @override
  String get studentUpdatedSuccess => 'تم تحديث بيانات الطالب بنجاح';

  @override
  String get studentDeletedSuccess => 'تم حذف الطالب بنجاح';

  @override
  String get deleteStudentTitle => 'حذف الطالب';

  @override
  String deleteStudentConfirmation(String name) {
    return 'هل أنت متأكد أنك تريد حذف $name؟ لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String get cancel => 'إلغاء';

  @override
  String get unassignedStudents => 'طلاب غير معينين';

  @override
  String unassignedStudentsSubtitle(int count) {
    return '$count طلاب يحتاجون إلى فصل';
  }

  @override
  String get noClassesFound => 'لم يتم العثور على فصول';

  @override
  String get selectClass => 'اختر الفصل';

  @override
  String get addClass => 'إضافة فصل';

  @override
  String get editClass => 'تعديل الفصل';

  @override
  String get deleteClass => 'حذف الفصل';

  @override
  String deleteClassConfirmation(String name) {
    return 'هل أنت متأكد أنك تريد حذف $name؟ لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String get classNameEn => 'اسم الفصل (بالإنجليزية)';

  @override
  String get classNameUr => 'اسم الفصل (بالأردية)';

  @override
  String get classNameAr => 'اسم الفصل (بالعربية)';

  @override
  String get sortOrder => 'ترتيب العرض';

  @override
  String get enterSortOrder => 'أدخل ترتيب العرض';

  @override
  String cannotDeleteClassWithStudents(int count) {
    return 'لا يمكن حذف هذا الفصل لأن هناك $count طالباً مسجلين فيه. يرجى نقل الطلاب أولاً.';
  }

  @override
  String get classAddedSuccess => 'تمت إضافة الفصل بنجاح';

  @override
  String get classUpdatedSuccess => 'تم تحديث الفصل بنجاح';

  @override
  String get classDeletedSuccess => 'تم حذف الفصل بنجاح';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get invalidNumber => 'يرجى إدخال رقم صحيح';

  @override
  String get save => 'حفظ';

  @override
  String get classRequired => 'الفصل مطلوب';

  @override
  String get noClassesAvailableCreateFirst =>
      'لا توجد فصول دراسية متاحة. يرجى إنشاء فصل أولاً.';

  @override
  String get searchTeachers => 'البحث بالاسم، اسم الأب، الهاتف، المؤهل...';

  @override
  String get noTeachersFound => 'لم يتم العثور على معلمين';

  @override
  String get noTeachersYet => 'لم تتم إضافة معلمين بعد';

  @override
  String get errorLoadingTeachers => 'فشل في تحميل المعلمين';

  @override
  String get teacherName => 'اسم المعلم';

  @override
  String get enterTeacherName => 'أدخل اسم المعلم';

  @override
  String get addNewTeacher => 'إضافة معلم جديد';

  @override
  String get editTeacher => 'تعديل بيانات المعلم';

  @override
  String get saveTeacher => 'حفظ المعلم';

  @override
  String get updateTeacher => 'تحديث بيانات المعلم';

  @override
  String get teacherAddedSuccess => 'تمت إضافة المعلم بنجاح';

  @override
  String get teacherUpdatedSuccess => 'تم تحديث بيانات المعلم بنجاح';

  @override
  String get teacherDeletedSuccess => 'تم حذف المعلم بنجاح';

  @override
  String get deleteTeacherTitle => 'حذف المعلم';

  @override
  String deleteTeacherConfirmation(String name) {
    return 'هل أنت متأكد أنك تريد حذف $name؟ لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String get qualification => 'المؤهل العلمي';

  @override
  String get enterQualification => 'أدخل المؤهل العلمي (اختياري)';

  @override
  String get assignedClasses => 'الفصول المسندة';

  @override
  String get noClassesAssigned => 'لا توجد فصول مسندة';

  @override
  String get selectAssignedClasses => 'حدد الفصول التي يدرسها هذا المعلم';

  @override
  String get subjects => 'المواد الدراسية';

  @override
  String get viewManageSubjects => 'عرض وإدارة المواد الدراسية';

  @override
  String get addSubject => 'إضافة مادة دراسية';

  @override
  String get editSubject => 'تعديل المادة الدراسية';

  @override
  String get deleteSubject => 'حذف المادة الدراسية';

  @override
  String get deleteSubjectTitle => 'حذف المادة الدراسية';

  @override
  String deleteSubjectConfirmation(String name) {
    return 'هل أنت متأكد أنك تريد حذف $name؟ لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String get subjectNameEn => 'اسم المادة (الإنجليزية)';

  @override
  String get subjectNameUr => 'اسم المادة (الأردية)';

  @override
  String get subjectNameAr => 'اسم المادة (العربية)';

  @override
  String get enterSubjectNameEn => 'أدخل اسم المادة بالإنجليزية';

  @override
  String get enterSubjectNameUr => 'أدخل اسم المادة بالأردية';

  @override
  String get enterSubjectNameAr => 'أدخل اسم المادة بالعربية';

  @override
  String get subjectAddedSuccess => 'تمت إضافة المادة الدراسية بنجاح';

  @override
  String get subjectUpdatedSuccess => 'تم تحديث بيانات المادة بنجاح';

  @override
  String get subjectDeletedSuccess => 'تم حذف المادة الدراسية بنجاح';

  @override
  String get searchSubjects => 'البحث في المواد الدراسية...';

  @override
  String get noSubjectsFound => 'لم يتم العثور على مواد دراسية';

  @override
  String get noSubjectsYet => 'لم تتم إضافة أي مادة دراسية بعد';

  @override
  String get errorLoadingSubjects => 'فشل في تحميل المواد الدراسية';

  @override
  String get activeStatus => 'الحالة';

  @override
  String get teachingAssignments => 'مهام التدريس';

  @override
  String get addAssignment => 'إضافة مهمة';

  @override
  String get removeAssignment => 'إزالة المهمة';

  @override
  String get duplicateAssignmentError =>
      'هذه المهمة موجودة بالفعل. يرجى التغيير.';

  @override
  String get noAssignmentsAdded => 'لم تتم إضافة مهام تدريس.';

  @override
  String get assignment => 'مهمة';

  @override
  String get teacherNotLinked =>
      'حساب المعلم غير مرتبط بملف تعريف. يرجى الاتصال بالمسؤول.';

  @override
  String get teacherProfileNotFound =>
      'ملف تعريف المعلم غير موجود. يرجى الاتصال بالمسؤول.';

  @override
  String get teacherAccountInactive =>
      'حساب المعلم غير نشط. يرجى الاتصال بالمسؤول.';

  @override
  String get permissionDenied => 'تم رفض الوصول. يرجى الاتصال بالمسؤول.';

  @override
  String get noClassesAssignedToYou => 'لم يتم تعيين أي فصول لك حتى الآن.';

  @override
  String get present => 'حاضر';

  @override
  String get absent => 'غائب';

  @override
  String get leave => 'إجازة';

  @override
  String get saveAttendance => 'حفظ الحضور';

  @override
  String get attendanceSavedSuccess => 'تم حفظ الحضور بنجاح.';

  @override
  String get markAtLeastOneStudent => 'يرجى تحديد طالب واحد على الأقل.';

  @override
  String attendanceDate(String date) {
    return 'تاريخ الحضور: $date';
  }

  @override
  String get duplicateTeacherWarningTitle => 'معلم مكرر محتمل';

  @override
  String duplicateTeacherWarningMessage(
    String existingName,
    String existingFatherName,
  ) {
    return 'يوجد معلم بنفس الاسم بالفعل:\n\nالاسم: $existingName\nاسم الأب: $existingFatherName\n\nهل تريد إنشاء هذا المعلم على أي حال؟';
  }

  @override
  String get createAnyway => 'إنشاء على أي حال';

  @override
  String get accountDetails => 'بيانات الحساب';

  @override
  String get accountDetailsSubtitle =>
      'أدخل البريد الإلكتروني وكلمة المرور لتسجيل دخول المعلم';

  @override
  String get emailAlreadyInUse =>
      'هذا البريد الإلكتروني مستخدم بالفعل بحساب آخر.';

  @override
  String get weakPassword =>
      'كلمة المرور ضعيفة جدًا. يرجى استخدام 6 أحرف على الأقل.';

  @override
  String get teacherAccountCreatedSuccess => 'تم إنشاء حساب المعلم بنجاح';

  @override
  String get teacherAccountCreationFailed =>
      'فشل إنشاء حساب المعلم. يرجى المحاولة مرة أخرى.';

  @override
  String get passwordRequired => 'كلمة المرور مطلوبة';

  @override
  String get passwordTooShort => 'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل';

  @override
  String get emailRequired => 'البريد الإلكتروني مطلوب';

  @override
  String get teacherCreationUncertain =>
      'حدث خطأ في الشبكة أثناء إنشاء الحساب. تم حفظ بيانات الاعتماد. يرجى التحقق من اتصال الإنترنت والضغط على حفظ مرة أخرى.';

  @override
  String get studentAccountDetailsSubtitle =>
      'أدخل البريد الإلكتروني وكلمة المرور لتسجيل دخول الطالب';

  @override
  String get studentAccountCreatedSuccess => 'تم إنشاء حساب الطالب بنجاح';

  @override
  String get studentAccountCreationFailed =>
      'فشل إنشاء حساب الطالب. يرجى المحاولة مرة أخرى.';

  @override
  String get studentCreationUncertain =>
      'حدث خطأ في الشبكة أثناء إنشاء الحساب. تم حفظ بيانات الاعتماد. يرجى التحقق من اتصال الإنترنت والضغط على حفظ مرة أخرى.';

  @override
  String get pendingStudentAccounts => 'حسابات الطلاب المعلقة';

  @override
  String get pendingAccountsSubtitle =>
      'مراجعة وتفعيل حسابات الطلاب المسجلين بواسطة المعلمين';

  @override
  String get approveAccount => 'تفعيل الحساب';

  @override
  String get pending => 'قيد الموافقة';

  @override
  String get studentRegistrationPending =>
      'تم تسجيل الطالب بنجاح. الحساب بانتظار موافقة المسؤول.';

  @override
  String get accountApprovedSuccess =>
      'تمت الموافقة على حساب الطالب وتفعيله بنجاح.';

  @override
  String get accountApprovalFailed =>
      'فشلت الموافقة على حساب الطالب. يرجى المحاولة مرة أخرى.';

  @override
  String get noPendingAccounts => 'لا توجد حسابات طلاب معلقة';

  @override
  String get initialPassword => 'كلمة المرور الأولية';

  @override
  String get enterInitialPassword =>
      'أدخل كلمة المرور الأولية لتسجيل دخول الطالب';

  @override
  String get confirmApproveTitle => 'الموافقة على حساب الطالب';

  @override
  String get studentDetails => 'بيانات الطالب';

  @override
  String get exams => 'الامتحانات';

  @override
  String get manageExams => 'إدارة الامتحانات';

  @override
  String get createExam => 'إضافة امتحان';

  @override
  String get editExam => 'تعديل الامتحان';

  @override
  String get deleteExam => 'حذف الامتحان';

  @override
  String deleteExamConfirmation(String title) {
    return 'هل أنت متأكد من حذف $title؟';
  }

  @override
  String get examTitleEn => 'عنوان الامتحان (بالإنجليزية)';

  @override
  String get examTitleUr => 'عنوان الامتحان (بالأردية)';

  @override
  String get examTitleAr => 'عنوان الامتحان (بالعربية)';

  @override
  String get enterExamTitleEn => 'أدخل عنوان الامتحان بالإنجليزية';

  @override
  String get enterExamTitleUr => 'أدخل عنوان الامتحان بالأردية';

  @override
  String get enterExamTitleAr => 'أدخل عنوان الامتحان بالعربية';

  @override
  String get examType => 'نوع الامتحان';

  @override
  String get academicYear => 'العام الدراسي';

  @override
  String get enterAcademicYear => 'مثال 2026-2027';

  @override
  String get startDate => 'تاريخ البدء';

  @override
  String get endDate => 'تاريخ الانتهاء';

  @override
  String get totalMarks => 'الدرجة الكلية';

  @override
  String get passingMarks => 'درجة النجاح';

  @override
  String get obtainedMarks => 'الدرجة المحصلة';

  @override
  String get marks => 'الدرجات';

  @override
  String get percentage => 'النسبة المئوية';

  @override
  String get grade => 'التقدير';

  @override
  String get passed => 'ناجح';

  @override
  String get failed => 'راسب';

  @override
  String get saveMarks => 'حفظ الدرجات';

  @override
  String get marksSavedSuccess => 'تم حفظ الدرجات بنجاح';

  @override
  String get invalidMarksError =>
      'لا يمكن أن تتجاوز الدرجة المحصلة الدرجة الكلية أو تكون سالبة';

  @override
  String get noExamsFound => 'لم يتم العثور على امتحانات';

  @override
  String get noExamsAvailable => 'لا توجد امتحانات نشطة حالياً';

  @override
  String get selectExam => 'اختر الامتحان';

  @override
  String get selectSubject => 'اختر المادة';

  @override
  String get noStudentsInClass => 'لا يوجد طلاب في هذا الفصل';

  @override
  String get noMarksRecorded => 'لم يتم رصد درجات حتى الآن';

  @override
  String get marksRemarks => 'ملاحظات (اختياري)';

  @override
  String get termExam => 'امتحان فصلي';

  @override
  String get monthlyExam => 'اختبار شهري';

  @override
  String get finalExam => 'امتحان نهائي';

  @override
  String get examAddedSuccess => 'تمت إضافة الامتحان بنجاح';

  @override
  String get examUpdatedSuccess => 'تم تحديث الامتحان بنجاح';

  @override
  String get examDeletedSuccess => 'تم حذف الامتحان بنجاح';

  @override
  String get markAbsent => 'غائب';

  @override
  String get selectExamToViewResults => 'اختر امتحاناً لعرض النتائج';

  @override
  String get search => 'بحث';

  @override
  String get searchExams => 'البحث عن الامتحانات...';

  @override
  String get adminAttendance => 'إدارة الحضور';

  @override
  String get selectSection => 'اختر القسم';

  @override
  String get section => 'القسم';

  @override
  String get allSections => 'جميع الأقسام';

  @override
  String get sectionA => 'القسم أ';

  @override
  String get totalStudents => 'إجمالي الطلاب';

  @override
  String get presentStudents => 'الطلاب الحاضرون';

  @override
  String get absentStudents => 'الطلاب الغائبون';

  @override
  String get leaveStudents => 'في إجازة';

  @override
  String get unmarkedStudents => 'غير مسجل';

  @override
  String get attendanceRate => 'نسبة الحضور';

  @override
  String get all => 'الكل';

  @override
  String get noAttendanceRecords => 'لا توجد سجلات حضور لهذا التاريخ';

  @override
  String get attendanceSummary => 'ملخص الحضور';

  @override
  String get selectDate => 'اختر التاريخ';

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String get noPresentStudents => 'لم يتم العثور على طلاب حاضرين';

  @override
  String get noAbsentStudents => 'لم يتم العثور على طلاب غائبين';

  @override
  String get noLeaveStudents => 'لا يوجد طلاب في إجازة';

  @override
  String get noUnmarkedStudents => 'تم تسجيل حضور جميع الطلاب';

  @override
  String get attendanceReports => 'تقارير الحضور';

  @override
  String get daily => 'يومي';

  @override
  String get monthly => 'شهري';

  @override
  String get yearly => 'سنوي';

  @override
  String get searchStudentPrompt => 'ابحث عن الطالب بالاسم أو رقم القيد...';

  @override
  String get sortHighestFirst => 'أعلى حضور أولاً';

  @override
  String get sortLowestFirst => 'أقل حضور أولاً';

  @override
  String get totalSessions => 'الجلسات المسجلة';

  @override
  String get totalPresent => 'إجمالي الحضور';

  @override
  String get totalAbsent => 'إجمالي الغياب';

  @override
  String get totalLeave => 'إجمالي الإجازات';

  @override
  String get selectMonth => 'اختر الشهر';

  @override
  String get selectYear => 'اختر السنة';

  @override
  String get previousMonth => 'الشهر السابق';

  @override
  String get nextMonth => 'الشهر التالي';

  @override
  String get previousYear => 'السنة السابقة';

  @override
  String get nextYear => 'السنة التالية';

  @override
  String get adminBookProgress => 'إدارة تقدم الكتب';

  @override
  String get progressOverview => 'نظرة عامة على التقدم';

  @override
  String get studentProgress => 'تقدم الطلاب';

  @override
  String get bookWiseProgress => 'التقدم حسب الكتاب';

  @override
  String get classSummary => 'ملخص الفصل';

  @override
  String get averageProgress => 'متوسط التقدم';

  @override
  String get studentsBehind => 'الطلاب المتأخرون';

  @override
  String get onTrack => 'على المسار الصحيح';

  @override
  String get behind => 'متأخر';

  @override
  String get completedLessons => 'الدروس المكتملة';

  @override
  String get remainingLessons => 'الدروس المتبقية';

  @override
  String get totalLessons => 'إجمالي الدروس';

  @override
  String get lessonDetails => 'تفاصيل الدروس';

  @override
  String get noLessonsRecorded => 'لم يتم تسجيل أي تقدم للدروس بعد';

  @override
  String get noBooksAvailable => 'لا توجد كتب أو مواد دراسية متاحة لهذا الفصل';

  @override
  String get selectStudentToViewDetails => 'اختر طالباً لعرض التقدم المفصل';

  @override
  String get studentProgressDetails => 'تفاصيل تقدم الطالب';

  @override
  String get searchStudentsPrompt => 'البحث باسم الطالب أو رقم القيد...';

  @override
  String get allStudents => 'جميع الطلاب';

  @override
  String get behindStudentsOnly => 'المتأخرون فقط';

  @override
  String lessonsCompletedOutOf(String completed, String total) {
    return 'اكتمل $completed من أصل $total درساً';
  }

  @override
  String get zeroLessonsNotice => 'تفاصيل الدروس لم تسجل بعد';

  @override
  String get noStudentsMatchingSearch => 'لا يوجد طلاب مطابقون لبحثك';

  @override
  String progressPercentageLabel(String percentage) {
    return 'التقدم: $percentage%';
  }

  @override
  String get booksCount => 'الكتب';

  @override
  String get close => 'إغلاق';

  @override
  String get adminFeesManagement => 'إدارة الرسوم';

  @override
  String get feeOverview => 'نظرة عامة على الرسوم';

  @override
  String get studentFees => 'رسوم الطلاب';

  @override
  String get totalFees => 'إجمالي الرسوم';

  @override
  String get paidAmount => 'المبلغ المدفوع';

  @override
  String get remainingAmount => 'المبلغ المتبقي';

  @override
  String get paidStudents => 'الطلاب الذين سددوا';

  @override
  String get outstandingStudents => 'الطلاب المتأخرون بالسداد';

  @override
  String get feeStatus => 'حالة الرسوم';

  @override
  String get paid => 'مدفوع';

  @override
  String get partial => 'جزئي';

  @override
  String get unpaid => 'غير مدفوع';

  @override
  String get feeNotSet => 'غير محدد';

  @override
  String get feeStructureNotSet => 'لم يتم تحديد هيكل الرسوم لهذا الطالب';

  @override
  String get noFeeRecordsFound => 'لم يتم العثور على سجلات رسوم لهذا الفصل';

  @override
  String get noPaymentsRecorded => 'لا يوجد سجل مدفوعات مسجل بعد';

  @override
  String get studentFeeDetails => 'تفاصيل رسوم الطالب';

  @override
  String get searchFeesPrompt => 'البحث باسم الطالب أو رقم القيد...';

  @override
  String get paymentHistory => 'سجل المدفوعات';

  @override
  String currencyFormat(String amount) {
    return '$amount ر.ب';
  }

  @override
  String get noStudentsMatchingFeeSearch => 'لا يوجد طلاب مطابقون لبحثك';

  @override
  String recordedPaymentsCount(String count) {
    return 'المدفوعات المسجلة: $count';
  }

  @override
  String get recordPayment => 'تسجيل الدفع';

  @override
  String get enterAmount => 'أدخل المبلغ';

  @override
  String get amount => 'المبلغ';

  @override
  String get selectStudent => 'اختر الطالب';

  @override
  String get paymentRecordedSuccess => 'تم تسجيل الدفع بنجاح';

  @override
  String get paymentRecordFailed => 'فشل تسجيل الدفع';

  @override
  String get invalidAmount => 'يرجى إدخال مبلغ صحيح أكبر من 0';

  @override
  String get pleaseSelectStudent => 'يرجى اختيار طالب';

  @override
  String get teacherLessonProgress => 'تقدم الدروس';

  @override
  String get updateLessonProgress => 'تحديث تقدم الدرس';

  @override
  String get progressUpdatedSuccess => 'تم تحديث تقدم الدرس بنجاح';

  @override
  String get progressUpdateFailed => 'فشل تحديث تقدم الدرس';

  @override
  String get invalidLessonCount =>
      'الدروس المكتملة لا يمكن أن تتجاوز إجمالي الدروس';

  @override
  String get noSubjectsAssigned => 'لا توجد مواد مخصصة لهذا الفصل';

  @override
  String get overallProgress => 'التقدم العام';

  @override
  String get noProgressRecordedYet => 'لم يتم تسجيل أي تقدم بعد';

  @override
  String get totalDays => 'إجمالي الأيام';

  @override
  String get attendanceHistory => 'سجل الحضور';

  @override
  String get noAttendanceHistory => 'لم يتم العثور على سجلات حضور حتى الآن';

  @override
  String get studentNotLinked => 'ملف الطالب غير مرتبط بحسابك';

  @override
  String get overallAttendance => 'نسبة الحضور العامة';

  @override
  String get myFeeHistory => 'سجل الرسوم الخاص بي';

  @override
  String get totalPaid => 'إجمالي المدفوع';

  @override
  String get paymentDate => 'تاريخ الدفع';

  @override
  String get name => 'الاسم';

  @override
  String get role => 'الدور';

  @override
  String get teacherId => 'معرف المعلم';

  @override
  String get studentId => 'معرف الطالب';

  @override
  String get language => 'اللغة';

  @override
  String get notAssigned => 'غير معين';

  @override
  String get security => 'الأمان';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get enterCurrentPassword => 'أدخل كلمة المرور الحالية';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get enterNewPassword => 'أدخل كلمة المرور الجديدة';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get enterConfirmPassword => 'أعد إدخال كلمة المرور الجديدة';

  @override
  String get passwordsDoNotMatch => 'كلمات المرور غير متطابقة';

  @override
  String get passwordChangedSuccess => 'تم تغيير كلمة المرور بنجاح';

  @override
  String get wrongCurrentPassword => 'كلمة المرور الحالية غير صحيحة';

  @override
  String get passwordChangeFailed =>
      'فشل تغيير كلمة المرور. يرجى المحاولة مرة أخرى.';

  @override
  String get requiresRecentLogin =>
      'يرجى تسجيل الخروج وتسجيل الدخول مرة أخرى قبل تغيير كلمة المرور';

  @override
  String get newPasswordSameAsCurrent =>
      'يجب أن تكون كلمة المرور الجديدة مختلفة عن كلمة المرور الحالية';

  @override
  String get monthlyFee => 'الرسوم الشهرية (بي كي آر)';

  @override
  String get enterMonthlyFee => 'أدخل الرسوم الشهرية (اختياري)';

  @override
  String get setMonthlyFee => 'تحديد الرسوم الشهرية';

  @override
  String get invalidFeeAmount => 'يرجى إدخال مبلغ صحيح وغير سالب';

  @override
  String get classFeeUpdatedSuccess => 'تم تحديث الرسوم الشهرية للفصل بنجاح';

  @override
  String get setFee => 'تحديد الرسوم';

  @override
  String get editFee => 'تعديل الرسوم';

  @override
  String get customFee => 'رسوم مخصصة';

  @override
  String get setCustomFee => 'تحديد رسوم مخصصة';

  @override
  String get editCustomFee => 'تعديل الرسوم المخصصة';

  @override
  String get resetToClassFee => 'إعادة التعيين لرسوم الفصل';

  @override
  String classDefaultFee(String amount) {
    return 'رسوم الفصل الافتراضية: $amount';
  }

  @override
  String get customFeeUpdatedSuccess => 'تم تحديث رسوم الطالب بنجاح';

  @override
  String get feeResetSuccess =>
      'تمت إزالة الرسوم المخصصة وإعادة التعيين لرسوم الفصل.';

  @override
  String get feeWaiver => 'إعفاء كامل (100%)';

  @override
  String get allActivities => 'جميع الأنشطة';

  @override
  String get studentRegistration => 'تسجيل طالب';

  @override
  String get feePayment => 'دفع الرسوم';

  @override
  String get lessonProgress => 'تقدم الدروس';

  @override
  String get lessons => 'الدروس';

  @override
  String get noActivitiesFound => 'لم يتم العثور على أي نشاط';

  @override
  String get noActivitiesDescription =>
      'ستظهر هنا التسجيلات والمدفوعات وتحديثات الدروس الأخيرة.';

  @override
  String get failedToLoadActivities => 'فشل تحميل الأنشطة';

  @override
  String get accessDeniedAdminOnly => 'تم رفض الوصول. مطلوب صلاحيات المسؤول.';

  @override
  String get classLabel => 'الفصل';

  @override
  String get superAdmin => 'المسؤول العام';

  @override
  String get superAdminDashboard => 'لوحة تحكم المسؤول العام';

  @override
  String get superAdminPlaceholderMessage =>
      'مرحبًا بك في بوابة المسؤول العام. ميزات إدارة المؤسسات المتعددة ستتوفر قريبًا.';

  @override
  String get manageInstitutions => 'إدارة المؤسسات';

  @override
  String get institutionsTitle => 'المؤسسات';

  @override
  String get searchInstitutions => 'البحث عن المؤسسات بالاسم أو الرمز...';

  @override
  String get noInstitutionsFound => 'لم يتم العثور على مؤسسات';

  @override
  String get noInstitutionsDescription => 'جرّب البحث بكلمة رئيسية مختلفة.';

  @override
  String get noInstitutionsYet => 'لم يتم تسجيل أي مؤسسات بعد.';

  @override
  String get institutionCode => 'الرمز';

  @override
  String get accessDeniedSuperAdminOnly =>
      'تم رفض الوصول. مطلوب صلاحيات المسؤول العام.';

  @override
  String get failedToLoadInstitutions => 'فشل في تحميل المؤسسات';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get back => 'رجوع';

  @override
  String get addInstitution => 'إضافة مؤسسة';

  @override
  String get institutionName => 'اسم المؤسسة';

  @override
  String get institutionNameRequired => 'اسم المؤسسة مطلوب';

  @override
  String get institutionCodeOptional => 'رمز المؤسسة (اختياري)';

  @override
  String get contactEmail => 'البريد الإلكتروني للتواصل';

  @override
  String get contactEmailRequired => 'البريد الإلكتروني للتواصل مطلوب';

  @override
  String get phoneOptional => 'رقم الهاتف (اختياري)';

  @override
  String get institutionCreatedSuccess => 'تمت إضافة المؤسسة بنجاح!';

  @override
  String get failedToCreateInstitution => 'فشل في إضافة المؤسسة';

  @override
  String get saveInstitution => 'حفظ المؤسسة';

  @override
  String get createAdmin => 'إنشاء مسؤول';

  @override
  String get createInstitutionAdmin => 'إنشاء مسؤول المؤسسة';

  @override
  String get adminName => 'اسم المسؤول';

  @override
  String get adminNameRequired => 'اسم المسؤول مطلوب';

  @override
  String get adminEmail => 'البريد الإلكتروني للمسؤول';

  @override
  String get adminEmailRequired => 'البريد الإلكتروني للمسؤول مطلوب';

  @override
  String get adminCreatedSuccess => 'تم إنشاء مسؤول المؤسسة بنجاح!';

  @override
  String get failedToCreateAdmin => 'فشل في إنشاء مسؤول المؤسسة';

  @override
  String get inactiveInstitutionCannotAddAdmin =>
      'لا يمكن إنشاء مسؤول لمؤسسة غير نشطة';

  @override
  String get institutionAdminDescription =>
      'إنشاء حساب مسؤول مخصص لهذه المؤسسة. سيتم تعيين دور \'مسؤول\' للمستخدم مع الوصول الكامل.';

  @override
  String get suspend => 'تعليق';

  @override
  String get activate => 'تنشيط';

  @override
  String get suspendInstitution => 'تعليق المؤسسة';

  @override
  String get activateInstitution => 'تنشيط المؤسسة';

  @override
  String get suspendInstitutionConfirm =>
      'هل أنت متأكد من رغبتك في تعليق هذه المؤسسة؟ سيفقد المستخدمون التابعون لها إمكانية الوصول إلى بيانات المؤسسة فوراً.';

  @override
  String get activateInstitutionConfirm =>
      'هل أنت متأكد من رغبتك في تنشيط هذه المؤسسة؟';

  @override
  String get institutionSuspendedSuccess => 'تم تعليق المؤسسة بنجاح.';

  @override
  String get institutionActivatedSuccess => 'تم تنشيط المؤسسة بنجاح.';

  @override
  String get failedToUpdateInstitutionStatus => 'فشل في تحديث حالة المؤسسة.';

  @override
  String get statusPending => 'قيد الموافقة';

  @override
  String get statusApproved => 'معتمد';

  @override
  String get statusRejected => 'مرفوض';

  @override
  String get approve => 'موافقة';

  @override
  String get reject => 'رفض';

  @override
  String get approveInstitution => 'الموافقة على المؤسسة';

  @override
  String get rejectInstitution => 'رفض المؤسسة';

  @override
  String get approveInstitutionConfirm =>
      'هل أنت متأكد من رغبتك في الموافقة على هذه المؤسسة؟ ستتمكن فوراً من الوصول إلى ميزات النظام.';

  @override
  String get rejectInstitutionConfirm =>
      'هل أنت متأكد من رغبتك في رفض هذه المؤسسة؟ لن يتمكن مستخدموها من الوصول إلى النظام.';

  @override
  String get institutionApprovedSuccess => 'تمت الموافقة على المؤسسة بنجاح.';

  @override
  String get institutionRejectedSuccess => 'تم رفض المؤسسة بنجاح.';

  @override
  String get pendingInstitutions => 'المؤسسات المعلقة';

  @override
  String get pendingSync => 'قيد المزامنة';

  @override
  String get synced => 'تمت المزامنة';

  @override
  String get syncError => 'خطأ في المزامنة';

  @override
  String get syncRejected => 'تم رفض المزامنة من قبل الخادم.';

  @override
  String get noOfflineDataAvailable => 'لا تتوفر بيانات بلا اتصال';

  @override
  String get registerYourInstitution => 'تسجيل مؤسستك';

  @override
  String get registerInstitutionTitle => 'تسجيل مؤسسة جديدة';

  @override
  String get registerInstitutionDescription =>
      'أرسل طلب تسجيل لمدرستك أو جامعتك. بمجرد مراجعته والموافقة عليه من قبل المسؤول العام، سيتم التواصل معك لإكمال الإعداد.';

  @override
  String get contactPerson => 'الشخص المسؤول';

  @override
  String get contactPersonRequired => 'اسم الشخص المسؤول مطلوب';

  @override
  String get addressRequired => 'العنوان الفعلي مطلوب';

  @override
  String get phoneRequired => 'رقم الهاتف مطلوب';

  @override
  String get institutionType => 'نوع المؤسسة';

  @override
  String get madrasa => 'مدرسة دينية';

  @override
  String get school => 'مدرسة عادية';

  @override
  String get submitRegistrationRequest => 'إرسال طلب التسجيل';

  @override
  String get submittingRequest => 'جارٍ الإرسال...';

  @override
  String get requestSubmittedSuccessTitle => 'تم إرسال الطلب بنجاح';

  @override
  String get requestSubmittedSuccessMessage =>
      'تم إرسال طلب التسجيل الخاص بك بنجاح. سيقوم فريقنا بمراجعة طلبك والتواصل معك قريباً.';

  @override
  String get requestSubmissionFailed =>
      'فشل في إرسال الطلب. يرجى المحاولة مرة أخرى.';

  @override
  String get institutionRequests => 'طلبات التسجيل';

  @override
  String get allRequests => 'الكل';

  @override
  String get pendingRequests => 'معلقة';

  @override
  String get approvedRequests => 'معتمدة';

  @override
  String get rejectedRequests => 'مرفوضة';

  @override
  String get noRequestsFound => 'لم يتم العثور على طلبات تسجيل';

  @override
  String get noRequestsDescription =>
      'ستظهر هنا طلبات التسجيل المقدمة من المؤسسات.';

  @override
  String get approveRequestTitle => 'الموافقة على طلب التسجيل';

  @override
  String get approveRequestConfirm =>
      'هل أنت متأكد من رغبتك في الموافقة على هذا الطلب؟ سيتم إنشاء سجل مؤسسة نشط على الفور.';

  @override
  String get rejectRequestTitle => 'رفض طلب التسجيل';

  @override
  String get rejectRequestConfirm => 'هل أنت متأكد من رغبتك في رفض هذا الطلب؟';

  @override
  String get rejectionReasonOptional => 'سبب الرفض (اختياري)';

  @override
  String get requestApprovedSuccess =>
      'تمت الموافقة على الطلب وإنشاء المؤسسة بنجاح.';

  @override
  String get requestRejectedSuccess => 'تم رفض الطلب بنجاح.';

  @override
  String get failedToApproveRequest => 'فشل في الموافقة على الطلب.';

  @override
  String get failedToRejectRequest => 'فشل في رفض الطلب.';

  @override
  String get alreadyApproved => 'تمت الموافقة على هذا الطلب بالفعل.';

  @override
  String get requestDetails => 'تفاصيل الطلب';

  @override
  String get submittedOn => 'تاريخ التقديم';

  @override
  String get dontHaveInstitutionAccount => 'ليس لديك حساب مؤسسة؟';

  @override
  String get registrationSubmittedWaitApproval =>
      'تم إرسال طلب التسجيل. يرجى انتظار الموافقة.';

  @override
  String get ok => 'حسناً';

  @override
  String get accessDenied => 'تم رفض الوصول';

  @override
  String get refresh => 'تحديث';

  @override
  String get classReports => 'تقارير الفصول';

  @override
  String get totalExpected => 'إجمالي المتوقع';

  @override
  String get totalCollected => 'إجمالي المحصل';

  @override
  String get totalOutstanding => 'إجمالي المتبقي';

  @override
  String get collectionRate => 'معدل التحصيل';

  @override
  String get allTime => 'كل الأوقات';

  @override
  String get filterByMonth => 'تصفية حسب الشهر';

  @override
  String get editPayment => 'تعديل الدفعة';

  @override
  String get deletePayment => 'حذف الدفعة';

  @override
  String get deletePaymentConfirm => 'هل أنت متأكد أنك تريد حذف هذه الدفعة؟';

  @override
  String get paymentUpdatedSuccess => 'تم تحديث الدفعة بنجاح';

  @override
  String get paymentDeletedSuccess => 'تم حذف الدفعة بنجاح';

  @override
  String get allClasses => 'جميع الفصول';

  @override
  String get academicCalendar => 'التقويم الأكاديمي';

  @override
  String get academicCalendarSubtitle => 'تكوين العطل الأسبوعية والإجازات';

  @override
  String get weeklyOffDays => 'أيام العطلة الأسبوعية';

  @override
  String get weeklyOffDaysSubtitle => 'حدد الأيام التي تكون فيها المؤسسة مغلقة';

  @override
  String get holidaysAndVacations => 'العطلات والإجازات';

  @override
  String get addHoliday => 'إضافة عطلة / إجازة';

  @override
  String get editHoliday => 'تعديل العطلة / الإجازة';

  @override
  String get deleteHoliday => 'حذف العطلة';

  @override
  String get holidayTitle => 'العنوان';

  @override
  String get holidayTitleHint => 'مثال: عيد الفطر، إجازة الصيف';

  @override
  String get singleDay => 'يوم واحد';

  @override
  String get dateRange => 'نطاق التاريخ';

  @override
  String get noHolidaysConfigured => 'لم يتم تكوين أي عطلات أو إجازات بعد';

  @override
  String get deleteHolidayConfirmation => 'هل أنت متأكد من حذف هذه العطلة؟';

  @override
  String get calendarSavedSuccess => 'تم تحديث التقويم الأكاديمي بنجاح';

  @override
  String get readOnlyCalendarNotice =>
      'تتم إدارة هذا التقويم من قبل إدارة المؤسسة (للعرض فقط)';

  @override
  String get workingDay => 'يوم عمل';

  @override
  String get holiday => 'عطلة';

  @override
  String get offDay => 'يوم عطلة';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get monday => 'الاثنين';

  @override
  String get tuesday => 'الثلاثاء';

  @override
  String get wednesday => 'الأربعاء';

  @override
  String get thursday => 'الخميس';

  @override
  String get friday => 'الجمعة';

  @override
  String get saturday => 'السبت';

  @override
  String get sunday => 'الأحد';

  @override
  String get recordingCompleteness => 'اكتمال التسجيل';

  @override
  String get recordingCompletenessSubtitle => 'نسبة الجلسات المسجلة';

  @override
  String get workingDays => 'أيام العمل';

  @override
  String get notMarked => 'غير مسجل';

  @override
  String get nonWorkingDay => 'يوم عطلة';

  @override
  String get weeklyOffDayNotice => 'هذا اليوم عطلة أسبوعية مجدولة.';

  @override
  String holidayNotice(String title) {
    return 'عطلة: $title';
  }

  @override
  String get noWorkingDaysInRange => 'لا توجد أيام عمل في الفترة المحددة.';

  @override
  String get previousDay => 'اليوم السابق';

  @override
  String get nextDay => 'اليوم التالي';

  @override
  String get notApplicable => 'غير متوفر';

  @override
  String get futureDateAttendanceBlocked =>
      'لا يمكن تسجيل الحضور لتواريخ مستقبلية.';

  @override
  String get holidayAttendanceBlocked =>
      'لا يمكن تسجيل الحضور أثناء العطلات والإجازات.';

  @override
  String get weeklyOffDayAttendanceBlocked =>
      'لا يمكن تسجيل الحضور في أيام العطلة الأسبوعية.';

  @override
  String get calendarNotLoadedNotice =>
      'لم يتم تحميل التقويم الأكاديمي بعد. لا يمكن حفظ الحضور.';

  @override
  String get attendanceUnavailable => 'الحضور غير متاح';

  @override
  String get presenceCoverage => 'تغطية الحضور';

  @override
  String get confirmLogout => 'تأكيد تسجيل الخروج';

  @override
  String get logoutConfirmationMessage => 'هل أنت متأكد أنك تريد تسجيل الخروج؟';

  @override
  String overpaymentNotAllowed(String remaining) {
    return 'المبلغ يتجاوز الرسوم المتبقية وقدرها $remaining.';
  }

  @override
  String get noRemainingFeeDue => 'لا توجد رسوم متبقية مستحقة لهذا الشهر.';

  @override
  String get allTimePaid => 'إجمالي المدفوع';

  @override
  String get feeOverrides => 'تعديلات الرسوم';

  @override
  String get addFeeOverride => 'إضافة تعديل';

  @override
  String get editFeeOverride => 'تعديل التعديل';

  @override
  String get feeCategory => 'فئة الرسوم';

  @override
  String get selectFeeCategory => 'اختر فئة الرسوم';

  @override
  String get noFeeCategoriesFound => 'لم يتم إعداد فئات رسوم بعد.';

  @override
  String get noFeeOverridesYet => 'لا توجد تعديلات فئة لهذا الطالب.';

  @override
  String get customAmountOptional => 'مبلغ مخصص (اختياري)';

  @override
  String get discountAmount => 'مبلغ الخصم';

  @override
  String get fullFeeExemption => 'إعفاء كامل من الرسوم (الرسوم = 0)';

  @override
  String get overrideSavedSuccess => 'تم حفظ تعديل الرسوم بنجاح';

  @override
  String get overrideUpdatedSuccess => 'تم تحديث تعديل الرسوم';

  @override
  String get invalidOverrideInput => 'أدخل مبلغاً صحيحاً غير سالب.';

  @override
  String get manageFeeCategories => 'إدارة فئات الرسوم';

  @override
  String get addFeeCategory => 'إضافة فئة';

  @override
  String get editFeeCategory => 'تعديل الفئة';

  @override
  String get categoryNameEn => 'الاسم (بالإنجليزية)';

  @override
  String get categoryNameUr => 'الاسم (بالأردية)';

  @override
  String get categoryNameAr => 'الاسم (بالعربية)';

  @override
  String get recurringMonthly => 'متكررة شهرياً';

  @override
  String get oneTimeFee => 'مرة واحدة';

  @override
  String get categorySuggestions => 'اقتراحات';

  @override
  String get categorySavedSuccess => 'تم حفظ فئة الرسوم بنجاح';

  @override
  String get categoryUpdatedSuccess => 'تم تحديث فئة الرسوم';

  @override
  String get categoryNameRequired => 'الاسم بالإنجليزية مطلوب';

  @override
  String get customCategory => 'مخصص';

  @override
  String get manageClassFeeStructures => 'إدارة هياكل رسوم الفصول';

  @override
  String get feeStructureSavedSuccess => 'تم حفظ هيكل رسوم الفصل بنجاح';

  @override
  String get feeStructureUpdatedSuccess => 'تم تحديث هيكل رسوم الفصل';

  @override
  String get amountRequired => 'يرجى إدخال مبلغ صحيح غير سالب';

  @override
  String unclassifiedLegacyPaymentsNotice(int count, String amount) {
    return '$count دفعة قديمة غير مصنفة ($amount) — للمراجعة';
  }

  @override
  String get studentAttendanceReport => 'تقرير حضور الطالب';

  @override
  String get reportingPeriod => 'فترة التقرير';

  @override
  String reportPeriodRange(String start, String end) {
    return 'من $start إلى $end';
  }

  @override
  String get dailyAttendanceRecords => 'سجل الحضور اليومي';

  @override
  String get reportDate => 'التاريخ';

  @override
  String get reportDay => 'اليوم';

  @override
  String reportGeneratedOn(String date) {
    return 'تاريخ الإنشاء: $date';
  }

  @override
  String reportPageOf(int current, int total) {
    return 'صفحة $current من $total';
  }

  @override
  String get changePeriod => 'تغيير الفترة';

  @override
  String get shareReport => 'مشاركة التقرير';

  @override
  String get noAttendanceInPeriod =>
      'لا توجد أيام دراسية أو سجلات حضور في هذه الفترة.';

  @override
  String get attendanceReportLoadError =>
      'تعذر تحميل تقرير الحضور. يرجى التحقق من الاتصال والمحاولة مرة أخرى.';

  @override
  String get institutionDetailsUnavailable => 'تعذر تحميل بيانات المؤسسة.';

  @override
  String get studentHasNoClassForReport =>
      'هذا الطالب غير مسجل في أي فصل، لذا لا يمكن إنشاء تقرير الحضور.';

  @override
  String get pdfGenerationError => 'تعذر إنشاء تقرير PDF.';

  @override
  String get reportShareError => 'تعذرت مشاركة التقرير.';

  @override
  String get studentBookProgressReport => 'تقرير تقدم الكتب';

  @override
  String get reportAsOf => 'حتى تاريخ';

  @override
  String get progressSnapshotNote =>
      'يعرض التقدم الحالي كما هو مسجل حتى الوقت المذكور أعلاه؛ وليس تقريرًا عن فترة زمنية.';

  @override
  String get reportTeacherBooksOnly =>
      'يتضمن فقط الكتب المسندة إليك في هذا الفصل.';

  @override
  String get reportBook => 'الكتاب';

  @override
  String get reportProgress => 'التقدم';

  @override
  String get lastUpdated => 'آخر تحديث';

  @override
  String get bookProgressReportLoadError =>
      'تعذر تحميل تقدم الكتب. يرجى التحقق من الاتصال والمحاولة مرة أخرى.';

  @override
  String get studentHasNoClassForProgressReport =>
      'هذا الطالب غير مسجل في أي فصل، لذا لا يمكن إنشاء تقرير التقدم.';

  @override
  String get noAssignedBooksForStudentClass =>
      'لم يتم إسناد أي كتب إليك في فصل هذا الطالب.';

  @override
  String get studentFeeReport => 'تقرير الرسوم';

  @override
  String get reportBillingMonth => 'شهر الفوترة';

  @override
  String get feeReportScopeNote =>
      'تُحتسب الرسوم الشهرية من المدفوعات المسجلة لشهر الفوترة. أما الرسوم لمرة واحدة وإجمالي المدفوع فتُحتسب من جميع المدفوعات في الفصل الحالي.';

  @override
  String get reportFeeType => 'النوع';

  @override
  String get reportClassFee => 'رسوم الفصل';

  @override
  String get reportPayableFee => 'المستحق';

  @override
  String get monthlyTuition => 'الرسوم الشهرية';

  @override
  String get feeReportNoFeeSetup => 'لم يتم تحديد أي رسوم لفصل هذا الطالب.';

  @override
  String get noPaymentsInBillingMonth =>
      'لا توجد مدفوعات مسجلة لشهر الفوترة هذا.';

  @override
  String reportUnclassifiedPaymentsNote(int count, String amount) {
    return '$count من المدفوعات هذا الشهر ($amount) بلا فئة رسوم، وقد احتُسبت ضمن الرسوم الشهرية.';
  }

  @override
  String get studentHasNoClassForFeeReport =>
      'هذا الطالب غير مسجل في أي فصل، لذا لا يمكن إنشاء تقرير الرسوم.';

  @override
  String get feeReportLoadError =>
      'تعذر تحميل سجلات الرسوم. يرجى التحقق من الاتصال والمحاولة مرة أخرى.';

  @override
  String get attendancePdf => 'الحضور PDF';

  @override
  String get bookProgressPdf => 'تقدم الكتب PDF';

  @override
  String get feePdf => 'الرسوم PDF';

  @override
  String get deactivate => 'تعطيل';

  @override
  String get reactivate => 'إعادة التفعيل';

  @override
  String get deletePermanently => 'حذف نهائي';

  @override
  String get deactivateTeacherTitle => 'تعطيل المعلم';

  @override
  String deactivateTeacherConfirmation(String name) {
    return 'سيتم تسجيل خروج $name وسيفقد الوصول إلى جميع الفصول. ستُحفظ سجلات الحضور والدرجات والتقدم، ويمكنك إعادة تفعيل الحساب لاحقًا.';
  }

  @override
  String get teacherDeactivatedSuccess => 'تم تعطيل المعلم';

  @override
  String get deactivateStudentTitle => 'تعطيل الطالب';

  @override
  String deactivateStudentConfirmation(String name) {
    return 'سيتم تسجيل خروج $name ولن يتمكن من استخدام التطبيق. ستُحفظ سجلات الحضور والدرجات والرسوم، ويمكنك إعادة تفعيل الحساب لاحقًا.';
  }

  @override
  String get studentDeactivatedSuccess => 'تم تعطيل الطالب';

  @override
  String get reactivateAccountTitle => 'إعادة تفعيل الحساب';

  @override
  String reactivateAccountConfirmation(String name) {
    return 'هل تريد إعادة تفعيل $name؟ سيتمكن من تسجيل الدخول مرة أخرى.';
  }

  @override
  String get accountReactivatedSuccess => 'تمت إعادة تفعيل الحساب';

  @override
  String get permanentDeleteTitle => 'حذف نهائي';

  @override
  String permanentDeleteWarning(String name) {
    return 'سيؤدي هذا إلى حذف ملف $name وحساب الدخول نهائيًا، ولا يمكن التراجع عنه. لا يمكن حذف الحسابات التي لها سجلات حضور أو درجات أو رسوم أو تقدم؛ أبقها معطلة بدلًا من ذلك.';
  }

  @override
  String typeNameToConfirm(String name) {
    return 'اكتب \"$name\" للتأكيد';
  }

  @override
  String get accountPermanentlyDeletedSuccess => 'تم حذف الحساب نهائيًا';

  @override
  String get accountHasHistoryError =>
      'لهذا الحساب سجلات حضور أو درجات أو رسوم أو تقدم، لذا لا يمكن حذفه نهائيًا. أبقه معطلًا.';

  @override
  String get accountMustBeDeactivatedError => 'عطّل الحساب قبل حذفه نهائيًا.';

  @override
  String get accountNotFoundError => 'الحساب غير موجود في مؤسستك.';

  @override
  String get accountActionFailed =>
      'تعذّر تحديث الحساب. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get deleteMyAccount => 'حذف حسابي';

  @override
  String get deleteMyAccountSubtitle => 'افتح صفحة طلب حذف الحساب في المتصفح';

  @override
  String get deleteAccountPageOpenFailed =>
      'تعذّر فتح صفحة حذف الحساب. افتح muhammadzahidullah.github.io/madrasa_sofa/delete-account في المتصفح.';

  @override
  String get deleteAccountDialogTitle => 'هل تريد حذف حسابك؟';

  @override
  String get deleteAccountDialogMessage =>
      'سيتم إيقاف تسجيل دخولك فورًا وسيتم تسجيل خروجك. سيُكمل مسؤول مؤسستك عملية الحذف، وإلا ستكتمل تلقائيًا خلال 30 يومًا.\n\nسيتم حذف: بيانات تسجيل الدخول، وملفك الشخصي، وبياناتك الشخصية (الاسم، واسم الأب، والهاتف، والعنوان، والبريد الإلكتروني).\n\nتحتفظ مؤسستك بسجلاتها لمدة تصل إلى 5 سنوات، من دون اسمك: سجلات الحضور، والدرجات، والرسوم، وتقدّم الدروس.';

  @override
  String get deleteAccountConfirmCheckbox => 'أفهم أنه لا يمكن التراجع عن ذلك';

  @override
  String get requestDeletion => 'طلب الحذف';

  @override
  String get deletionRequestedTitle => 'تم تقديم طلب الحذف';

  @override
  String get deletionRequestedMessage =>
      'تم استلام طلب حذف حسابك وإيقاف تسجيل دخولك. سيتم الآن تسجيل خروجك.';

  @override
  String get lastAdminDeletionError =>
      'أنت المسؤول النشط الوحيد في هذه المؤسسة. أضف مسؤولًا آخر أولًا، أو تواصل مع الدعم.';

  @override
  String get deletionRequestedReactivateError =>
      'طلب هذا المستخدم حذف حسابه، لذلك لا يمكن إعادة تفعيل الحساب.';

  @override
  String get accountDeletedError => 'تم حذف هذا الحساب ولا يمكن إعادة تفعيله.';

  @override
  String get adminRequestNeedsSuperAdminError =>
      'يتولى المشرف العام معالجة طلبات حذف حسابات المسؤولين.';

  @override
  String get requestNotPendingError => 'تم إكمال هذا الطلب بالفعل.';

  @override
  String get accountDeletionRequests => 'طلبات حذف الحسابات';

  @override
  String get accountDeletionRequestsSubtitle =>
      'راجع طلبات حذف المستخدمين وأكملها';

  @override
  String get noPendingDeletionRequests => 'لا توجد طلبات حذف معلّقة';

  @override
  String deletionRequestedOn(String date) {
    return 'تاريخ الطلب: $date';
  }

  @override
  String deletionDueOn(String date) {
    return 'الحذف التلقائي: $date';
  }

  @override
  String get completeDeletion => 'احذف الآن';

  @override
  String get completeDeletionTitle => 'هل تريد حذف هذا الحساب الآن؟';

  @override
  String completeDeletionMessage(String name) {
    return 'سيتم حذف بيانات تسجيل دخول $name وبياناته الشخصية. تُحفظ سجلات الحضور والدرجات والرسوم من دون الاسم. لا يمكن التراجع عن ذلك.';
  }

  @override
  String get accountDeletionCompleted => 'تم حذف الحساب';
}
