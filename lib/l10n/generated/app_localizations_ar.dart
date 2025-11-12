// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'EduAssist';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get emailHint => 'البريد الإلكتروني';

  @override
  String get passwordHint => 'كلمة المرور';

  @override
  String get loginButton => 'دخول';

  @override
  String get createAccountLink => 'ليس لديك حساب؟ إنشاء حساب جديد';

  @override
  String get signupTitle => 'إنشاء حساب جديد';

  @override
  String get nameHint => 'الاسم بالكامل';

  @override
  String get confirmPasswordHint => 'تأكيد كلمة المرور';

  @override
  String get signupButton => 'إنشاء حساب';

  @override
  String get haveAccountLink => 'لديك حساب بالفعل؟ تسجيل الدخول';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get theme => 'المظهر';

  @override
  String get themeLight => 'فاتح (نهاري)';

  @override
  String get themeDark => 'داكن (ليلي)';

  @override
  String get themeSystem => 'افتراضي (حسب النظام)';

  @override
  String get themeConfirmTitle => 'تأكيد تغيير المظهر';

  @override
  String get themeConfirmContent =>
      'تطبيق هذا التغيير يتطلب إعادة تشغيل التطبيق. هل أنت موافق؟';

  @override
  String get themeConfirmLater => 'لاحقاً';

  @override
  String get themeConfirmNow => 'إعادة تشغيل الآن';

  @override
  String get themeSaved => 'تم الحفظ. سيتم التطبيق عند إعادة تشغيل التطبيق.';

  @override
  String get colorTitle => 'اللون الأساسي';

  @override
  String get colorChoose => 'اختر لون التطبيق';

  @override
  String get securityTitle => 'الأمان';

  @override
  String get securityChangeEmail => 'تغيير البريد الإلكتروني';

  @override
  String get securityChangePassword => 'تغيير كلمة المرور';

  @override
  String get privacyTitle => 'الخصوصية';

  @override
  String get privacyDurationTitle => 'مدة عرض الأرقام';

  @override
  String privacyDurationSubtitle(String seconds) {
    return 'إخفاء تلقائي بعد $seconds ثواني';
  }

  @override
  String get duration3Seconds => '3 ثواني (سريع)';

  @override
  String get duration5Seconds => '5 ثواني (متوسط)';

  @override
  String get duration10Seconds => '10 ثواني (بطئ)';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabGroups => 'المجموعات';

  @override
  String get tabAllStudents => 'كل الطلاب';

  @override
  String get tabFinancials => 'الماليات';

  @override
  String get homeUpcomingClass => 'الحصة التالية';

  @override
  String get homeNoUpcomingClass => 'لا توجد حصص قادمة';

  @override
  String get homeClassNow => 'جارٍ الآن...';

  @override
  String get homeOverview => 'نظرة عامة';

  @override
  String get homeQuickActions => 'إجراءات سريعة';

  @override
  String get homeGroupsTotal => 'إجمالي المجموعات';

  @override
  String get homeStudentsTotal => 'إجمالي الطلاب';

  @override
  String get homeActionAttendance => 'تسجيل الحضور';

  @override
  String get homeActionGrades => 'إضافة درجات';

  @override
  String get homeActionSchedule => 'جدول الحصص';

  @override
  String get homeActionPayment => 'إضافة دفعة';

  @override
  String get groupsSearchHint => 'بحث بالاسم...';

  @override
  String get groupsNoGroups => 'لا توجد مجموعات. أضف واحدة الآن!';

  @override
  String get groupsAddTitle => 'إضافة مجموعة جديدة';

  @override
  String get groupsEditTitle => 'تعديل المجموعة';

  @override
  String get groupsNameLabel => 'اسم المجموعة';

  @override
  String get groupsNameValidator => 'الرجاء إدخال اسم للمجموعة';

  @override
  String groupsStudentCount(String count) {
    return 'عدد الطلاب: $count';
  }

  @override
  String get studentsNoResults => 'لا توجد نتائج مطابقة';

  @override
  String get drawerMyProfile => 'ملفي الشخصي';

  @override
  String get drawerSettings => 'الإعدادات';

  @override
  String get drawerAllStudents => 'كل الطلاب';

  @override
  String get drawerContactUs => 'تواصل معنا';

  @override
  String get drawerRateApp => 'تقييم التطبيق';

  @override
  String get drawerLogout => 'تسجيل الخروج';

  @override
  String get studentProfileTitle => 'ملف الطالب';

  @override
  String get studentProfileEdit => 'تعديل بيانات الطالب';

  @override
  String get profileTabInfo => 'البيانات';

  @override
  String get profileTabGrades => 'الدرجات';

  @override
  String get profileTabPayments => 'الماليات';

  @override
  String get profileTabAttendance => 'الغياب';

  @override
  String get infoLevel => 'المستوى';

  @override
  String get infoGroup => 'المجموعة';

  @override
  String get infoStudentPhone => 'هاتف الطالب';

  @override
  String get infoParentPhone => 'هاتف ولي الأمر';

  @override
  String get infoNoValue => 'لا يوجد';

  @override
  String get contactCall => 'اتصال';

  @override
  String get contactWhatsApp => 'واتساب';

  @override
  String get gradesNoGrades => 'لا توجد درجات مسجلة.';

  @override
  String get paymentsNoPayments => 'لا توجد دفعات مسجلة.';

  @override
  String get attendanceNoRecords => 'لا توجد سجلات حضور لهذه المجموعة.';

  @override
  String get attendanceAllPresent => 'الطالب حاضر في جميع الحصص المسجلة.';

  @override
  String get attendanceStatusAbsent => 'غايب';

  @override
  String get attendanceStatusLate => 'متأخر';

  @override
  String get attendanceStatusExcused => 'إذن';

  @override
  String get attendanceStatusOther => 'غير مسجل';

  @override
  String get deleteConfirmTitle => 'تأكيد الحذف';

  @override
  String deleteConfirmContent(String item) {
    return 'هل أنت متأكد من حذف $item؟';
  }

  @override
  String get deleteButtonDelete => 'حذف';

  @override
  String get cancelButton => 'إلغاء';

  @override
  String get editButton => 'تعديل';

  @override
  String get test => 'اختبار';

  @override
  String paymentAmount(String amount) {
    return '$amount جنيه';
  }

  @override
  String get errorCannotCall => 'لا يمكن إجراء الاتصال';

  @override
  String get errorCannotOpenWhatsApp =>
      'لا يمكن فتح واتساب. تأكد إنه مثبت على جهازك.';

  @override
  String get errorWrongPassword => 'كلمة المرور الحالية خاطئة.';

  @override
  String get errorEmailInUse => 'هذا البريد مستخدم بالفعل.';

  @override
  String get errorInvalidEmail => 'صيغة البريد الإلكتروني غير صالحة.';

  @override
  String get errorWeakPassword => 'كلمة المرور الجديدة ضعيفة جداً.';

  @override
  String get errorPasswordMismatch => 'كلمتا المرور الجديدتان غير متطابقتين.';

  @override
  String get errorGeneric => 'حدث خطأ غير متوقع.';

  @override
  String get errorUserNotFound => 'المستخدم غير مسجل';

  @override
  String get errorNetwork => 'خطأ في الشبكة، جارٍ إعادة المحاولة...';

  @override
  String get errorSaving => 'خطأ في الحفظ';

  @override
  String get errorLoadingGroups => 'خطأ في تحميل المجموعات';

  @override
  String get errorLoadingStudents => 'خطأ في تحميل الطلاب';

  @override
  String get errorNoGroupData => 'خطأ: بيانات المجموعة غير متوفرة.';

  @override
  String get verifyEmailTitle => 'التحقق من البريد الإلكتروني';

  @override
  String get verifyEmailSent => 'تم إرسال رسالة تحقق إلى بريدك.';

  @override
  String get verifyEmailInstructions =>
      'الرجاء فتح بريدك الإلكتروني والضغط على الرابط لإكمال التسجيل.';

  @override
  String get verifyEmailListening => 'جارٍ الاستماع للتحقق...';

  @override
  String get verifyEmailButtonResend => 'إعادة إرسال الإيميل';

  @override
  String get verifyEmailButtonVerified => 'لقد قمت بالتحقق، اضغط هنا';

  @override
  String get verifyEmailResentSuccess => 'تم إرسال إيميل تحقق جديد';

  @override
  String get verifyEmailNotVerified =>
      'لم يتم التحقق بعد. الرجاء فتح الإيميل أولاً.';

  @override
  String get verifyEmailLogout => 'تسجيل الخروج';

  @override
  String get changeEmailTitle => 'تغيير البريد الإلكتروني';

  @override
  String get changeEmailNewLabel => 'البريد الإلكتروني الجديد';

  @override
  String get changeEmailCurrentPassword => 'كلمة المرور الحالية (للتأكيد)';

  @override
  String get changeEmailSuccess =>
      'تم تغيير الإيميل. الرجاء التحقق من بريدك الجديد.';

  @override
  String get changeEmailErrorPassword => 'أدخل كلمة المرور الحالية';

  @override
  String get changePasswordTitle => 'تغيير كلمة المرور';

  @override
  String get changePasswordCurrentLabel => 'كلمة المرور الحالية';

  @override
  String get changePasswordNewLabel => 'كلمة المرور الجديدة';

  @override
  String get changePasswordConfirmLabel => 'تأكيد كلمة المرور الجديدة';

  @override
  String get changePasswordSuccess => 'تم تغيير كلمة المرور بنجاح!';

  @override
  String get changePasswordErrorShort => 'يجب أن تكون 6 أحرف على الأقل';

  @override
  String get changePasswordErrorConfirm => 'أدخل كلمة المرور مرة أخرى';

  @override
  String get saveButton => 'حفظ';

  @override
  String get addButton => 'إضافة';

  @override
  String get editSaveButton => 'حفظ التعديلات';

  @override
  String get confirmSaveButton => 'تأكيد وحفظ';

  @override
  String get closeButton => 'إغلاق';

  @override
  String get studentFormTitleAdd => 'إضافة طالب جديد';

  @override
  String get studentFormTitleEdit => 'تعديل بيانات الطالب';

  @override
  String get studentFormNameHint => 'اسم الطالب بالكامل';

  @override
  String get studentFormNameValidator => 'الرجاء إدخال الاسم';

  @override
  String get studentFormPhoneHint => 'رقم هاتف الطالب (اختياري)';

  @override
  String get studentFormParentPhoneHint => 'رقم هاتف ولي الأمر';

  @override
  String get studentFormParentPhoneValidator => 'الرجاء إدخال رقم ولي الأمر';

  @override
  String get studentFormStageHint => 'اختر المرحلة';

  @override
  String get studentFormStageValidator => 'اختر المرحلة';

  @override
  String get studentFormGradeHint => 'اختر الصف';

  @override
  String get studentFormGradeValidator => 'اختر الصف';

  @override
  String studentFormGroupLabel(String groupName) {
    return 'المجموعة: $groupName';
  }

  @override
  String get gradeFormTitleAdd => 'إضافة درجة لاختبار';

  @override
  String get gradeFormTitleEdit => 'تعديل الدرجة';

  @override
  String get gradeFormTestNameHint => 'اسم الاختبار (اختياري)';

  @override
  String get gradeFormStudentGradeHint => 'درجة الطالب';

  @override
  String get gradeFormStudentGradeValidator => 'أدخل الدرجة';

  @override
  String get gradeFormTotalGradeHint => 'الدرجة الكلية';

  @override
  String get gradeFormTotalGradeValidator => 'أدخل الإجمالي';

  @override
  String gradeFormEsteemLabel(String esteem) {
    return 'التقدير: $esteem';
  }

  @override
  String get gradeFormEsteemError => 'خطأ!';

  @override
  String get gradeFormEsteemExcellent => 'ممتاز';

  @override
  String get gradeFormEsteemVeryGood => 'جيد جداً';

  @override
  String get gradeFormEsteemGood => 'جيد';

  @override
  String get gradeFormEsteemPass => 'مقبول';

  @override
  String get gradeFormEsteemWeak => 'ضعيف';

  @override
  String get gradeFormErrorInvalid => 'الرجاء إدخال درجات صحيحة';

  @override
  String get gradeFormSuccess => 'تم حفظ الدرجة بنجاح!';

  @override
  String get errorSelectGroupStudent => 'الرجاء اختيار المجموعة والطالب';

  @override
  String get gradeFormSelectGroupHint => '1. اختر المجموعة';

  @override
  String get gradeFormSelectGroupValidator => 'اختر مجموعة';

  @override
  String get gradeFormSelectStudentHint => '2. اختر الطالب';

  @override
  String get gradeFormSelectStudentValidator => 'اختر طالب';

  @override
  String get scheduleTitle => 'الجدول';

  @override
  String get scheduleTabToday => 'حصص اليوم';

  @override
  String get scheduleTabWeek => 'جدول الأسبوع';

  @override
  String get scheduleNoClasses => 'لا توجد حصص مجدولة لهذا اليوم.';

  @override
  String get scheduleFormTitleAdd => 'إضافة حصة جديدة';

  @override
  String get scheduleFormTitleEdit => 'تعديل الحصة';

  @override
  String get scheduleFormClassTitle => 'عنوان الحصة';

  @override
  String get scheduleFormClassTitleHint => 'عنوان الحصة (أو اسم المجموعة)';

  @override
  String get scheduleFormClassTitleValidator => 'الرجاء إدخال عنوان';

  @override
  String get scheduleFormGroup => 'المجموعة';

  @override
  String get scheduleFormTime => 'التوقيت';

  @override
  String get scheduleFormDate => 'التاريخ';

  @override
  String get scheduleFormStartTime => 'وقت البداية';

  @override
  String get scheduleFormEndTime => 'وقت النهاية';

  @override
  String scheduleFormDuration(String duration) {
    return 'المدة: $duration';
  }

  @override
  String get scheduleFormErrorTime =>
      'خطأ: وقت النهاية يجب أن يكون بعد وقت البداية';

  @override
  String get scheduleFormErrorConflict =>
      'خطأ: يوجد تضارب في المواعيد مع حصة أخرى.';

  @override
  String get scheduleFormErrorFillFields =>
      'الرجاء ملء جميع حقول الوقت والتاريخ';

  @override
  String get scheduleFormDayOfWeek => 'اختر اليوم';

  @override
  String get paymentFormTitleAdd => 'إضافة دفعة مالية';

  @override
  String get paymentFormTitleEdit => 'تعديل الدفعة';

  @override
  String get paymentFormAmountHint => '3. المبلغ المدفوع (بالجنيه)';

  @override
  String get paymentFormAmountValidator => 'أدخل المبلغ';

  @override
  String get paymentFormDateLabel => '4. تاريخ الدفع';

  @override
  String get paymentFormErrorAmount => 'الرجاء إدخال مبلغ صحيح';

  @override
  String get paymentFormSuccess => 'تم حفظ الدفعة بنجاح!';

  @override
  String get attendanceTitle => 'تسجيل الحضور';

  @override
  String get attendanceSelectGroup => 'اختر المجموعة لعرض الطلاب';

  @override
  String get attendanceNoStudents => 'لا يوجد طلاب في هذه المجموعة.';

  @override
  String get attendancePresent => 'حاضر';

  @override
  String get attendanceAbsent => 'غايب';

  @override
  String get attendanceLate => 'متأخر';

  @override
  String get attendanceExcused => 'إذن';

  @override
  String get attendanceSaveTooltip => 'حفظ';

  @override
  String get attendanceSaveSuccess => 'تم حفظ الحضور بنجاح!';

  @override
  String get financialLogTitle => 'السجل المالي التفصيلي';

  @override
  String financialLogTotal(String total) {
    return 'الإجمالي: $total ج';
  }

  @override
  String get financialLogLast50 => 'آخر 50 عملية';

  @override
  String get financialLogNoPayments => 'لا توجد دفعات في هذه الفترة.';

  @override
  String get financialLogChangePeriod => 'تغيير الفترة';

  @override
  String financialsMonthlyTotal(String month) {
    return 'إجمالي الدخل (شهر $month)';
  }

  @override
  String financialsTotalCurrency(String total) {
    return '$total جنيه';
  }

  @override
  String get financialsDetailedLog => 'سجل تفصيلي';

  @override
  String get teacherProfileTitle => 'الملف الشخصي';

  @override
  String get teacherProfileEditTitle => 'تعديل الملف الشخصي';

  @override
  String get teacherProfileEditTooltip => 'تعديل ملفي الشخصي';

  @override
  String get teacherProfileErrorNotFound =>
      'خطأ: لم يتم العثور على بيانات المستخدم.';

  @override
  String get teacherProfilePhone => 'رقم الهاتف';

  @override
  String get teacherProfileBio => 'المدرسة / نبذة';

  @override
  String get teacherProfileBioHint =>
      'المدرسة / نبذة (مثل: مدرس رياضيات ثانوي)';

  @override
  String get teacherProfileSaveSuccess => 'تم حفظ التعديلات';

  @override
  String get teacherProfileInfoNotSet => 'لم يتم الإدخال';

  @override
  String get aboutTitle => 'عن التطبيق';

  @override
  String get aboutAppVersion => 'إصدار التطبيق';

  @override
  String get aboutCheckForUpdates => 'البحث عن تحديثات';

  @override
  String get aboutChecking => 'جارٍ البحث...';

  @override
  String get aboutNoUpdate => 'أنت على أحدث إصدار.';

  @override
  String get updateTitle => 'تحديث جديد متوفر!';

  @override
  String get updateContent =>
      'يوجد إصدار أحدث من التطبيق. هل تريد تحميله الآن؟';

  @override
  String get updateButton => 'تحديث الآن';

  @override
  String downloadStatusDownloading(String progress) {
    return 'جارٍ التحميل... $progress%';
  }

  @override
  String get downloadStatusComplete => 'اكتمل التحميل. جارٍ فتح المثبت...';

  @override
  String get downloadError => 'فشل تحميل التحديث';

  @override
  String get aboutAppContent =>
      'تطبيق EduAssist هو مساعدك الذكي لإدارة شؤون الطلاب، المجموعات، الحضور، الدرجات، والماليات بكفاءة عالية. تم التطوير بواسطة EduAssist.';

  @override
  String get contactPhone => '01027645327';

  @override
  String get daySat => 'السبت';

  @override
  String get daySun => 'الأحد';

  @override
  String get dayMon => 'الاثنين';

  @override
  String get dayTue => 'الثلاثاء';

  @override
  String get dayWed => 'الأربعاء';

  @override
  String get dayThu => 'الخميس';

  @override
  String get dayFri => 'الجمعة';
}
