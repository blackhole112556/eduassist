// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'EduAssist';

  @override
  String get loginTitle => 'Login';

  @override
  String get emailHint => 'Email Address';

  @override
  String get passwordHint => 'Password';

  @override
  String get loginButton => 'Login';

  @override
  String get createAccountLink => 'Don\'t have an account? Sign Up';

  @override
  String get signupTitle => 'Create a New Account';

  @override
  String get nameHint => 'Full Name';

  @override
  String get confirmPasswordHint => 'Confirm Password';

  @override
  String get signupButton => 'Sign Up';

  @override
  String get haveAccountLink => 'Already have an account? Login';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Appearance';

  @override
  String get themeLight => 'Light Mode';

  @override
  String get themeDark => 'Dark Mode';

  @override
  String get themeSystem => 'System Default';

  @override
  String get themeConfirmTitle => 'Confirm Theme Change';

  @override
  String get themeConfirmContent =>
      'Applying this change requires an app restart. Do you want to proceed?';

  @override
  String get themeConfirmLater => 'Later';

  @override
  String get themeConfirmNow => 'Restart Now';

  @override
  String get themeSaved => 'Saved. Changes will apply on next restart.';

  @override
  String get colorTitle => 'Primary Color';

  @override
  String get colorChoose => 'Choose app color';

  @override
  String get securityTitle => 'Security';

  @override
  String get securityChangeEmail => 'Change Email';

  @override
  String get securityChangePassword => 'Change Password';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyDurationTitle => 'Number Display Duration';

  @override
  String privacyDurationSubtitle(String seconds) {
    return 'Auto-hide after $seconds seconds';
  }

  @override
  String get duration3Seconds => '3 Seconds (Fast)';

  @override
  String get duration5Seconds => '5 Seconds (Medium)';

  @override
  String get duration10Seconds => '10 Seconds (Slow)';

  @override
  String get tabHome => 'Home';

  @override
  String get tabGroups => 'Groups';

  @override
  String get tabAllStudents => 'All Students';

  @override
  String get tabFinancials => 'Financials';

  @override
  String get homeUpcomingClass => 'Upcoming Class';

  @override
  String get homeNoUpcomingClass => 'No upcoming classes';

  @override
  String get homeClassNow => 'In Progress...';

  @override
  String get homeOverview => 'Overview';

  @override
  String get homeQuickActions => 'Quick Actions';

  @override
  String get homeGroupsTotal => 'Total Groups';

  @override
  String get homeStudentsTotal => 'Total Students';

  @override
  String get homeActionAttendance => 'Take Attendance';

  @override
  String get homeActionGrades => 'Add Grades';

  @override
  String get homeActionSchedule => 'Schedule';

  @override
  String get homeActionPayment => 'Add Payment';

  @override
  String get groupsSearchHint => 'Search by name...';

  @override
  String get groupsNoGroups => 'No groups found. Add one now!';

  @override
  String get groupsAddTitle => 'Add New Group';

  @override
  String get groupsEditTitle => 'Edit Group';

  @override
  String get groupsNameLabel => 'Group Name';

  @override
  String get groupsNameValidator => 'Please enter a group name';

  @override
  String groupsStudentCount(String count) {
    return 'Students: $count';
  }

  @override
  String get studentsNoResults => 'No matching results found';

  @override
  String get drawerMyProfile => 'My Profile';

  @override
  String get drawerSettings => 'Settings';

  @override
  String get drawerAllStudents => 'All Students';

  @override
  String get drawerContactUs => 'Contact Us';

  @override
  String get drawerRateApp => 'Rate App';

  @override
  String get drawerLogout => 'Logout';

  @override
  String get studentProfileTitle => 'Student Profile';

  @override
  String get studentProfileEdit => 'Edit Student Data';

  @override
  String get profileTabInfo => 'Info';

  @override
  String get profileTabGrades => 'Grades';

  @override
  String get profileTabPayments => 'Payments';

  @override
  String get profileTabAttendance => 'Attendance';

  @override
  String get infoLevel => 'Level';

  @override
  String get infoGroup => 'Group';

  @override
  String get infoStudentPhone => 'Student Phone';

  @override
  String get infoParentPhone => 'Parent Phone';

  @override
  String get infoNoValue => 'Not Set';

  @override
  String get contactCall => 'Call';

  @override
  String get contactWhatsApp => 'WhatsApp';

  @override
  String get gradesNoGrades => 'No grades recorded.';

  @override
  String get paymentsNoPayments => 'No payments recorded.';

  @override
  String get attendanceNoRecords => 'No attendance records for this group.';

  @override
  String get attendanceAllPresent =>
      'Student is present for all recorded sessions.';

  @override
  String get attendanceStatusAbsent => 'Absent';

  @override
  String get attendanceStatusLate => 'Late';

  @override
  String get attendanceStatusExcused => 'Excused';

  @override
  String get attendanceStatusOther => 'Not Recorded';

  @override
  String get deleteConfirmTitle => 'Confirm Deletion';

  @override
  String deleteConfirmContent(String item) {
    return 'Are you sure you want to delete $item?';
  }

  @override
  String get deleteButtonDelete => 'Delete';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get editButton => 'Edit';

  @override
  String get test => 'Test';

  @override
  String paymentAmount(String amount) {
    return '$amount EGP';
  }

  @override
  String get errorCannotCall => 'Could not place call';

  @override
  String get errorCannotOpenWhatsApp =>
      'Could not open WhatsApp. Make sure it is installed.';

  @override
  String get errorWrongPassword => 'The current password is incorrect.';

  @override
  String get errorEmailInUse => 'This email is already in use.';

  @override
  String get errorInvalidEmail => 'The email format is invalid.';

  @override
  String get errorWeakPassword => 'The new password is too weak.';

  @override
  String get errorPasswordMismatch => 'The new passwords do not match.';

  @override
  String get errorGeneric => 'An unexpected error occurred.';

  @override
  String get errorUserNotFound => 'User is not signed in';

  @override
  String get errorNetwork => 'Network error, retrying...';

  @override
  String get errorSaving => 'Error saving data';

  @override
  String get errorLoadingGroups => 'Error loading groups';

  @override
  String get errorLoadingStudents => 'Error loading students';

  @override
  String get errorNoGroupData => 'Error: Group data is missing.';

  @override
  String get verifyEmailTitle => 'Verify Your Email';

  @override
  String get verifyEmailSent => 'A verification email has been sent.';

  @override
  String get verifyEmailInstructions =>
      'Please check your email and click the link to complete registration.';

  @override
  String get verifyEmailListening => 'Listening for verification...';

  @override
  String get verifyEmailButtonResend => 'Resend Email';

  @override
  String get verifyEmailButtonVerified => 'I have verified, check now';

  @override
  String get verifyEmailResentSuccess => 'New verification email sent';

  @override
  String get verifyEmailNotVerified =>
      'Not yet verified. Please check your email first.';

  @override
  String get verifyEmailLogout => 'Logout';

  @override
  String get changeEmailTitle => 'Change Email';

  @override
  String get changeEmailNewLabel => 'New Email Address';

  @override
  String get changeEmailCurrentPassword =>
      'Current Password (for confirmation)';

  @override
  String get changeEmailSuccess =>
      'Email changed. Please verify your new email.';

  @override
  String get changeEmailErrorPassword => 'Enter your current password';

  @override
  String get changePasswordTitle => 'Change Password';

  @override
  String get changePasswordCurrentLabel => 'Current Password';

  @override
  String get changePasswordNewLabel => 'New Password';

  @override
  String get changePasswordConfirmLabel => 'Confirm New Password';

  @override
  String get changePasswordSuccess => 'Password changed successfully!';

  @override
  String get changePasswordErrorShort => 'Must be at least 6 characters';

  @override
  String get changePasswordErrorConfirm => 'Enter password again';

  @override
  String get saveButton => 'Save';

  @override
  String get addButton => 'Add';

  @override
  String get editSaveButton => 'Save Changes';

  @override
  String get confirmSaveButton => 'Confirm & Save';

  @override
  String get closeButton => 'Close';

  @override
  String get studentFormTitleAdd => 'Add New Student';

  @override
  String get studentFormTitleEdit => 'Edit Student Data';

  @override
  String get studentFormNameHint => 'Student\'s Full Name';

  @override
  String get studentFormNameValidator => 'Please enter a name';

  @override
  String get studentFormPhoneHint => 'Student Phone (Optional)';

  @override
  String get studentFormParentPhoneHint => 'Parent\'s Phone';

  @override
  String get studentFormParentPhoneValidator => 'Please enter parent\'s phone';

  @override
  String get studentFormStageHint => 'Select Stage';

  @override
  String get studentFormStageValidator => 'Select a stage';

  @override
  String get studentFormGradeHint => 'Select Grade';

  @override
  String get studentFormGradeValidator => 'Select a grade';

  @override
  String studentFormGroupLabel(String groupName) {
    return 'Group: $groupName';
  }

  @override
  String get gradeFormTitleAdd => 'Add Test Grade';

  @override
  String get gradeFormTitleEdit => 'Edit Grade';

  @override
  String get gradeFormTestNameHint => 'Test Name (Optional)';

  @override
  String get gradeFormStudentGradeHint => 'Student\'s Grade';

  @override
  String get gradeFormStudentGradeValidator => 'Enter grade';

  @override
  String get gradeFormTotalGradeHint => 'Total Grade';

  @override
  String get gradeFormTotalGradeValidator => 'Enter total';

  @override
  String gradeFormEsteemLabel(String esteem) {
    return 'Esteem: $esteem';
  }

  @override
  String get gradeFormEsteemError => 'Error!';

  @override
  String get gradeFormEsteemExcellent => 'Excellent';

  @override
  String get gradeFormEsteemVeryGood => 'Very Good';

  @override
  String get gradeFormEsteemGood => 'Good';

  @override
  String get gradeFormEsteemPass => 'Pass';

  @override
  String get gradeFormEsteemWeak => 'Weak';

  @override
  String get gradeFormErrorInvalid => 'Please enter valid grades';

  @override
  String get gradeFormSuccess => 'Grade saved successfully!';

  @override
  String get errorSelectGroupStudent => 'Please select group and student';

  @override
  String get gradeFormSelectGroupHint => '1. Select Group';

  @override
  String get gradeFormSelectGroupValidator => 'Select a group';

  @override
  String get gradeFormSelectStudentHint => '2. Select Student';

  @override
  String get gradeFormSelectStudentValidator => 'Select a student';

  @override
  String get scheduleTitle => 'Schedule';

  @override
  String get scheduleTabToday => 'Today\'s Classes';

  @override
  String get scheduleTabWeek => 'Weekly Schedule';

  @override
  String get scheduleNoClasses => 'No classes scheduled for this day.';

  @override
  String get scheduleFormTitleAdd => 'Add New Class';

  @override
  String get scheduleFormTitleEdit => 'Edit Class';

  @override
  String get scheduleFormClassTitle => 'Class Title';

  @override
  String get scheduleFormClassTitleHint => 'Class Title (or Group Name)';

  @override
  String get scheduleFormClassTitleValidator => 'Please enter a title';

  @override
  String get scheduleFormGroup => 'Group';

  @override
  String get scheduleFormTime => 'Time';

  @override
  String get scheduleFormDate => 'Date';

  @override
  String get scheduleFormStartTime => 'Start Time';

  @override
  String get scheduleFormEndTime => 'End Time';

  @override
  String scheduleFormDuration(String duration) {
    return 'Duration: $duration';
  }

  @override
  String get scheduleFormErrorTime =>
      'Error: End time must be after start time';

  @override
  String get scheduleFormErrorConflict =>
      'Error: This time conflicts with an existing class.';

  @override
  String get scheduleFormErrorFillFields =>
      'Please fill all date and time fields';

  @override
  String get scheduleFormDayOfWeek => 'Select Day';

  @override
  String get paymentFormTitleAdd => 'Add New Payment';

  @override
  String get paymentFormTitleEdit => 'Edit Payment';

  @override
  String get paymentFormAmountHint => '3. Amount Paid (EGP)';

  @override
  String get paymentFormAmountValidator => 'Enter amount';

  @override
  String get paymentFormDateLabel => '4. Payment Date';

  @override
  String get paymentFormErrorAmount => 'Please enter a valid amount';

  @override
  String get paymentFormSuccess => 'Payment saved successfully!';

  @override
  String get attendanceTitle => 'Take Attendance';

  @override
  String get attendanceSelectGroup => 'Select group to show students';

  @override
  String get attendanceNoStudents => 'No students in this group.';

  @override
  String get attendancePresent => 'Present';

  @override
  String get attendanceAbsent => 'Absent';

  @override
  String get attendanceLate => 'Late';

  @override
  String get attendanceExcused => 'Excused';

  @override
  String get attendanceSaveTooltip => 'Save';

  @override
  String get attendanceSaveSuccess => 'Attendance saved successfully!';

  @override
  String get financialLogTitle => 'Detailed Financial Log';

  @override
  String financialLogTotal(String total) {
    return 'Total: $total EGP';
  }

  @override
  String get financialLogLast50 => 'Last 50 transactions';

  @override
  String get financialLogNoPayments => 'No payments in this period.';

  @override
  String get financialLogChangePeriod => 'Change Period';

  @override
  String financialsMonthlyTotal(String month) {
    return 'Total Income ($month)';
  }

  @override
  String financialsTotalCurrency(String total) {
    return '$total EGP';
  }

  @override
  String get financialsDetailedLog => 'Detailed Log';

  @override
  String get teacherProfileTitle => 'Profile';

  @override
  String get teacherProfileEditTitle => 'Edit Profile';

  @override
  String get teacherProfileEditTooltip => 'Edit my profile';

  @override
  String get teacherProfileErrorNotFound => 'Error: User data not found.';

  @override
  String get teacherProfilePhone => 'Phone Number';

  @override
  String get teacherProfileBio => 'School / Bio';

  @override
  String get teacherProfileBioHint => 'School / Bio (e.g., Math Teacher)';

  @override
  String get teacherProfileSaveSuccess => 'Changes saved';

  @override
  String get teacherProfileInfoNotSet => 'Not set';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutAppVersion => 'App Version';

  @override
  String get aboutCheckForUpdates => 'Check for Updates';

  @override
  String get aboutChecking => 'Checking...';

  @override
  String get aboutNoUpdate => 'You are on the latest version.';

  @override
  String get updateTitle => 'New Update Available!';

  @override
  String get updateContent =>
      'A new version of the app is available. Would you like to download it now?';

  @override
  String get updateButton => 'Update Now';

  @override
  String downloadStatusDownloading(String progress) {
    return 'Downloading... $progress%';
  }

  @override
  String get downloadStatusComplete =>
      'Download complete. Opening installer...';

  @override
  String get downloadError => 'Failed to download update';

  @override
  String get aboutAppContent =>
      'EduAssist is your smart assistant for managing students, groups, attendance, grades, and finances efficiently. Developed by EduAssist.';

  @override
  String get contactPhone => '01027645327';

  @override
  String get daySat => 'Saturday';

  @override
  String get daySun => 'Sunday';

  @override
  String get dayMon => 'Monday';

  @override
  String get dayTue => 'Tuesday';

  @override
  String get dayWed => 'Wednesday';

  @override
  String get dayThu => 'Thursday';

  @override
  String get dayFri => 'Friday';
}
