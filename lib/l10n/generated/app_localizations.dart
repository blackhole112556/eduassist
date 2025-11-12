import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'EduAssist'**
  String get appName;

  /// No description provided for @loginTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginTitle;

  /// No description provided for @emailHint.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get emailHint;

  /// No description provided for @passwordHint.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get passwordHint;

  /// No description provided for @loginButton.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get loginButton;

  /// No description provided for @createAccountLink.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟ إنشاء حساب جديد'**
  String get createAccountLink;

  /// No description provided for @signupTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب جديد'**
  String get signupTitle;

  /// No description provided for @nameHint.
  ///
  /// In ar, this message translates to:
  /// **'الاسم بالكامل'**
  String get nameHint;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور'**
  String get confirmPasswordHint;

  /// No description provided for @signupButton.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get signupButton;

  /// No description provided for @haveAccountLink.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب بالفعل؟ تسجيل الدخول'**
  String get haveAccountLink;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get theme;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح (نهاري)'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن (ليلي)'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'افتراضي (حسب النظام)'**
  String get themeSystem;

  /// No description provided for @themeConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد تغيير المظهر'**
  String get themeConfirmTitle;

  /// No description provided for @themeConfirmContent.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق هذا التغيير يتطلب إعادة تشغيل التطبيق. هل أنت موافق؟'**
  String get themeConfirmContent;

  /// No description provided for @themeConfirmLater.
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get themeConfirmLater;

  /// No description provided for @themeConfirmNow.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تشغيل الآن'**
  String get themeConfirmNow;

  /// No description provided for @themeSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم الحفظ. سيتم التطبيق عند إعادة تشغيل التطبيق.'**
  String get themeSaved;

  /// No description provided for @colorTitle.
  ///
  /// In ar, this message translates to:
  /// **'اللون الأساسي'**
  String get colorTitle;

  /// No description provided for @colorChoose.
  ///
  /// In ar, this message translates to:
  /// **'اختر لون التطبيق'**
  String get colorChoose;

  /// No description provided for @securityTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأمان'**
  String get securityTitle;

  /// No description provided for @securityChangeEmail.
  ///
  /// In ar, this message translates to:
  /// **'تغيير البريد الإلكتروني'**
  String get securityChangeEmail;

  /// No description provided for @securityChangePassword.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة المرور'**
  String get securityChangePassword;

  /// No description provided for @privacyTitle.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية'**
  String get privacyTitle;

  /// No description provided for @privacyDurationTitle.
  ///
  /// In ar, this message translates to:
  /// **'مدة عرض الأرقام'**
  String get privacyDurationTitle;

  /// No description provided for @privacyDurationSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء تلقائي بعد {seconds} ثواني'**
  String privacyDurationSubtitle(String seconds);

  /// No description provided for @duration3Seconds.
  ///
  /// In ar, this message translates to:
  /// **'3 ثواني (سريع)'**
  String get duration3Seconds;

  /// No description provided for @duration5Seconds.
  ///
  /// In ar, this message translates to:
  /// **'5 ثواني (متوسط)'**
  String get duration5Seconds;

  /// No description provided for @duration10Seconds.
  ///
  /// In ar, this message translates to:
  /// **'10 ثواني (بطئ)'**
  String get duration10Seconds;

  /// No description provided for @tabHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get tabHome;

  /// No description provided for @tabGroups.
  ///
  /// In ar, this message translates to:
  /// **'المجموعات'**
  String get tabGroups;

  /// No description provided for @tabAllStudents.
  ///
  /// In ar, this message translates to:
  /// **'كل الطلاب'**
  String get tabAllStudents;

  /// No description provided for @tabFinancials.
  ///
  /// In ar, this message translates to:
  /// **'الماليات'**
  String get tabFinancials;

  /// No description provided for @homeUpcomingClass.
  ///
  /// In ar, this message translates to:
  /// **'الحصة التالية'**
  String get homeUpcomingClass;

  /// No description provided for @homeNoUpcomingClass.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حصص قادمة'**
  String get homeNoUpcomingClass;

  /// No description provided for @homeClassNow.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الآن...'**
  String get homeClassNow;

  /// No description provided for @homeOverview.
  ///
  /// In ar, this message translates to:
  /// **'نظرة عامة'**
  String get homeOverview;

  /// No description provided for @homeQuickActions.
  ///
  /// In ar, this message translates to:
  /// **'إجراءات سريعة'**
  String get homeQuickActions;

  /// No description provided for @homeGroupsTotal.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المجموعات'**
  String get homeGroupsTotal;

  /// No description provided for @homeStudentsTotal.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الطلاب'**
  String get homeStudentsTotal;

  /// No description provided for @homeActionAttendance.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الحضور'**
  String get homeActionAttendance;

  /// No description provided for @homeActionGrades.
  ///
  /// In ar, this message translates to:
  /// **'إضافة درجات'**
  String get homeActionGrades;

  /// No description provided for @homeActionSchedule.
  ///
  /// In ar, this message translates to:
  /// **'جدول الحصص'**
  String get homeActionSchedule;

  /// No description provided for @homeActionPayment.
  ///
  /// In ar, this message translates to:
  /// **'إضافة دفعة'**
  String get homeActionPayment;

  /// No description provided for @groupsSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'بحث بالاسم...'**
  String get groupsSearchHint;

  /// No description provided for @groupsNoGroups.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مجموعات. أضف واحدة الآن!'**
  String get groupsNoGroups;

  /// No description provided for @groupsAddTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مجموعة جديدة'**
  String get groupsAddTitle;

  /// No description provided for @groupsEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المجموعة'**
  String get groupsEditTitle;

  /// No description provided for @groupsNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم المجموعة'**
  String get groupsNameLabel;

  /// No description provided for @groupsNameValidator.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء إدخال اسم للمجموعة'**
  String get groupsNameValidator;

  /// No description provided for @groupsStudentCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الطلاب: {count}'**
  String groupsStudentCount(String count);

  /// No description provided for @studentsNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج مطابقة'**
  String get studentsNoResults;

  /// No description provided for @drawerMyProfile.
  ///
  /// In ar, this message translates to:
  /// **'ملفي الشخصي'**
  String get drawerMyProfile;

  /// No description provided for @drawerSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get drawerSettings;

  /// No description provided for @drawerAllStudents.
  ///
  /// In ar, this message translates to:
  /// **'كل الطلاب'**
  String get drawerAllStudents;

  /// No description provided for @drawerContactUs.
  ///
  /// In ar, this message translates to:
  /// **'تواصل معنا'**
  String get drawerContactUs;

  /// No description provided for @drawerRateApp.
  ///
  /// In ar, this message translates to:
  /// **'تقييم التطبيق'**
  String get drawerRateApp;

  /// No description provided for @drawerLogout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get drawerLogout;

  /// No description provided for @studentProfileTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملف الطالب'**
  String get studentProfileTitle;

  /// No description provided for @studentProfileEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بيانات الطالب'**
  String get studentProfileEdit;

  /// No description provided for @profileTabInfo.
  ///
  /// In ar, this message translates to:
  /// **'البيانات'**
  String get profileTabInfo;

  /// No description provided for @profileTabGrades.
  ///
  /// In ar, this message translates to:
  /// **'الدرجات'**
  String get profileTabGrades;

  /// No description provided for @profileTabPayments.
  ///
  /// In ar, this message translates to:
  /// **'الماليات'**
  String get profileTabPayments;

  /// No description provided for @profileTabAttendance.
  ///
  /// In ar, this message translates to:
  /// **'الغياب'**
  String get profileTabAttendance;

  /// No description provided for @infoLevel.
  ///
  /// In ar, this message translates to:
  /// **'المستوى'**
  String get infoLevel;

  /// No description provided for @infoGroup.
  ///
  /// In ar, this message translates to:
  /// **'المجموعة'**
  String get infoGroup;

  /// No description provided for @infoStudentPhone.
  ///
  /// In ar, this message translates to:
  /// **'هاتف الطالب'**
  String get infoStudentPhone;

  /// No description provided for @infoParentPhone.
  ///
  /// In ar, this message translates to:
  /// **'هاتف ولي الأمر'**
  String get infoParentPhone;

  /// No description provided for @infoNoValue.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد'**
  String get infoNoValue;

  /// No description provided for @contactCall.
  ///
  /// In ar, this message translates to:
  /// **'اتصال'**
  String get contactCall;

  /// No description provided for @contactWhatsApp.
  ///
  /// In ar, this message translates to:
  /// **'واتساب'**
  String get contactWhatsApp;

  /// No description provided for @gradesNoGrades.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد درجات مسجلة.'**
  String get gradesNoGrades;

  /// No description provided for @paymentsNoPayments.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد دفعات مسجلة.'**
  String get paymentsNoPayments;

  /// No description provided for @attendanceNoRecords.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد سجلات حضور لهذه المجموعة.'**
  String get attendanceNoRecords;

  /// No description provided for @attendanceAllPresent.
  ///
  /// In ar, this message translates to:
  /// **'الطالب حاضر في جميع الحصص المسجلة.'**
  String get attendanceAllPresent;

  /// No description provided for @attendanceStatusAbsent.
  ///
  /// In ar, this message translates to:
  /// **'غايب'**
  String get attendanceStatusAbsent;

  /// No description provided for @attendanceStatusLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخر'**
  String get attendanceStatusLate;

  /// No description provided for @attendanceStatusExcused.
  ///
  /// In ar, this message translates to:
  /// **'إذن'**
  String get attendanceStatusExcused;

  /// No description provided for @attendanceStatusOther.
  ///
  /// In ar, this message translates to:
  /// **'غير مسجل'**
  String get attendanceStatusOther;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الحذف'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmContent.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف {item}؟'**
  String deleteConfirmContent(String item);

  /// No description provided for @deleteButtonDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get deleteButtonDelete;

  /// No description provided for @cancelButton.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancelButton;

  /// No description provided for @editButton.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get editButton;

  /// No description provided for @test.
  ///
  /// In ar, this message translates to:
  /// **'اختبار'**
  String get test;

  /// No description provided for @paymentAmount.
  ///
  /// In ar, this message translates to:
  /// **'{amount} جنيه'**
  String paymentAmount(String amount);

  /// No description provided for @errorCannotCall.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن إجراء الاتصال'**
  String get errorCannotCall;

  /// No description provided for @errorCannotOpenWhatsApp.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن فتح واتساب. تأكد إنه مثبت على جهازك.'**
  String get errorCannotOpenWhatsApp;

  /// No description provided for @errorWrongPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الحالية خاطئة.'**
  String get errorWrongPassword;

  /// No description provided for @errorEmailInUse.
  ///
  /// In ar, this message translates to:
  /// **'هذا البريد مستخدم بالفعل.'**
  String get errorEmailInUse;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In ar, this message translates to:
  /// **'صيغة البريد الإلكتروني غير صالحة.'**
  String get errorInvalidEmail;

  /// No description provided for @errorWeakPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الجديدة ضعيفة جداً.'**
  String get errorWeakPassword;

  /// No description provided for @errorPasswordMismatch.
  ///
  /// In ar, this message translates to:
  /// **'كلمتا المرور الجديدتان غير متطابقتين.'**
  String get errorPasswordMismatch;

  /// No description provided for @errorGeneric.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع.'**
  String get errorGeneric;

  /// No description provided for @errorUserNotFound.
  ///
  /// In ar, this message translates to:
  /// **'المستخدم غير مسجل'**
  String get errorUserNotFound;

  /// No description provided for @errorNetwork.
  ///
  /// In ar, this message translates to:
  /// **'خطأ في الشبكة، جارٍ إعادة المحاولة...'**
  String get errorNetwork;

  /// No description provided for @errorSaving.
  ///
  /// In ar, this message translates to:
  /// **'خطأ في الحفظ'**
  String get errorSaving;

  /// No description provided for @errorLoadingGroups.
  ///
  /// In ar, this message translates to:
  /// **'خطأ في تحميل المجموعات'**
  String get errorLoadingGroups;

  /// No description provided for @errorLoadingStudents.
  ///
  /// In ar, this message translates to:
  /// **'خطأ في تحميل الطلاب'**
  String get errorLoadingStudents;

  /// No description provided for @errorNoGroupData.
  ///
  /// In ar, this message translates to:
  /// **'خطأ: بيانات المجموعة غير متوفرة.'**
  String get errorNoGroupData;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In ar, this message translates to:
  /// **'التحقق من البريد الإلكتروني'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال رسالة تحقق إلى بريدك.'**
  String get verifyEmailSent;

  /// No description provided for @verifyEmailInstructions.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء فتح بريدك الإلكتروني والضغط على الرابط لإكمال التسجيل.'**
  String get verifyEmailInstructions;

  /// No description provided for @verifyEmailListening.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الاستماع للتحقق...'**
  String get verifyEmailListening;

  /// No description provided for @verifyEmailButtonResend.
  ///
  /// In ar, this message translates to:
  /// **'إعادة إرسال الإيميل'**
  String get verifyEmailButtonResend;

  /// No description provided for @verifyEmailButtonVerified.
  ///
  /// In ar, this message translates to:
  /// **'لقد قمت بالتحقق، اضغط هنا'**
  String get verifyEmailButtonVerified;

  /// No description provided for @verifyEmailResentSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال إيميل تحقق جديد'**
  String get verifyEmailResentSuccess;

  /// No description provided for @verifyEmailNotVerified.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم التحقق بعد. الرجاء فتح الإيميل أولاً.'**
  String get verifyEmailNotVerified;

  /// No description provided for @verifyEmailLogout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get verifyEmailLogout;

  /// No description provided for @changeEmailTitle.
  ///
  /// In ar, this message translates to:
  /// **'تغيير البريد الإلكتروني'**
  String get changeEmailTitle;

  /// No description provided for @changeEmailNewLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني الجديد'**
  String get changeEmailNewLabel;

  /// No description provided for @changeEmailCurrentPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الحالية (للتأكيد)'**
  String get changeEmailCurrentPassword;

  /// No description provided for @changeEmailSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير الإيميل. الرجاء التحقق من بريدك الجديد.'**
  String get changeEmailSuccess;

  /// No description provided for @changeEmailErrorPassword.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كلمة المرور الحالية'**
  String get changeEmailErrorPassword;

  /// No description provided for @changePasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة المرور'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordCurrentLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الحالية'**
  String get changePasswordCurrentLabel;

  /// No description provided for @changePasswordNewLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الجديدة'**
  String get changePasswordNewLabel;

  /// No description provided for @changePasswordConfirmLabel.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور الجديدة'**
  String get changePasswordConfirmLabel;

  /// No description provided for @changePasswordSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير كلمة المرور بنجاح!'**
  String get changePasswordSuccess;

  /// No description provided for @changePasswordErrorShort.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن تكون 6 أحرف على الأقل'**
  String get changePasswordErrorShort;

  /// No description provided for @changePasswordErrorConfirm.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كلمة المرور مرة أخرى'**
  String get changePasswordErrorConfirm;

  /// No description provided for @saveButton.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get saveButton;

  /// No description provided for @addButton.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get addButton;

  /// No description provided for @editSaveButton.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التعديلات'**
  String get editSaveButton;

  /// No description provided for @confirmSaveButton.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد وحفظ'**
  String get confirmSaveButton;

  /// No description provided for @closeButton.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get closeButton;

  /// No description provided for @studentFormTitleAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة طالب جديد'**
  String get studentFormTitleAdd;

  /// No description provided for @studentFormTitleEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بيانات الطالب'**
  String get studentFormTitleEdit;

  /// No description provided for @studentFormNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم الطالب بالكامل'**
  String get studentFormNameHint;

  /// No description provided for @studentFormNameValidator.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء إدخال الاسم'**
  String get studentFormNameValidator;

  /// No description provided for @studentFormPhoneHint.
  ///
  /// In ar, this message translates to:
  /// **'رقم هاتف الطالب (اختياري)'**
  String get studentFormPhoneHint;

  /// No description provided for @studentFormParentPhoneHint.
  ///
  /// In ar, this message translates to:
  /// **'رقم هاتف ولي الأمر'**
  String get studentFormParentPhoneHint;

  /// No description provided for @studentFormParentPhoneValidator.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء إدخال رقم ولي الأمر'**
  String get studentFormParentPhoneValidator;

  /// No description provided for @studentFormStageHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر المرحلة'**
  String get studentFormStageHint;

  /// No description provided for @studentFormStageValidator.
  ///
  /// In ar, this message translates to:
  /// **'اختر المرحلة'**
  String get studentFormStageValidator;

  /// No description provided for @studentFormGradeHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر الصف'**
  String get studentFormGradeHint;

  /// No description provided for @studentFormGradeValidator.
  ///
  /// In ar, this message translates to:
  /// **'اختر الصف'**
  String get studentFormGradeValidator;

  /// No description provided for @studentFormGroupLabel.
  ///
  /// In ar, this message translates to:
  /// **'المجموعة: {groupName}'**
  String studentFormGroupLabel(String groupName);

  /// No description provided for @gradeFormTitleAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة درجة لاختبار'**
  String get gradeFormTitleAdd;

  /// No description provided for @gradeFormTitleEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الدرجة'**
  String get gradeFormTitleEdit;

  /// No description provided for @gradeFormTestNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم الاختبار (اختياري)'**
  String get gradeFormTestNameHint;

  /// No description provided for @gradeFormStudentGradeHint.
  ///
  /// In ar, this message translates to:
  /// **'درجة الطالب'**
  String get gradeFormStudentGradeHint;

  /// No description provided for @gradeFormStudentGradeValidator.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الدرجة'**
  String get gradeFormStudentGradeValidator;

  /// No description provided for @gradeFormTotalGradeHint.
  ///
  /// In ar, this message translates to:
  /// **'الدرجة الكلية'**
  String get gradeFormTotalGradeHint;

  /// No description provided for @gradeFormTotalGradeValidator.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الإجمالي'**
  String get gradeFormTotalGradeValidator;

  /// No description provided for @gradeFormEsteemLabel.
  ///
  /// In ar, this message translates to:
  /// **'التقدير: {esteem}'**
  String gradeFormEsteemLabel(String esteem);

  /// No description provided for @gradeFormEsteemError.
  ///
  /// In ar, this message translates to:
  /// **'خطأ!'**
  String get gradeFormEsteemError;

  /// No description provided for @gradeFormEsteemExcellent.
  ///
  /// In ar, this message translates to:
  /// **'ممتاز'**
  String get gradeFormEsteemExcellent;

  /// No description provided for @gradeFormEsteemVeryGood.
  ///
  /// In ar, this message translates to:
  /// **'جيد جداً'**
  String get gradeFormEsteemVeryGood;

  /// No description provided for @gradeFormEsteemGood.
  ///
  /// In ar, this message translates to:
  /// **'جيد'**
  String get gradeFormEsteemGood;

  /// No description provided for @gradeFormEsteemPass.
  ///
  /// In ar, this message translates to:
  /// **'مقبول'**
  String get gradeFormEsteemPass;

  /// No description provided for @gradeFormEsteemWeak.
  ///
  /// In ar, this message translates to:
  /// **'ضعيف'**
  String get gradeFormEsteemWeak;

  /// No description provided for @gradeFormErrorInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء إدخال درجات صحيحة'**
  String get gradeFormErrorInvalid;

  /// No description provided for @gradeFormSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الدرجة بنجاح!'**
  String get gradeFormSuccess;

  /// No description provided for @errorSelectGroupStudent.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء اختيار المجموعة والطالب'**
  String get errorSelectGroupStudent;

  /// No description provided for @gradeFormSelectGroupHint.
  ///
  /// In ar, this message translates to:
  /// **'1. اختر المجموعة'**
  String get gradeFormSelectGroupHint;

  /// No description provided for @gradeFormSelectGroupValidator.
  ///
  /// In ar, this message translates to:
  /// **'اختر مجموعة'**
  String get gradeFormSelectGroupValidator;

  /// No description provided for @gradeFormSelectStudentHint.
  ///
  /// In ar, this message translates to:
  /// **'2. اختر الطالب'**
  String get gradeFormSelectStudentHint;

  /// No description provided for @gradeFormSelectStudentValidator.
  ///
  /// In ar, this message translates to:
  /// **'اختر طالب'**
  String get gradeFormSelectStudentValidator;

  /// No description provided for @scheduleTitle.
  ///
  /// In ar, this message translates to:
  /// **'الجدول'**
  String get scheduleTitle;

  /// No description provided for @scheduleTabToday.
  ///
  /// In ar, this message translates to:
  /// **'حصص اليوم'**
  String get scheduleTabToday;

  /// No description provided for @scheduleTabWeek.
  ///
  /// In ar, this message translates to:
  /// **'جدول الأسبوع'**
  String get scheduleTabWeek;

  /// No description provided for @scheduleNoClasses.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حصص مجدولة لهذا اليوم.'**
  String get scheduleNoClasses;

  /// No description provided for @scheduleFormTitleAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة حصة جديدة'**
  String get scheduleFormTitleAdd;

  /// No description provided for @scheduleFormTitleEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الحصة'**
  String get scheduleFormTitleEdit;

  /// No description provided for @scheduleFormClassTitle.
  ///
  /// In ar, this message translates to:
  /// **'عنوان الحصة'**
  String get scheduleFormClassTitle;

  /// No description provided for @scheduleFormClassTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'عنوان الحصة (أو اسم المجموعة)'**
  String get scheduleFormClassTitleHint;

  /// No description provided for @scheduleFormClassTitleValidator.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء إدخال عنوان'**
  String get scheduleFormClassTitleValidator;

  /// No description provided for @scheduleFormGroup.
  ///
  /// In ar, this message translates to:
  /// **'المجموعة'**
  String get scheduleFormGroup;

  /// No description provided for @scheduleFormTime.
  ///
  /// In ar, this message translates to:
  /// **'التوقيت'**
  String get scheduleFormTime;

  /// No description provided for @scheduleFormDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get scheduleFormDate;

  /// No description provided for @scheduleFormStartTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت البداية'**
  String get scheduleFormStartTime;

  /// No description provided for @scheduleFormEndTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت النهاية'**
  String get scheduleFormEndTime;

  /// No description provided for @scheduleFormDuration.
  ///
  /// In ar, this message translates to:
  /// **'المدة: {duration}'**
  String scheduleFormDuration(String duration);

  /// No description provided for @scheduleFormErrorTime.
  ///
  /// In ar, this message translates to:
  /// **'خطأ: وقت النهاية يجب أن يكون بعد وقت البداية'**
  String get scheduleFormErrorTime;

  /// No description provided for @scheduleFormErrorConflict.
  ///
  /// In ar, this message translates to:
  /// **'خطأ: يوجد تضارب في المواعيد مع حصة أخرى.'**
  String get scheduleFormErrorConflict;

  /// No description provided for @scheduleFormErrorFillFields.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء ملء جميع حقول الوقت والتاريخ'**
  String get scheduleFormErrorFillFields;

  /// No description provided for @scheduleFormDayOfWeek.
  ///
  /// In ar, this message translates to:
  /// **'اختر اليوم'**
  String get scheduleFormDayOfWeek;

  /// No description provided for @paymentFormTitleAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة دفعة مالية'**
  String get paymentFormTitleAdd;

  /// No description provided for @paymentFormTitleEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الدفعة'**
  String get paymentFormTitleEdit;

  /// No description provided for @paymentFormAmountHint.
  ///
  /// In ar, this message translates to:
  /// **'3. المبلغ المدفوع (بالجنيه)'**
  String get paymentFormAmountHint;

  /// No description provided for @paymentFormAmountValidator.
  ///
  /// In ar, this message translates to:
  /// **'أدخل المبلغ'**
  String get paymentFormAmountValidator;

  /// No description provided for @paymentFormDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'4. تاريخ الدفع'**
  String get paymentFormDateLabel;

  /// No description provided for @paymentFormErrorAmount.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء إدخال مبلغ صحيح'**
  String get paymentFormErrorAmount;

  /// No description provided for @paymentFormSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الدفعة بنجاح!'**
  String get paymentFormSuccess;

  /// No description provided for @attendanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الحضور'**
  String get attendanceTitle;

  /// No description provided for @attendanceSelectGroup.
  ///
  /// In ar, this message translates to:
  /// **'اختر المجموعة لعرض الطلاب'**
  String get attendanceSelectGroup;

  /// No description provided for @attendanceNoStudents.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلاب في هذه المجموعة.'**
  String get attendanceNoStudents;

  /// No description provided for @attendancePresent.
  ///
  /// In ar, this message translates to:
  /// **'حاضر'**
  String get attendancePresent;

  /// No description provided for @attendanceAbsent.
  ///
  /// In ar, this message translates to:
  /// **'غايب'**
  String get attendanceAbsent;

  /// No description provided for @attendanceLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخر'**
  String get attendanceLate;

  /// No description provided for @attendanceExcused.
  ///
  /// In ar, this message translates to:
  /// **'إذن'**
  String get attendanceExcused;

  /// No description provided for @attendanceSaveTooltip.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get attendanceSaveTooltip;

  /// No description provided for @attendanceSaveSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الحضور بنجاح!'**
  String get attendanceSaveSuccess;

  /// No description provided for @financialLogTitle.
  ///
  /// In ar, this message translates to:
  /// **'السجل المالي التفصيلي'**
  String get financialLogTitle;

  /// No description provided for @financialLogTotal.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي: {total} ج'**
  String financialLogTotal(String total);

  /// No description provided for @financialLogLast50.
  ///
  /// In ar, this message translates to:
  /// **'آخر 50 عملية'**
  String get financialLogLast50;

  /// No description provided for @financialLogNoPayments.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد دفعات في هذه الفترة.'**
  String get financialLogNoPayments;

  /// No description provided for @financialLogChangePeriod.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الفترة'**
  String get financialLogChangePeriod;

  /// No description provided for @financialsMonthlyTotal.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الدخل (شهر {month})'**
  String financialsMonthlyTotal(String month);

  /// No description provided for @financialsTotalCurrency.
  ///
  /// In ar, this message translates to:
  /// **'{total} جنيه'**
  String financialsTotalCurrency(String total);

  /// No description provided for @financialsDetailedLog.
  ///
  /// In ar, this message translates to:
  /// **'سجل تفصيلي'**
  String get financialsDetailedLog;

  /// No description provided for @teacherProfileTitle.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get teacherProfileTitle;

  /// No description provided for @teacherProfileEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الملف الشخصي'**
  String get teacherProfileEditTitle;

  /// No description provided for @teacherProfileEditTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تعديل ملفي الشخصي'**
  String get teacherProfileEditTooltip;

  /// No description provided for @teacherProfileErrorNotFound.
  ///
  /// In ar, this message translates to:
  /// **'خطأ: لم يتم العثور على بيانات المستخدم.'**
  String get teacherProfileErrorNotFound;

  /// No description provided for @teacherProfilePhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get teacherProfilePhone;

  /// No description provided for @teacherProfileBio.
  ///
  /// In ar, this message translates to:
  /// **'المدرسة / نبذة'**
  String get teacherProfileBio;

  /// No description provided for @teacherProfileBioHint.
  ///
  /// In ar, this message translates to:
  /// **'المدرسة / نبذة (مثل: مدرس رياضيات ثانوي)'**
  String get teacherProfileBioHint;

  /// No description provided for @teacherProfileSaveSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ التعديلات'**
  String get teacherProfileSaveSuccess;

  /// No description provided for @teacherProfileInfoNotSet.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم الإدخال'**
  String get teacherProfileInfoNotSet;

  /// No description provided for @aboutTitle.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get aboutTitle;

  /// No description provided for @aboutAppVersion.
  ///
  /// In ar, this message translates to:
  /// **'إصدار التطبيق'**
  String get aboutAppVersion;

  /// No description provided for @aboutCheckForUpdates.
  ///
  /// In ar, this message translates to:
  /// **'البحث عن تحديثات'**
  String get aboutCheckForUpdates;

  /// No description provided for @aboutChecking.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ البحث...'**
  String get aboutChecking;

  /// No description provided for @aboutNoUpdate.
  ///
  /// In ar, this message translates to:
  /// **'أنت على أحدث إصدار.'**
  String get aboutNoUpdate;

  /// No description provided for @updateTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحديث جديد متوفر!'**
  String get updateTitle;

  /// No description provided for @updateContent.
  ///
  /// In ar, this message translates to:
  /// **'يوجد إصدار أحدث من التطبيق. هل تريد تحميله الآن؟'**
  String get updateContent;

  /// No description provided for @updateButton.
  ///
  /// In ar, this message translates to:
  /// **'تحديث الآن'**
  String get updateButton;

  /// No description provided for @downloadStatusDownloading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل... {progress}%'**
  String downloadStatusDownloading(String progress);

  /// No description provided for @downloadStatusComplete.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل التحميل. جارٍ فتح المثبت...'**
  String get downloadStatusComplete;

  /// No description provided for @downloadError.
  ///
  /// In ar, this message translates to:
  /// **'فشل تحميل التحديث'**
  String get downloadError;

  /// No description provided for @aboutAppContent.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق EduAssist هو مساعدك الذكي لإدارة شؤون الطلاب، المجموعات، الحضور، الدرجات، والماليات بكفاءة عالية. تم التطوير بواسطة EduAssist.'**
  String get aboutAppContent;

  /// No description provided for @contactPhone.
  ///
  /// In ar, this message translates to:
  /// **'01027645327'**
  String get contactPhone;

  /// No description provided for @daySat.
  ///
  /// In ar, this message translates to:
  /// **'السبت'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In ar, this message translates to:
  /// **'الأحد'**
  String get daySun;

  /// No description provided for @dayMon.
  ///
  /// In ar, this message translates to:
  /// **'الاثنين'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In ar, this message translates to:
  /// **'الثلاثاء'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In ar, this message translates to:
  /// **'الأربعاء'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In ar, this message translates to:
  /// **'الخميس'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In ar, this message translates to:
  /// **'الجمعة'**
  String get dayFri;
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
      <String>['ar', 'en'].contains(locale.languageCode);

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
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
