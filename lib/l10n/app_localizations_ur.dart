// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'صفہ ایجوکیشن';

  @override
  String get dashboard => 'ڈیش بورڈ';

  @override
  String get students => 'طلبہ';

  @override
  String get teachers => 'اساتذہ';

  @override
  String get classes => 'کلاسیں';

  @override
  String get attendance => 'حاضری';

  @override
  String get results => 'نتائج';

  @override
  String get books => 'کتابیں';

  @override
  String get fees => 'فیس';

  @override
  String get english => 'انگریزی';

  @override
  String get urdu => 'اردو';

  @override
  String get arabic => 'عربی';

  @override
  String get welcome => 'خوش آمدید';

  @override
  String get signIn => 'سائن ان کریں';

  @override
  String get email => 'ای میل';

  @override
  String get password => 'پاس ورڈ';

  @override
  String get enterEmail => 'ای میل درج کریں';

  @override
  String get enterPassword => 'پاس ورڈ درج کریں';

  @override
  String get invalidEmail => 'غلط ای میل';

  @override
  String get invalidCredentials => 'غلط ای میل یا پاس ورڈ';

  @override
  String get loginFailed => 'لاگ ان ناکام ہو گیا';

  @override
  String get logout => 'لاگ آؤٹ';

  @override
  String get loading => 'لوڈ ہو رہا ہے';

  @override
  String get showPassword => 'پاس ورڈ دکھائیں';

  @override
  String get hidePassword => 'پاس ورڈ چھپائیں';

  @override
  String get admin => 'ایڈمن';

  @override
  String get teacher => 'استاد';

  @override
  String get student => 'طالب علم';

  @override
  String get accountDisabled => 'اکاؤنٹ غیر فعال ہے';

  @override
  String get accountNotConfigured =>
      'اکاؤنٹ پروفائل ترتیب نہیں دی گئی۔ منتظم سے رابطہ کریں۔';

  @override
  String get institutionNotAssigned =>
      'اس اکاؤنٹ کو کوئی ادارہ تفویض نہیں کیا گیا۔ منتظم سے رابطہ کریں۔';

  @override
  String get unknownRole => 'نامعلوم کردار';

  @override
  String get comingSoon => 'جلد آ رہا ہے';

  @override
  String get bookProgress => 'کتاب کی پیشرفت';

  @override
  String get studentHistory => 'طالب علم کی تاریخ';

  @override
  String get myStudents => 'میرے طلبہ';

  @override
  String get myClasses => 'میری کلاسیں';

  @override
  String get takeAttendance => 'حاضری لگائیں';

  @override
  String get enterMarks => 'نمبر درج کریں';

  @override
  String get myAttendance => 'میری حاضری';

  @override
  String get myResults => 'میرے نتائج';

  @override
  String get myProgress => 'میری پیشرفت';

  @override
  String get myHistory => 'میری تاریخ';

  @override
  String get manageTeachers => 'اساتذہ کا انتظام';

  @override
  String get manageStudents => 'طلبہ کا انتظام';

  @override
  String get manageClasses => 'کلاسوں کا انتظام';

  @override
  String get profileFetchFailed =>
      'آپ کا اکاؤنٹ پروفائل لوڈ کرنے سے قاصر۔ براہ کرم دوبارہ کوشش کریں یا منتظم سے رابطہ کریں۔';

  @override
  String get overviewSubtitle => 'آج کے مدرسہ کا جائزہ';

  @override
  String assalamuAlaikum(String name) {
    return 'السلام علیکم، $name';
  }

  @override
  String get totalEnrolled => 'کل طلباء';

  @override
  String get activeTeachers => 'فعال اساتذہ';

  @override
  String get totalClassesSubtitle => 'کل کلاسیں';

  @override
  String get todaysAttendance => 'آج کی حاضری';

  @override
  String get quickActions => 'فوری کارروائیاں';

  @override
  String get viewAll => 'سب دیکھیں';

  @override
  String get addStudent => 'طالب علم شامل کریں';

  @override
  String get addTeacher => 'استاد شامل کریں';

  @override
  String get registerNewStudent => 'نئے طالب علم کو رجسٹر کریں';

  @override
  String get registerNewTeacher => 'نئے استاد کو رجسٹر کریں';

  @override
  String get management => 'انتظامیہ';

  @override
  String get viewManageStudents => 'تمام طلباء دیکھیں اور ان کا نظم کریں';

  @override
  String get viewManageTeachers => 'تمام اساتذہ دیکھیں اور ان کا نظم کریں';

  @override
  String get manageClassesSections => 'کلاسوں اور سیکشنز کا نظم کریں';

  @override
  String get viewManageAttendance => 'حاضری دیکھیں اور اس کا نظم کریں';

  @override
  String get manageExamResults => 'امتحانی نتائج کا نظم کریں';

  @override
  String get trackBookProgress => 'کتاب اور اسباق کی پیشرفت دیکھیں';

  @override
  String get manageFeeRecords => 'فیس کے ریکارڈ کا نظم کریں';

  @override
  String get homeNav => 'ہوم';

  @override
  String get notificationsNav => 'اطلاعات';

  @override
  String get profileNav => 'پروفائل';

  @override
  String get searchStudents => 'نام، والد کا نام، رول نمبر سے تلاش کریں...';

  @override
  String get noStudentsFound => 'کوئی طالب علم نہیں ملا';

  @override
  String get noStudentsYet => 'ابھی تک کوئی طالب علم شامل نہیں کیا گیا';

  @override
  String get errorLoadingStudents => 'طلبہ کو لوڈ کرنے میں ناکامی ہوئی';

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get rollNumber => 'رول نمبر';

  @override
  String get rollNumberPrefix => 'رول نمبر: ';

  @override
  String get fatherName => 'والد کا نام';

  @override
  String get classId => 'کلاس آئی ڈی';

  @override
  String get active => 'فعال';

  @override
  String get inactive => 'غیر فعال';

  @override
  String get edit => 'ترمیم کریں';

  @override
  String get delete => 'حذف کریں';

  @override
  String get phone => 'فون';

  @override
  String get address => 'پتہ';

  @override
  String get addNewStudent => 'نیا طالب علم شامل کریں';

  @override
  String get editStudent => 'طالب علم میں ترمیم کریں';

  @override
  String get studentName => 'طالب علم کا نام';

  @override
  String get enterStudentName => 'طالب علم کا نام درج کریں';

  @override
  String get nameRequired => 'نام ضروری ہے';

  @override
  String get enterFatherName => 'والد کا نام درج کریں';

  @override
  String get fatherNameRequired => 'والد کا نام ضروری ہے';

  @override
  String get enterRollNumber => 'رول نمبر درج کریں';

  @override
  String get rollNumberRequired => 'رول نمبر ضروری ہے';

  @override
  String get enterClassId => 'کلاس آئی ڈی درج کریں';

  @override
  String get classIdRequired => 'کلاس آئی ڈی ضروری ہے';

  @override
  String get enterPhone => 'فون نمبر درج کریں (اختیاری)';

  @override
  String get enterAddress => 'پتہ درج کریں (اختیاری)';

  @override
  String get status => 'حالت';

  @override
  String get saveStudent => 'طالب علم محفوظ کریں';

  @override
  String get updateStudent => 'طالب علم کو اپ ڈیٹ کریں';

  @override
  String get studentAddedSuccess => 'طالب علم کامیابی سے شامل کر دیا گیا';

  @override
  String get studentUpdatedSuccess => 'طالب علم کامیابی سے اپ ڈیٹ ہو گیا';

  @override
  String get studentDeletedSuccess => 'طالب علم کامیابی سے حذف ہو گیا';

  @override
  String get deleteStudentTitle => 'طالب علم کو حذف کریں';

  @override
  String deleteStudentConfirmation(String name) {
    return 'کیا آپ واقعی $name کو حذف کرنا چاہتے ہیں؟ اس عمل کو واپس نہیں لایا جا سکتا۔';
  }

  @override
  String get cancel => 'منسوخ کریں';

  @override
  String get unassignedStudents => 'غیر تفویض شدہ طلبہ';

  @override
  String unassignedStudentsSubtitle(int count) {
    return '$count طلبہ کو کلاس کی ضرورت ہے';
  }

  @override
  String get noClassesFound => 'کوئی کلاس نہیں ملی';

  @override
  String get selectClass => 'کلاس منتخب کریں';

  @override
  String get addClass => 'کلاس شامل کریں';

  @override
  String get editClass => 'کلاس تبدیل کریں';

  @override
  String get deleteClass => 'کلاس حذف کریں';

  @override
  String deleteClassConfirmation(String name) {
    return 'کیا آپ واقعی $name کو حذف کرنا چاہتے ہیں؟ اس عمل کو واپس نہیں لایا جا سکتا۔';
  }

  @override
  String get classNameEn => 'کلاس کا نام (انگریزی)';

  @override
  String get classNameUr => 'کلاس کا نام (اردو)';

  @override
  String get classNameAr => 'کلاس کا نام (عربی)';

  @override
  String get sortOrder => 'ترتیب';

  @override
  String get enterSortOrder => 'ترتیب درج کریں';

  @override
  String cannotDeleteClassWithStudents(int count) {
    return 'اس کلاس کو حذف نہیں کیا جا سکتا کیونکہ اس میں $count طلبہ موجود ہیں۔ پہلے طلبہ کو منتقل کریں یا ہٹائیں۔';
  }

  @override
  String get classAddedSuccess => 'کلاس کامیابی سے شامل ہو گئی';

  @override
  String get classUpdatedSuccess => 'کلاس کامیابی سے اپ ڈیٹ ہو گئی';

  @override
  String get classDeletedSuccess => 'کلاس کامیابی سے حذف ہو گئی';

  @override
  String get fieldRequired => 'یہ خانہ پُر کرنا لازمی ہے';

  @override
  String get invalidNumber => 'براہ کرم درست نمبر درج کریں';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get classRequired => 'کلاس کا انتخاب لازمی ہے';

  @override
  String get noClassesAvailableCreateFirst =>
      'کوئی فعال کلاس دستیاب نہیں ہے۔ براہ کرم پہلے کلاس بنائیں۔';

  @override
  String get searchTeachers => 'نام، والد کا نام، فون، قابلیت سے تلاش کریں...';

  @override
  String get noTeachersFound => 'کوئی استاد نہیں ملا';

  @override
  String get noTeachersYet => 'ابھی تک کوئی استاد شامل نہیں کیا گیا';

  @override
  String get errorLoadingTeachers => 'اساتذہ لوڈ کرنے میں ناکامی';

  @override
  String get teacherName => 'استاد کا نام';

  @override
  String get enterTeacherName => 'استاد کا نام درج کریں';

  @override
  String get addNewTeacher => 'نیا استاد شامل کریں';

  @override
  String get editTeacher => 'استاد کی معلومات میں ترمیم کریں';

  @override
  String get saveTeacher => 'استاد کو محفوظ کریں';

  @override
  String get updateTeacher => 'استاد کی معلومات اپ ڈیٹ کریں';

  @override
  String get teacherAddedSuccess => 'استاد کامیابی سے شامل کر دیا گیا';

  @override
  String get teacherUpdatedSuccess =>
      'استاد کی معلومات کامیابی سے اپ ڈیٹ ہو گئیں';

  @override
  String get teacherDeletedSuccess => 'استاد کامیابی سے حذف کر دیا گیا';

  @override
  String get deleteTeacherTitle => 'استاد کو حذف کریں';

  @override
  String deleteTeacherConfirmation(String name) {
    return 'کیا آپ واقعی $name کو حذف کرنا چاہتے ہیں؟ اس عمل کو واپس نہیں لایا جا سکتا۔';
  }

  @override
  String get qualification => 'قابلیت / اسناد';

  @override
  String get enterQualification => 'قابلیت درج کریں (اختیاری)';

  @override
  String get assignedClasses => 'تفویض کردہ کلاسز';

  @override
  String get noClassesAssigned => 'کوئی کلاس تفویض نہیں';

  @override
  String get selectAssignedClasses => 'اس استاد کے زیر تدریس کلاسز منتخب کریں';

  @override
  String get subjects => 'مضامین';

  @override
  String get viewManageSubjects => 'مضامین دیکھیں اور انتظام کریں';

  @override
  String get addSubject => 'نیا مضمون شامل کریں';

  @override
  String get editSubject => 'مضمون میں ترمیم کریں';

  @override
  String get deleteSubject => 'مضمون حذف کریں';

  @override
  String get deleteSubjectTitle => 'مضمون حذف کریں';

  @override
  String deleteSubjectConfirmation(String name) {
    return 'کیا آپ واقعی $name کو حذف کرنا چاہتے ہیں؟ اس عمل کو واپس نہیں لایا جا سکتا۔';
  }

  @override
  String get subjectNameEn => 'مضمون کا نام (انگریزی)';

  @override
  String get subjectNameUr => 'مضمون کا نام (اردو)';

  @override
  String get subjectNameAr => 'مضمون کا نام (عربی)';

  @override
  String get enterSubjectNameEn => 'انگریزی میں مضمون کا نام درج کریں';

  @override
  String get enterSubjectNameUr => 'اردو میں مضمون کا نام درج کریں';

  @override
  String get enterSubjectNameAr => 'عربی میں مضمون کا نام درج کریں';

  @override
  String get subjectAddedSuccess => 'مضمون کامیابی سے شامل کر دیا گیا';

  @override
  String get subjectUpdatedSuccess =>
      'مضمون کی معلومات کامیابی سے اپ ڈیٹ ہو گئیں';

  @override
  String get subjectDeletedSuccess => 'مضمون کامیابی سے حذف کر دیا گیا';

  @override
  String get searchSubjects => 'مضامین تلاش کریں...';

  @override
  String get noSubjectsFound => 'کوئی مضمون نہیں ملا';

  @override
  String get noSubjectsYet => 'ابھی تک کوئی مضمون شامل نہیں کیا گیا';

  @override
  String get errorLoadingSubjects => 'مضامین لوڈ کرنے میں ناکامی';

  @override
  String get activeStatus => 'فعال حیثیت';

  @override
  String get teachingAssignments => 'تدریسی ذمہ داریاں';

  @override
  String get addAssignment => 'ذمہ داری شامل کریں';

  @override
  String get removeAssignment => 'ذمہ داری ہٹائیں';

  @override
  String get duplicateAssignmentError =>
      'یہ ذمہ داری پہلے سے موجود ہے۔ براہ کرم تبدیل کریں۔';

  @override
  String get noAssignmentsAdded => 'کوئی تدریسی ذمہ داری شامل نہیں کی گئی۔';

  @override
  String get assignment => 'ذمہ داری';

  @override
  String get teacherNotLinked =>
      'استاد کا اکاؤنٹ پروفائل سے منسلک نہیں ہے۔ براہ کرم منتظم سے رابطہ کریں۔';

  @override
  String get teacherProfileNotFound =>
      'استاد کا پروفائل نہیں ملا۔ براہ کرم منتظم سے رابطہ کریں۔';

  @override
  String get teacherAccountInactive =>
      'استاد کا اکاؤنٹ غیر فعال ہے۔ براہ کرم منتظم سے رابطہ کریں۔';

  @override
  String get permissionDenied =>
      'رسائی مسترد کر دی گئی۔ براہ کرم منتظم سے رابطہ کریں۔';

  @override
  String get noClassesAssignedToYou =>
      'آپ کو ابھی تک کوئی کلاس تفویض نہیں کی گئی ہے۔';

  @override
  String get present => 'حاضر';

  @override
  String get absent => 'غیر حاضر';

  @override
  String get leave => 'چھٹی';

  @override
  String get saveAttendance => 'حاضری محفوظ کریں';

  @override
  String get attendanceSavedSuccess => 'حاضری کامیابی سے محفوظ ہو گئی۔';

  @override
  String get markAtLeastOneStudent =>
      'براہ کرم کم از کم ایک طالب علم کی حاضری لگائیں۔';

  @override
  String attendanceDate(String date) {
    return 'حاضری کی تاریخ: $date';
  }

  @override
  String get duplicateTeacherWarningTitle => 'ممکنہ ڈپلیکیٹ استاد';

  @override
  String duplicateTeacherWarningMessage(
    String existingName,
    String existingFatherName,
  ) {
    return 'اس نام کا ایک استاد پہلے سے موجود ہے:\n\nنام: $existingName\nوالد کا نام: $existingFatherName\n\nکیا آپ پھر بھی یہ استاد شامل کرنا چاہتے ہیں؟';
  }

  @override
  String get createAnyway => 'پھر بھی بنائیں';

  @override
  String get accountDetails => 'لاگ ان اکاؤنٹ کی تفصیلات';

  @override
  String get accountDetailsSubtitle =>
      'استاد کے لاگ ان کے لیے ای میل اور پاس ورڈ درج کریں';

  @override
  String get emailAlreadyInUse =>
      'یہ ای میل پہلے سے کسی اور اکاؤنٹ کے زیر استعمال ہے۔';

  @override
  String get weakPassword =>
      'پاس ورڈ بہت کمزور ہے۔ براہ کرم کم از کم 6 حروف استعمال کریں۔';

  @override
  String get teacherAccountCreatedSuccess =>
      'استاد کا اکاؤنٹ کامیابی سے بن گیا';

  @override
  String get teacherAccountCreationFailed =>
      'استاد کا اکاؤنٹ بنانے میں ناکامی ہوئی۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get passwordRequired => 'پاس ورڈ درکار ہے';

  @override
  String get passwordTooShort => 'پاس ورڈ کم از کم 6 حروف کا ہونا چاہیے';

  @override
  String get emailRequired => 'ای میل درکار ہے';

  @override
  String get teacherCreationUncertain =>
      'اکاؤنٹ بناتے وقت نیٹ ورک کا مسئلہ پیش آیا۔ اکاؤنٹ محفوظ کر لیا گیا ہے۔ براہ کرم انٹرنیٹ چیک کر کے دوبارہ محفوظ کریں پر ٹیپ کریں۔';

  @override
  String get studentAccountDetailsSubtitle =>
      'طالب علم کے لاگ ان کے لیے ای میل اور پاس ورڈ درج کریں';

  @override
  String get studentAccountCreatedSuccess =>
      'طالب علم کا اکاؤنٹ کامیابی سے بن گیا';

  @override
  String get studentAccountCreationFailed =>
      'طالب علم کا اکاؤنٹ بنانے میں ناکامی ہوئی۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get studentCreationUncertain =>
      'اکاؤنٹ بناتے وقت نیٹ ورک کا مسئلہ پیش آیا۔ اکاؤنٹ محفوظ کر لیا گیا ہے۔ براہ کرم انٹرنیٹ چیک کر کے دوبارہ محفوظ کریں پر ٹیپ کریں۔';

  @override
  String get pendingStudentAccounts => 'زیر التواء طالب علم اکاؤنٹس';

  @override
  String get pendingAccountsSubtitle =>
      'اساتذہ کی طرف سے شامل کیے گئے طلباء کے اکاؤنٹس کی منظوری';

  @override
  String get approveAccount => 'اکاؤنٹ کی منظوری دیں';

  @override
  String get pending => 'منظوری کا منتظر';

  @override
  String get studentRegistrationPending =>
      'طالب علم کا اندراج ہو گیا۔ اکاؤنٹ ایڈمن کی منظوری کا منتظر ہے۔';

  @override
  String get accountApprovedSuccess =>
      'طالب علم کا اکاؤنٹ کامیابی سے منظور اور فعال کر دیا گیا۔';

  @override
  String get accountApprovalFailed =>
      'طالب علم کا اکاؤنٹ منظور کرنے میں ناکامی ہوئی۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get noPendingAccounts => 'کوئی زیر التواء طالب علم اکاؤنٹ نہیں ہے';

  @override
  String get initialPassword => 'ابتدائی پاس ورڈ';

  @override
  String get enterInitialPassword =>
      'طالب علم کے لاگ ان کے لیے ابتدائی پاس ورڈ درج کریں';

  @override
  String get confirmApproveTitle => 'طالب علم کے اکاؤنٹ کی منظوری';

  @override
  String get studentDetails => 'طالب علم کی تفصیلات';

  @override
  String get exams => 'امتحانات';

  @override
  String get manageExams => 'امتحانات کا انتظام';

  @override
  String get createExam => 'امتحان شامل کریں';

  @override
  String get editExam => 'امتحان میں ترمیم کریں';

  @override
  String get deleteExam => 'امتحان حذف کریں';

  @override
  String deleteExamConfirmation(String title) {
    return 'کیا آپ واقعی $title کو حذف کرنا چاہتے ہیں؟';
  }

  @override
  String get examTitleEn => 'امتحان کا نام (انگریزی)';

  @override
  String get examTitleUr => 'امتحان کا نام (اردو)';

  @override
  String get examTitleAr => 'امتحان کا نام (عربی)';

  @override
  String get enterExamTitleEn => 'انگریزی میں امتحان کا نام درج کریں';

  @override
  String get enterExamTitleUr => 'اردو میں امتحان کا نام درج کریں';

  @override
  String get enterExamTitleAr => 'عربی میں امتحان کا نام درج کریں';

  @override
  String get examType => 'امتحان کی قسم';

  @override
  String get academicYear => 'تعلیمی سال';

  @override
  String get enterAcademicYear => 'مثلاً 2026-2027';

  @override
  String get startDate => 'شروع کی تاریخ';

  @override
  String get endDate => 'اختتام کی تاریخ';

  @override
  String get totalMarks => 'کل نمبر';

  @override
  String get passingMarks => 'کامیابی کے نمبر';

  @override
  String get obtainedMarks => 'حاصل کردہ نمبر';

  @override
  String get marks => 'نمبرات';

  @override
  String get percentage => 'فیصد';

  @override
  String get grade => 'گریڈ';

  @override
  String get passed => 'کامیاب';

  @override
  String get failed => 'ناکام';

  @override
  String get saveMarks => 'نمبرات محفوظ کریں';

  @override
  String get marksSavedSuccess => 'نمبرات کامیابی سے محفوظ ہو گئے';

  @override
  String get invalidMarksError =>
      'حاصل کردہ نمبر کل نمبر سے زیادہ یا منفی نہیں ہو سکتے';

  @override
  String get noExamsFound => 'کوئی امتحان نہیں ملا';

  @override
  String get noExamsAvailable => 'کوئی فعال امتحان دستیاب نہیں ہے';

  @override
  String get selectExam => 'امتحان منتخب کریں';

  @override
  String get selectSubject => 'مضمون منتخب کریں';

  @override
  String get noStudentsInClass => 'اس کلاس میں کوئی طالب علم نہیں ہے';

  @override
  String get noMarksRecorded => 'ابھی تک کوئی نمبرات درج نہیں کیے گئے';

  @override
  String get marksRemarks => 'ریمارکس (اختیاری)';

  @override
  String get termExam => 'سہ ماہی امتحان';

  @override
  String get monthlyExam => 'ماہانہ ٹیسٹ';

  @override
  String get finalExam => 'سالانہ امتحان';

  @override
  String get examAddedSuccess => 'امتحان کامیابی سے شامل کر دیا گیا';

  @override
  String get examUpdatedSuccess => 'امتحان کامیابی سے اپ ڈیٹ ہو گیا';

  @override
  String get examDeletedSuccess => 'امتحان کامیابی سے حذف کر دیا گیا';

  @override
  String get markAbsent => 'غیر حاضر';

  @override
  String get selectExamToViewResults => 'نتائج دیکھنے کے لیے امتحان منتخب کریں';

  @override
  String get search => 'تلاش';

  @override
  String get searchExams => 'امتحانات تلاش کریں...';

  @override
  String get adminAttendance => 'حاضری کا انتظام';

  @override
  String get selectSection => 'سیکشن منتخب کریں';

  @override
  String get section => 'سیکشن';

  @override
  String get allSections => 'تمام سیکشنز';

  @override
  String get sectionA => 'سیکشن اے';

  @override
  String get totalStudents => 'کل طلباء';

  @override
  String get presentStudents => 'حاضر طلباء';

  @override
  String get absentStudents => 'غیر حاضر طلباء';

  @override
  String get leaveStudents => 'رخصت پر';

  @override
  String get unmarkedStudents => 'غیر اندراج شدہ';

  @override
  String get attendanceRate => 'حاضری کی شرح';

  @override
  String get all => 'تمام';

  @override
  String get noAttendanceRecords =>
      'اس تاریخ کا کوئی حاضری ریکارڈ موجود نہیں ہے';

  @override
  String get attendanceSummary => 'حاضری کا خلاصہ';

  @override
  String get selectDate => 'تاریخ منتخب کریں';

  @override
  String get today => 'آج';

  @override
  String get yesterday => 'گزشتہ کل';

  @override
  String get noPresentStudents => 'کوئی حاضر طالب علم نہیں ملا';

  @override
  String get noAbsentStudents => 'کوئی غیر حاضر طالب علم نہیں ملا';

  @override
  String get noLeaveStudents => 'کوئی طالب علم رخصت پر نہیں ہے';

  @override
  String get noUnmarkedStudents => 'تمام طلباء کی حاضری کا اندراج ہو چکا ہے';

  @override
  String get attendanceReports => 'حاضری رپورٹس';

  @override
  String get daily => 'یومیہ';

  @override
  String get monthly => 'ماہانہ';

  @override
  String get yearly => 'سالانہ';

  @override
  String get searchStudentPrompt => 'طالب علم کا نام یا رول نمبر تلاش کریں...';

  @override
  String get sortHighestFirst => 'سب سے زیادہ حاضری پہلے';

  @override
  String get sortLowestFirst => 'سب سے کم حاضری پہلے';

  @override
  String get totalSessions => 'ریکارڈ شدہ دن';

  @override
  String get totalPresent => 'کل حاضر';

  @override
  String get totalAbsent => 'کل غیر حاضر';

  @override
  String get totalLeave => 'کل رخصت';

  @override
  String get selectMonth => 'مہینہ منتخب کریں';

  @override
  String get selectYear => 'سال منتخب کریں';

  @override
  String get previousMonth => 'پچھلا مہینہ';

  @override
  String get nextMonth => 'اگلا مہینہ';

  @override
  String get previousYear => 'پچھلا سال';

  @override
  String get nextYear => 'اگلا سال';

  @override
  String get adminBookProgress => 'کتاب کی پیشرفت کا انتظام';

  @override
  String get progressOverview => 'پیشرفت کا جائزہ';

  @override
  String get studentProgress => 'طلباء کی پیشرفت';

  @override
  String get bookWiseProgress => 'کتاب وار پیشرفت';

  @override
  String get classSummary => 'کلاس کا خلاصہ';

  @override
  String get averageProgress => 'اوسط پیشرفت';

  @override
  String get studentsBehind => 'پیچھے رہ جانے والے طلباء';

  @override
  String get onTrack => 'بر وقت';

  @override
  String get behind => 'پیچھے';

  @override
  String get completedLessons => 'مکمل شدہ اسباق';

  @override
  String get remainingLessons => 'باقی اسباق';

  @override
  String get totalLessons => 'کل اسباق';

  @override
  String get lessonDetails => 'اسباق کی تفصیلات';

  @override
  String get noLessonsRecorded =>
      'ابھی تک اسباق کی کوئی پیشرفت درج نہیں کی گئی';

  @override
  String get noBooksAvailable =>
      'اس کلاس کے لیے کوئی کتب یا مضامین دستیاب نہیں ہیں';

  @override
  String get selectStudentToViewDetails =>
      'تفصیلی پیشرفت دیکھنے کے لیے طالب علم منتخب کریں';

  @override
  String get studentProgressDetails => 'طالب علم کی پیشرفت کی تفصیلات';

  @override
  String get searchStudentsPrompt =>
      'طالب علم کے نام یا رول نمبر سے تلاش کریں...';

  @override
  String get allStudents => 'تمام طلباء';

  @override
  String get behindStudentsOnly => 'صرف پیچھے رہ جانے والے';

  @override
  String lessonsCompletedOutOf(String completed, String total) {
    return '$completed از $total اسباق مکمل';
  }

  @override
  String get zeroLessonsNotice => 'اسباق کی تفصیلات ابھی درج نہیں کی گئیں';

  @override
  String get noStudentsMatchingSearch =>
      'آپ کی تلاش سے مماثل کوئی طالب علم نہیں ملا';

  @override
  String progressPercentageLabel(String percentage) {
    return 'پیشرفت: $percentage%';
  }

  @override
  String get booksCount => 'کتب';

  @override
  String get close => 'بند کریں';

  @override
  String get adminFeesManagement => 'فیس کا انتظام';

  @override
  String get feeOverview => 'فیس کا جائزہ';

  @override
  String get studentFees => 'طلباء کی فیس';

  @override
  String get totalFees => 'کل فیس';

  @override
  String get paidAmount => 'ادا شدہ رقم';

  @override
  String get remainingAmount => 'باقی رقم';

  @override
  String get paidStudents => 'فیس ادا کرنے والے طلباء';

  @override
  String get outstandingStudents => 'واجب الادا فیس والے طلباء';

  @override
  String get feeStatus => 'فیس کی صورتحال';

  @override
  String get paid => 'ادا شدہ';

  @override
  String get partial => 'جزوی';

  @override
  String get unpaid => 'غیر ادا شدہ';

  @override
  String get feeNotSet => 'متعین نہیں';

  @override
  String get feeStructureNotSet =>
      'اس طالب علم کے لیے فیس کا ڈھانچہ متعین نہیں ہے';

  @override
  String get noFeeRecordsFound => 'اس کلاس کے لیے کوئی فیس ریکارڈ نہیں ملا';

  @override
  String get noPaymentsRecorded => 'ابھی تک ادائیگی کی کوئی تاریخ درج نہیں ہے';

  @override
  String get studentFeeDetails => 'طالب علم کی فیس کی تفصیلات';

  @override
  String get searchFeesPrompt => 'طالب علم کے نام یا رول نمبر سے تلاش کریں...';

  @override
  String get paymentHistory => 'ادائیگی کی تفصیلات';

  @override
  String currencyFormat(String amount) {
    return '$amount روپے';
  }

  @override
  String get noStudentsMatchingFeeSearch =>
      'آپ کی تلاش سے مماثل کوئی طالب علم نہیں ملا';

  @override
  String recordedPaymentsCount(String count) {
    return 'درج شدہ ادائیگیاں: $count';
  }

  @override
  String get recordPayment => 'ادائیگی کا اندراج کریں';

  @override
  String get enterAmount => 'رقم درج کریں';

  @override
  String get amount => 'رقم';

  @override
  String get selectStudent => 'طالب علم منتخب کریں';

  @override
  String get paymentRecordedSuccess => 'ادائیگی کامیابی سے محفوظ ہو گئی';

  @override
  String get paymentRecordFailed => 'ادائیگی محفوظ کرنے میں ناکامی';

  @override
  String get invalidAmount => 'براہ کرم 0 سے بڑی درست رقم درج کریں';

  @override
  String get pleaseSelectStudent => 'براہ کرم طالب علم منتخب کریں';

  @override
  String get teacherLessonProgress => 'اسباق کی پیش رفت';

  @override
  String get updateLessonProgress => 'سبق کی پیش رفت اپ ڈیٹ کریں';

  @override
  String get progressUpdatedSuccess =>
      'سبق کی پیش رفت کامیابی سے اپ ڈیٹ ہو گئی';

  @override
  String get progressUpdateFailed => 'سبق کی پیش رفت اپ ڈیٹ کرنے میں ناکامی';

  @override
  String get invalidLessonCount => 'مکمل اسباق کل اسباق سے زیادہ نہیں ہو سکتے';

  @override
  String get noSubjectsAssigned =>
      'اس کلاس کے لیے کوئی مضمون تفویض نہیں کیا گیا';

  @override
  String get overallProgress => 'مجموعی پیش رفت';

  @override
  String get noProgressRecordedYet => 'ابھی تک کوئی پیش رفت درج نہیں کی گئی';

  @override
  String get totalDays => 'کل دن';

  @override
  String get attendanceHistory => 'حاضری کی تفصیلات';

  @override
  String get noAttendanceHistory =>
      'ابھی تک حاضری کا کوئی ریکارڈ موجود نہیں ہے';

  @override
  String get studentNotLinked =>
      'طالب علم کا پروفائل آپ کے اکاؤنٹ سے منسلک نہیں ہے';

  @override
  String get overallAttendance => 'مجموعی حاضری';

  @override
  String get myFeeHistory => 'میری فیس کی تفصیلات';

  @override
  String get totalPaid => 'کل ادا شدہ';

  @override
  String get paymentDate => 'ادائیگی کی تاریخ';

  @override
  String get name => 'نام';

  @override
  String get role => 'کردار';

  @override
  String get teacherId => 'استاد کی شناخت';

  @override
  String get studentId => 'طالب علم کی شناخت';

  @override
  String get language => 'زبان';

  @override
  String get notAssigned => 'تعین نہیں کیا گیا';

  @override
  String get security => 'سیکیورٹی';

  @override
  String get changePassword => 'پاس ورڈ تبدیل کریں';

  @override
  String get currentPassword => 'موجودہ پاس ورڈ';

  @override
  String get enterCurrentPassword => 'موجودہ پاس ورڈ درج کریں';

  @override
  String get newPassword => 'نیا پاس ورڈ';

  @override
  String get enterNewPassword => 'نیا پاس ورڈ درج کریں';

  @override
  String get confirmPassword => 'پاس ورڈ کی تصدیق کریں';

  @override
  String get enterConfirmPassword => 'نیا پاس ورڈ دوبارہ درج کریں';

  @override
  String get passwordsDoNotMatch => 'پاس ورڈ مماثل نہیں ہیں';

  @override
  String get passwordChangedSuccess => 'پاس ورڈ کامیابی سے تبدیل ہو گیا';

  @override
  String get wrongCurrentPassword => 'موجودہ پاس ورڈ غلط ہے';

  @override
  String get passwordChangeFailed =>
      'پاس ورڈ تبدیل کرنے میں ناکامی۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get requiresRecentLogin =>
      'پاس ورڈ تبدیل کرنے سے پہلے براہ کرم لاگ آؤٹ کر کے دوبارہ لاگ ان کریں';

  @override
  String get newPasswordSameAsCurrent =>
      'نیا پاس ورڈ موجودہ پاس ورڈ سے مختلف ہونا چاہیے';

  @override
  String get monthlyFee => 'ماہانہ فیس (روپے)';

  @override
  String get enterMonthlyFee => 'ماہانہ فیس درج کریں (اختیاری)';

  @override
  String get setMonthlyFee => 'ماہانہ فیس مقرر کریں';

  @override
  String get invalidFeeAmount => 'براہ کرم درست اور غیر منفی رقم درج کریں';

  @override
  String get classFeeUpdatedSuccess =>
      'کلاس کی ماہانہ فیس کامیابی سے اپ ڈیٹ ہو گئی';

  @override
  String get setFee => 'فیس مقرر کریں';

  @override
  String get editFee => 'فیس تبدیل کریں';

  @override
  String get customFee => 'مخصوص فیس';

  @override
  String get setCustomFee => 'مخصوص فیس مقرر کریں';

  @override
  String get editCustomFee => 'مخصوص فیس تبدیل کریں';

  @override
  String get resetToClassFee => 'کلاس فیس پر واپس کریں';

  @override
  String classDefaultFee(String amount) {
    return 'کلاس کی اصل فیس: $amount';
  }

  @override
  String get customFeeUpdatedSuccess =>
      'طالب علم کی فیس کامیابی سے اپ ڈیٹ ہو گئی';

  @override
  String get feeResetSuccess =>
      'مخصوص فیس ختم کر دی گئی۔ کلاس فیس پر واپس کر دیا گیا۔';

  @override
  String get feeWaiver => 'مکمل معافی (100%)';

  @override
  String get allActivities => 'تمام سرگرمیاں';

  @override
  String get studentRegistration => 'طالب علم کی رجسٹریشن';

  @override
  String get feePayment => 'فیس کی ادائیگی';

  @override
  String get lessonProgress => 'سبق کی پیش رفت';

  @override
  String get lessons => 'اسباق';

  @override
  String get noActivitiesFound => 'کوئی سرگرمی نہیں ملی';

  @override
  String get noActivitiesDescription =>
      'حالیہ رجسٹریشنز، ادائیگیاں اور اسباق کی اپ ڈیٹس یہاں ظاہر ہوں گی۔';

  @override
  String get failedToLoadActivities => 'سرگرمیاں لوڈ کرنے میں ناکامی';

  @override
  String get accessDeniedAdminOnly => 'رسائی مسترد۔ صرف منتظم کے لیے۔';

  @override
  String get classLabel => 'کلاس';

  @override
  String get superAdmin => 'سپر ایڈمن';

  @override
  String get superAdminDashboard => 'سپر ایڈمن ڈیش بورڈ';

  @override
  String get superAdminPlaceholderMessage =>
      'سپر ایڈمن پورٹل میں خوش آمدید۔ کثیر ادارہ جاتی انتظامی خصوصیات جلد دستیاب ہوں گی۔';

  @override
  String get manageInstitutions => 'اداروں کا انتظام';

  @override
  String get institutionsTitle => 'ادارے';

  @override
  String get searchInstitutions => 'ادارے کے نام یا کوڈ سے تلاش کریں...';

  @override
  String get noInstitutionsFound => 'کوئی ادارہ نہیں ملا';

  @override
  String get noInstitutionsDescription =>
      'کسی مختلف لفظ کے ساتھ تلاش کرنے کی کوشش کریں۔';

  @override
  String get noInstitutionsYet => 'ابھی تک کوئی ادارہ رجسٹر نہیں ہوا ہے۔';

  @override
  String get institutionCode => 'کوڈ';

  @override
  String get accessDeniedSuperAdminOnly => 'رسائی مسترد۔ صرف سپر ایڈمن کے لیے۔';

  @override
  String get failedToLoadInstitutions => 'ادارے لوڈ کرنے میں ناکامی';

  @override
  String get clearSearch => 'تلاش صاف کریں';

  @override
  String get back => 'واپس';

  @override
  String get addInstitution => 'نیا ادارہ شامل کریں';

  @override
  String get institutionName => 'ادارے کا نام';

  @override
  String get institutionNameRequired => 'ادارے کا نام ضروری ہے';

  @override
  String get institutionCodeOptional => 'ادارہ کوڈ (اختیاری)';

  @override
  String get contactEmail => 'رابطہ ای میل';

  @override
  String get contactEmailRequired => 'رابطہ ای میل ضروری ہے';

  @override
  String get phoneOptional => 'فون نمبر (اختیاری)';

  @override
  String get institutionCreatedSuccess => 'ادارہ کامیابی سے شامل کر دیا گیا!';

  @override
  String get failedToCreateInstitution => 'ادارہ شامل کرنے میں ناکامی';

  @override
  String get saveInstitution => 'ادارہ محفوظ کریں';

  @override
  String get createAdmin => 'ایڈمن بنائیں';

  @override
  String get createInstitutionAdmin => 'ادارے کا ایڈمن بنائیں';

  @override
  String get adminName => 'ایڈمن کا نام';

  @override
  String get adminNameRequired => 'ایڈمن کا نام لازمی ہے';

  @override
  String get adminEmail => 'ایڈمن کی ای میل';

  @override
  String get adminEmailRequired => 'ایڈمن کی ای میل لازمی ہے';

  @override
  String get adminCreatedSuccess => 'ادارے کا ایڈمن کامیابی سے بنا دیا گیا!';

  @override
  String get failedToCreateAdmin => 'ادارے کا ایڈمن بنانے میں ناکامی';

  @override
  String get inactiveInstitutionCannotAddAdmin =>
      'غیر فعال ادارے کے لیے ایڈمن نہیں بنایا جا سکتا';

  @override
  String get institutionAdminDescription =>
      'اس ادارے کے لیے مخصوص ایڈمن اکاؤنٹ بنائیں۔ صارف کو \'ایڈمن\' رول تفویض کیا جائے گا۔';

  @override
  String get suspend => 'معطل کریں';

  @override
  String get activate => 'فعال کریں';

  @override
  String get suspendInstitution => 'ادارہ معطل کریں';

  @override
  String get activateInstitution => 'ادارہ فعال کریں';

  @override
  String get suspendInstitutionConfirm =>
      'کیا آپ واقعی اس ادارے کو معطل کرنا چاہتے ہیں؟ اس سے وابستہ صارفین فوری طور پر ادارے کے ڈیٹا تک رسائی سے محروم ہو جائیں گے۔';

  @override
  String get activateInstitutionConfirm =>
      'کیا آپ واقعی اس ادارے کو فعال کرنا چاہتے ہیں؟';

  @override
  String get institutionSuspendedSuccess => 'ادارہ کامیابی سے معطل کر دیا گیا۔';

  @override
  String get institutionActivatedSuccess => 'ادارہ کامیابی سے فعال کر دیا گیا۔';

  @override
  String get failedToUpdateInstitutionStatus =>
      'ادارے کی حیثیت تبدیل کرنے میں ناکامی۔';

  @override
  String get statusPending => 'منظوری زیر التواء';

  @override
  String get statusApproved => 'منظور شدہ';

  @override
  String get statusRejected => 'مسترد شدہ';

  @override
  String get approve => 'منظور کریں';

  @override
  String get reject => 'مسترد کریں';

  @override
  String get approveInstitution => 'ادارہ منظور کریں';

  @override
  String get rejectInstitution => 'ادارہ مسترد کریں';

  @override
  String get approveInstitutionConfirm =>
      'کیا آپ واقعی اس ادارے کو منظور کرنا چاہتے ہیں؟ اسے فوری طور پر نظام کے فیچرز تک رسائی حاصل ہو جائے گی۔';

  @override
  String get rejectInstitutionConfirm =>
      'کیا آپ واقعی اس ادارے کو مسترد کرنا چاہتے ہیں؟ اس کے صارفین سسٹم تک رسائی حاصل نہیں کر سکیں گے۔';

  @override
  String get institutionApprovedSuccess => 'ادارہ کامیابی سے منظور کر لیا گیا۔';

  @override
  String get institutionRejectedSuccess => 'ادارہ کامیابی سے مسترد کر دیا گیا۔';

  @override
  String get pendingInstitutions => 'زیر التواء ادارے';

  @override
  String get pendingSync => 'مطابقت زیر التواء';

  @override
  String get synced => 'مطابقت ہو گئی';

  @override
  String get syncError => 'مطابقت میں خرابی';

  @override
  String get syncRejected => 'سرور کی جانب سے مطابقت مسترد کر دی گئی۔';

  @override
  String get noOfflineDataAvailable => 'کوئی آف لائن ڈیٹا دستیاب نہیں ہے';

  @override
  String get registerYourInstitution => 'اپنا ادارہ رجسٹر کریں';

  @override
  String get registerInstitutionTitle => 'ادارے کی رجسٹریشن';

  @override
  String get registerInstitutionDescription =>
      'اپنے مدرسے یا اسکول کی رجسٹریشن کی درخواست جمع کرائیں۔ سپر ایڈمن کی طرف سے جائزہ اور منظوری کے بعد، سیٹ اپ مکمل کرنے کے لیے آپ سے رابطہ کیا جائے گا۔';

  @override
  String get contactPerson => 'رابطہ کار شخص';

  @override
  String get contactPersonRequired => 'رابطہ کار شخص کا نام لازمی ہے';

  @override
  String get addressRequired => 'ادارے کا پتہ لازمی ہے';

  @override
  String get phoneRequired => 'فون نمبر لازمی ہے';

  @override
  String get institutionType => 'ادارے کی قسم';

  @override
  String get madrasa => 'مدرسہ';

  @override
  String get school => 'اسکول';

  @override
  String get submitRegistrationRequest => 'درخواست جمع کرائیں';

  @override
  String get submittingRequest => 'جمع کرائی جا رہی ہے...';

  @override
  String get requestSubmittedSuccessTitle => 'درخواست جمع ہو گئی';

  @override
  String get requestSubmittedSuccessMessage =>
      'آپ کی رجسٹریشن کی درخواست کامیابی کے ساتھ جمع ہو گئی ہے۔ ہماری ٹیم جائزہ لے کر جلد ہی آپ سے رابطہ کرے گی۔';

  @override
  String get requestSubmissionFailed =>
      'درخواست جمع کرانے میں ناکامی۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get institutionRequests => 'رجسٹریشن کی درخواستیں';

  @override
  String get allRequests => 'تمام';

  @override
  String get pendingRequests => 'زیر التواء';

  @override
  String get approvedRequests => 'منظور شدہ';

  @override
  String get rejectedRequests => 'مسترد شدہ';

  @override
  String get noRequestsFound => 'کوئی رجسٹریشن درخواست نہیں ملی';

  @override
  String get noRequestsDescription =>
      'اداروں کی جانب سے جمع کرائی گئی رجسٹریشن کی درخواستیں یہاں نظر آئیں گی۔';

  @override
  String get approveRequestTitle => 'رجسٹریشن کی درخواست منظور کریں';

  @override
  String get approveRequestConfirm =>
      'کیا آپ واقعی اس درخواست کو منظور کرنا چاہتے ہیں؟ ایک فعال ادارے کا ریکارڈ فوری طور پر بن جائے گا۔';

  @override
  String get rejectRequestTitle => 'رجسٹریشن کی درخواست مسترد کریں';

  @override
  String get rejectRequestConfirm =>
      'کیا آپ واقعی اس درخواست کو مسترد کرنا چاہتے ہیں؟';

  @override
  String get rejectionReasonOptional => 'مسترد کرنے کی وجہ (اختیاری)';

  @override
  String get requestApprovedSuccess =>
      'درخواست منظور کر لی گئی اور ادارہ کامیابی سے شامل کر دیا گیا۔';

  @override
  String get requestRejectedSuccess => 'درخواست کامیابی سے مسترد کر دی گئی۔';

  @override
  String get failedToApproveRequest => 'درخواست منظور کرنے میں ناکامی۔';

  @override
  String get failedToRejectRequest => 'درخواست مسترد کرنے میں ناکامی۔';

  @override
  String get alreadyApproved => 'یہ درخواست پہلے ہی منظور کی جا چکی ہے۔';

  @override
  String get requestDetails => 'درخواست کی تفصیلات';

  @override
  String get submittedOn => 'جمع کرانے کی تاریخ';

  @override
  String get dontHaveInstitutionAccount =>
      'کیا آپ کے پاس ادارے کا اکاؤنٹ نہیں ہے؟';

  @override
  String get registrationSubmittedWaitApproval =>
      'رجسٹریشن جمع ہو گئی۔ براہ کرم منظوری کا انتظار کریں۔';

  @override
  String get ok => 'ٹھیک ہے';

  @override
  String get accessDenied => 'رسائی مسترد کر دی گئی';

  @override
  String get refresh => 'تازہ کریں';

  @override
  String get classReports => 'کلاس وار رپورٹس';

  @override
  String get totalExpected => 'کل متوقع فیس';

  @override
  String get totalCollected => 'کل وصول شدہ';

  @override
  String get totalOutstanding => 'کل واجب الادا';

  @override
  String get collectionRate => 'وصولی کی شرح';

  @override
  String get allTime => 'ہمہ وقت';

  @override
  String get filterByMonth => 'ماہانہ فلٹر';

  @override
  String get editPayment => 'ادائیگی میں ترمیم کریں';

  @override
  String get deletePayment => 'ادائیگی حذف کریں';

  @override
  String get deletePaymentConfirm =>
      'کیا آپ واقعی یہ ادائیگی حذف کرنا چاہتے ہیں؟';

  @override
  String get paymentUpdatedSuccess => 'ادائیگی کامیابی سے اپ ڈیٹ ہو گئی';

  @override
  String get paymentDeletedSuccess => 'ادائیگی کامیابی سے حذف ہو گئی';

  @override
  String get allClasses => 'تمام کلاسز';

  @override
  String get academicCalendar => 'تعلیمی کیلنڈر';

  @override
  String get academicCalendarSubtitle =>
      'ہفتہ وار تعطیلات اور چھٹیاں ترتیب دیں';

  @override
  String get weeklyOffDays => 'ہفتہ وار تعطیلات';

  @override
  String get weeklyOffDaysSubtitle => 'وہ دن منتخب کریں جب ادارہ بند رہتا ہے';

  @override
  String get holidaysAndVacations => 'تعطیلات اور چھٹیاں';

  @override
  String get addHoliday => 'چھٹی / تعطیل شامل کریں';

  @override
  String get editHoliday => 'چھٹی / تعطیل میں ترمیم کریں';

  @override
  String get deleteHoliday => 'چھٹی حذف کریں';

  @override
  String get holidayTitle => 'عنوان';

  @override
  String get holidayTitleHint => 'مثلاً عید الفطر، گرمیوں کی چھٹیاں';

  @override
  String get singleDay => 'ایک دن';

  @override
  String get dateRange => 'تاریخ کی حد';

  @override
  String get noHolidaysConfigured =>
      'ابھی تک کوئی چھٹی یا تعطیل شامل نہیں کی گئی';

  @override
  String get deleteHolidayConfirmation =>
      'کیا آپ واقعی اس چھٹی کو حذف کرنا چاہتے ہیں؟';

  @override
  String get calendarSavedSuccess => 'تعلیمی کیلنڈر کامیابی سے محفوظ ہو گیا';

  @override
  String get readOnlyCalendarNotice =>
      'یہ کیلنڈر ادارہ کے ایڈمن کے زیر انتظام ہے (صرف دیکھنے کے لیے)';

  @override
  String get workingDay => 'کام کا دن';

  @override
  String get holiday => 'چھٹی';

  @override
  String get offDay => 'تعطیل';

  @override
  String get saveChanges => 'تبدیلیاں محفوظ کریں';

  @override
  String get monday => 'پیر';

  @override
  String get tuesday => 'منگل';

  @override
  String get wednesday => 'بدھ';

  @override
  String get thursday => 'جمعرات';

  @override
  String get friday => 'جمعہ';

  @override
  String get saturday => 'ہفتہ';

  @override
  String get sunday => 'اتوار';

  @override
  String get recordingCompleteness => 'ریکارڈنگ تکمیل';

  @override
  String get recordingCompletenessSubtitle =>
      'ریکارڈ شدہ تدریسی سیشنز کا تناسب';

  @override
  String get workingDays => 'تدریسی دن';

  @override
  String get notMarked => 'غیر نشان زدہ';

  @override
  String get nonWorkingDay => 'غیر تدریسی دن';

  @override
  String get weeklyOffDayNotice => 'یہ دن ہفتہ وار تعطیل کا دن ہے۔';

  @override
  String holidayNotice(String title) {
    return 'چھٹی: $title';
  }

  @override
  String get noWorkingDaysInRange => 'منتخب مدت میں کوئی تدریسی دن نہیں ہے۔';

  @override
  String get previousDay => 'پچھلا دن';

  @override
  String get nextDay => 'اگلا دن';

  @override
  String get notApplicable => 'لا لاگو';

  @override
  String get futureDateAttendanceBlocked =>
      'مستقبل کی تاریخوں کے لیے حاضری کا اندراج نہیں کیا جا سکتا۔';

  @override
  String get holidayAttendanceBlocked =>
      'چھٹیوں اور تعطیلات کے دوران حاضری کا اندراج نہیں کیا جا سکتا۔';

  @override
  String get weeklyOffDayAttendanceBlocked =>
      'ہفتہ وار تعطیل کے دن حاضری کا اندراج نہیں کیا جا سکتا۔';

  @override
  String get calendarNotLoadedNotice =>
      'تعلیمی کیلنڈر ابھی تک لوڈ نہیں ہوا ہے۔ حاضری محفوظ نہیں کی جا سکتی۔';

  @override
  String get attendanceUnavailable => 'حاضری دستیاب نہیں ہے';

  @override
  String get presenceCoverage => 'حاضری کی کوریج';

  @override
  String get confirmLogout => 'لاگ آؤٹ کی تصدیق';

  @override
  String get logoutConfirmationMessage =>
      'کیا آپ واقعی لاگ آؤٹ کرنا چاہتے ہیں؟';

  @override
  String overpaymentNotAllowed(String remaining) {
    return 'ادائیگی باقی فیس $remaining سے زیادہ ہے۔';
  }

  @override
  String get noRemainingFeeDue => 'اس مہینے کی کوئی فیس باقی نہیں ہے۔';

  @override
  String get allTimePaid => 'کل ادا شدہ';

  @override
  String get feeOverrides => 'فیس میں خصوصی تبدیلیاں';

  @override
  String get addFeeOverride => 'نئی تبدیلی شامل کریں';

  @override
  String get editFeeOverride => 'تبدیلی میں ترمیم کریں';

  @override
  String get feeCategory => 'فیس کی قسم';

  @override
  String get selectFeeCategory => 'فیس کی قسم منتخب کریں';

  @override
  String get noFeeCategoriesFound =>
      'ابھی تک کوئی فیس کی قسم مقرر نہیں کی گئی۔';

  @override
  String get noFeeOverridesYet =>
      'اس طالب علم کے لیے کوئی خصوصی تبدیلی مقرر نہیں ہے۔';

  @override
  String get customAmountOptional => 'مخصوص رقم (اختیاری)';

  @override
  String get discountAmount => 'رعایت کی رقم';

  @override
  String get fullFeeExemption => 'مکمل فیس معافی (فیس = 0)';

  @override
  String get overrideSavedSuccess => 'فیس کی تبدیلی کامیابی سے محفوظ ہو گئی';

  @override
  String get overrideUpdatedSuccess => 'فیس کی تبدیلی اپ ڈیٹ ہو گئی';

  @override
  String get invalidOverrideInput => 'درست غیر منفی رقم درج کریں۔';

  @override
  String get manageFeeCategories => 'فیس کی اقسام کا انتظام';

  @override
  String get addFeeCategory => 'نئی قسم شامل کریں';

  @override
  String get editFeeCategory => 'قسم میں ترمیم کریں';

  @override
  String get categoryNameEn => 'نام (انگریزی)';

  @override
  String get categoryNameUr => 'نام (اردو)';

  @override
  String get categoryNameAr => 'نام (عربی)';

  @override
  String get recurringMonthly => 'ماہانہ بار بار';

  @override
  String get oneTimeFee => 'یک وقتی';

  @override
  String get categorySuggestions => 'تجاویز';

  @override
  String get categorySavedSuccess => 'فیس کی قسم کامیابی سے محفوظ ہو گئی';

  @override
  String get categoryUpdatedSuccess => 'فیس کی قسم اپ ڈیٹ ہو گئی';

  @override
  String get categoryNameRequired => 'انگریزی نام ضروری ہے';

  @override
  String get customCategory => 'حسبِ ضرورت';

  @override
  String get manageClassFeeStructures => 'کلاس فیس ڈھانچے کا انتظام';

  @override
  String get feeStructureSavedSuccess =>
      'کلاس فیس ڈھانچہ کامیابی سے محفوظ ہو گیا';

  @override
  String get feeStructureUpdatedSuccess => 'کلاس فیس ڈھانچہ اپ ڈیٹ ہو گیا';

  @override
  String get amountRequired => 'براہ کرم درست غیر منفی رقم درج کریں';

  @override
  String unclassifiedLegacyPaymentsNotice(int count, String amount) {
    return '$count غیر درجہ بند پرانی ادائیگی(اں) ($amount) — جائزہ لیں';
  }

  @override
  String get studentAttendanceReport => 'طالب علم کی حاضری رپورٹ';

  @override
  String get reportingPeriod => 'رپورٹ کی مدت';

  @override
  String reportPeriodRange(String start, String end) {
    return '$start تا $end';
  }

  @override
  String get dailyAttendanceRecords => 'روزانہ حاضری کا ریکارڈ';

  @override
  String get reportDate => 'تاریخ';

  @override
  String get reportDay => 'دن';

  @override
  String reportGeneratedOn(String date) {
    return 'تیاری کی تاریخ: $date';
  }

  @override
  String reportPageOf(int current, int total) {
    return 'صفحہ $current از $total';
  }

  @override
  String get changePeriod => 'مدت تبدیل کریں';

  @override
  String get shareReport => 'رپورٹ شیئر کریں';

  @override
  String get noAttendanceInPeriod =>
      'اس مدت میں کوئی تعلیمی دن یا حاضری کا ریکارڈ موجود نہیں۔';

  @override
  String get attendanceReportLoadError =>
      'حاضری رپورٹ لوڈ نہیں ہو سکی۔ براہ کرم اپنا کنکشن چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get institutionDetailsUnavailable =>
      'ادارے کی تفصیلات لوڈ نہیں ہو سکیں۔';

  @override
  String get studentHasNoClassForReport =>
      'یہ طالب علم کسی کلاس میں شامل نہیں، اس لیے حاضری رپورٹ نہیں بنائی جا سکتی۔';

  @override
  String get pdfGenerationError => 'پی ڈی ایف رپورٹ تیار نہیں ہو سکی۔';

  @override
  String get reportShareError => 'رپورٹ شیئر نہیں ہو سکی۔';

  @override
  String get studentBookProgressReport => 'کتابوں کی پیشرفت کی رپورٹ';

  @override
  String get reportAsOf => 'بتاریخ';

  @override
  String get progressSnapshotNote =>
      'یہ اوپر دیے گئے وقت تک درج شدہ موجودہ پیشرفت ہے؛ یہ کسی مدت کی رپورٹ نہیں۔';

  @override
  String get reportTeacherBooksOnly =>
      'اس میں صرف وہ کتابیں شامل ہیں جو اس کلاس میں آپ کو تفویض کی گئی ہیں۔';

  @override
  String get reportBook => 'کتاب';

  @override
  String get reportProgress => 'پیشرفت';

  @override
  String get lastUpdated => 'آخری تازہ کاری';

  @override
  String get bookProgressReportLoadError =>
      'کتابوں کی پیشرفت لوڈ نہیں ہو سکی۔ براہ کرم اپنا کنکشن چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get studentHasNoClassForProgressReport =>
      'یہ طالب علم کسی کلاس میں شامل نہیں، اس لیے پیشرفت رپورٹ نہیں بنائی جا سکتی۔';

  @override
  String get noAssignedBooksForStudentClass =>
      'اس طالب علم کی کلاس میں آپ کو کوئی کتاب تفویض نہیں کی گئی۔';

  @override
  String get studentFeeReport => 'فیس رپورٹ';

  @override
  String get reportBillingMonth => 'بلنگ کا مہینہ';

  @override
  String get feeReportScopeNote =>
      'ماہانہ فیس میں بلنگ کے مہینے کے لیے درج ادائیگیاں شامل ہیں۔ یک مشت فیس اور کل ادا شدہ رقم میں موجودہ کلاس کی تمام ادائیگیاں شامل ہیں۔';

  @override
  String get reportFeeType => 'قسم';

  @override
  String get reportClassFee => 'کلاس فیس';

  @override
  String get reportPayableFee => 'قابل ادائیگی';

  @override
  String get monthlyTuition => 'ماہانہ فیس';

  @override
  String get feeReportNoFeeSetup =>
      'اس طالب علم کی کلاس کے لیے کوئی فیس مقرر نہیں۔';

  @override
  String get noPaymentsInBillingMonth =>
      'اس بلنگ کے مہینے کے لیے کوئی ادائیگی درج نہیں۔';

  @override
  String reportUnclassifiedPaymentsNote(int count, String amount) {
    return 'اس مہینے کی $count ادائیگی ($amount) کی کوئی فیس قسم نہیں، اس لیے انہیں ماہانہ فیس میں شمار کیا گیا ہے۔';
  }

  @override
  String get studentHasNoClassForFeeReport =>
      'یہ طالب علم کسی کلاس میں شامل نہیں، اس لیے فیس رپورٹ نہیں بنائی جا سکتی۔';

  @override
  String get feeReportLoadError =>
      'فیس کا ریکارڈ لوڈ نہیں ہو سکا۔ براہ کرم اپنا کنکشن چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get attendancePdf => 'حاضری PDF';

  @override
  String get bookProgressPdf => 'کتابوں کی پیشرفت PDF';

  @override
  String get feePdf => 'فیس PDF';

  @override
  String get deactivate => 'غیر فعال کریں';

  @override
  String get reactivate => 'دوبارہ فعال کریں';

  @override
  String get deletePermanently => 'مستقل طور پر حذف کریں';

  @override
  String get deactivateTeacherTitle => 'استاد کو غیر فعال کریں';

  @override
  String deactivateTeacherConfirmation(String name) {
    return '$name کو سائن آؤٹ کر دیا جائے گا اور تمام کلاسوں تک رسائی ختم ہو جائے گی۔ ان کی حاضری، نمبرات اور پیش رفت کا ریکارڈ محفوظ رہے گا، اور آپ بعد میں اکاؤنٹ دوبارہ فعال کر سکتے ہیں۔';
  }

  @override
  String get teacherDeactivatedSuccess => 'استاد کو غیر فعال کر دیا گیا';

  @override
  String get deactivateStudentTitle => 'طالب علم کو غیر فعال کریں';

  @override
  String deactivateStudentConfirmation(String name) {
    return '$name کو سائن آؤٹ کر دیا جائے گا اور وہ ایپ استعمال نہیں کر سکیں گے۔ حاضری، نمبرات اور فیس کا ریکارڈ محفوظ رہے گا، اور آپ بعد میں اکاؤنٹ دوبارہ فعال کر سکتے ہیں۔';
  }

  @override
  String get studentDeactivatedSuccess => 'طالب علم کو غیر فعال کر دیا گیا';

  @override
  String get reactivateAccountTitle => 'اکاؤنٹ دوبارہ فعال کریں';

  @override
  String reactivateAccountConfirmation(String name) {
    return 'کیا $name کو دوبارہ فعال کرنا ہے؟ وہ دوبارہ سائن اِن کر سکیں گے۔';
  }

  @override
  String get accountReactivatedSuccess => 'اکاؤنٹ دوبارہ فعال کر دیا گیا';

  @override
  String get permanentDeleteTitle => 'مستقل طور پر حذف کریں';

  @override
  String permanentDeleteWarning(String name) {
    return 'اس سے $name کا پروفائل اور لاگ اِن مستقل طور پر حذف ہو جائے گا۔ اس عمل کو واپس نہیں لایا جا سکتا۔ جن اکاؤنٹس کا حاضری، نمبرات، فیس یا پیش رفت کا ریکارڈ موجود ہو انہیں حذف نہیں کیا جا سکتا؛ انہیں غیر فعال ہی رہنے دیں۔';
  }

  @override
  String typeNameToConfirm(String name) {
    return 'تصدیق کے لیے \"$name\" لکھیں';
  }

  @override
  String get accountPermanentlyDeletedSuccess =>
      'اکاؤنٹ مستقل طور پر حذف کر دیا گیا';

  @override
  String get accountHasHistoryError =>
      'اس اکاؤنٹ کا حاضری، نمبرات، فیس یا پیش رفت کا ریکارڈ موجود ہے، اس لیے اسے مستقل طور پر حذف نہیں کیا جا سکتا۔ اسے غیر فعال ہی رہنے دیں۔';

  @override
  String get accountMustBeDeactivatedError =>
      'مستقل طور پر حذف کرنے سے پہلے اکاؤنٹ کو غیر فعال کریں۔';

  @override
  String get accountNotFoundError => 'یہ اکاؤنٹ آپ کے ادارے میں موجود نہیں۔';

  @override
  String get accountActionFailed =>
      'اکاؤنٹ اپ ڈیٹ نہیں ہو سکا۔ اپنا انٹرنیٹ کنکشن چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get deleteMyAccount => 'میرا اکاؤنٹ حذف کریں';

  @override
  String get deleteMyAccountSubtitle =>
      'اکاؤنٹ حذف کرنے کی درخواست کا صفحہ اپنے براؤزر میں کھولیں';

  @override
  String get deleteAccountPageOpenFailed =>
      'اکاؤنٹ حذف کرنے کا صفحہ نہیں کھل سکا۔ اپنے براؤزر میں muhammadzahidullah.github.io/madrasa_sofa/delete-account کھولیں۔';

  @override
  String get deleteAccountDialogTitle =>
      'کیا آپ اپنا اکاؤنٹ حذف کرنا چاہتے ہیں؟';

  @override
  String get deleteAccountDialogMessage =>
      'آپ کا سائن اِن فوراً بند کر دیا جائے گا اور آپ سائن آؤٹ ہو جائیں گے۔ آپ کے ادارے کا ایڈمن حذف کرنے کا عمل مکمل کرے گا، ورنہ یہ 30 دن کے اندر خود بخود مکمل ہو جائے گا۔\n\nحذف ہوگا: آپ کا لاگ اِن، آپ کا یوزر پروفائل اور آپ کی ذاتی معلومات (نام، والد کا نام، فون، پتہ اور ای میل)۔\n\nآپ کا ادارہ اپنے ریکارڈ کے لیے زیادہ سے زیادہ 5 سال تک، آپ کے نام کے بغیر، محفوظ رکھے گا: حاضری، نمبرات، فیس اور سبق کی پیش رفت کا ریکارڈ۔';

  @override
  String get deleteAccountConfirmCheckbox =>
      'میں سمجھتا/سمجھتی ہوں کہ اسے واپس نہیں لیا جا سکتا';

  @override
  String get requestDeletion => 'حذف کرنے کی درخواست دیں';

  @override
  String get deletionRequestedTitle => 'حذف کرنے کی درخواست موصول ہو گئی';

  @override
  String get deletionRequestedMessage =>
      'آپ کے اکاؤنٹ کو حذف کرنے کی درخواست موصول ہو گئی ہے اور آپ کا سائن اِن بند کر دیا گیا ہے۔ اب آپ سائن آؤٹ ہو جائیں گے۔';

  @override
  String get lastAdminDeletionError =>
      'آپ اس ادارے کے واحد فعال ایڈمن ہیں۔ پہلے کوئی دوسرا ایڈمن شامل کریں یا سپورٹ سے رابطہ کریں۔';

  @override
  String get deletionRequestedReactivateError =>
      'اس صارف نے اکاؤنٹ حذف کرنے کی درخواست دی ہے، اس لیے اسے دوبارہ فعال نہیں کیا جا سکتا۔';

  @override
  String get accountDeletedError =>
      'یہ اکاؤنٹ حذف ہو چکا ہے اور اسے دوبارہ فعال نہیں کیا جا سکتا۔';

  @override
  String get adminRequestNeedsSuperAdminError =>
      'ایڈمن اکاؤنٹس کی حذف کرنے کی درخواستیں سپر ایڈمن نمٹاتے ہیں۔';

  @override
  String get requestNotPendingError => 'یہ درخواست پہلے ہی مکمل ہو چکی ہے۔';

  @override
  String get accountDeletionRequests => 'اکاؤنٹ حذف کرنے کی درخواستیں';

  @override
  String get accountDeletionRequestsSubtitle =>
      'صارفین کی حذف کرنے کی درخواستیں دیکھیں اور مکمل کریں';

  @override
  String get noPendingDeletionRequests =>
      'حذف کرنے کی کوئی زیرِ التوا درخواست نہیں';

  @override
  String deletionRequestedOn(String date) {
    return 'درخواست کی تاریخ: $date';
  }

  @override
  String deletionDueOn(String date) {
    return 'خودکار حذف: $date';
  }

  @override
  String get completeDeletion => 'ابھی حذف کریں';

  @override
  String get completeDeletionTitle => 'کیا یہ اکاؤنٹ ابھی حذف کرنا ہے؟';

  @override
  String completeDeletionMessage(String name) {
    return '$name کا لاگ اِن اور ذاتی معلومات حذف کر دی جائیں گی۔ حاضری، نمبرات اور فیس کا ریکارڈ نام کے بغیر محفوظ رہے گا۔ اسے واپس نہیں لیا جا سکتا۔';
  }

  @override
  String get accountDeletionCompleted => 'اکاؤنٹ حذف ہو گیا';
}
