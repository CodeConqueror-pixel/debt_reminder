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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
  ];

  /// Application display name
  ///
  /// In ar, this message translates to:
  /// **'تذكير الديون'**
  String get appTitle;

  /// Temporary Phase 1 placeholder message
  ///
  /// In ar, this message translates to:
  /// **'تذكير الديون — الأساس البرمجي جاهز'**
  String get bootstrapReadyMessage;

  /// Navigation label for Dashboard
  ///
  /// In ar, this message translates to:
  /// **'لوحة التحكم'**
  String get navDashboard;

  /// Navigation label for Customers
  ///
  /// In ar, this message translates to:
  /// **'العملاء'**
  String get navCustomers;

  /// Navigation label for Debts
  ///
  /// In ar, this message translates to:
  /// **'الديون'**
  String get navDebts;

  /// Navigation label for Excel Import
  ///
  /// In ar, this message translates to:
  /// **'استيراد إكسل'**
  String get navImports;

  /// Navigation label for Message Templates and Messages
  ///
  /// In ar, this message translates to:
  /// **'الرسائل'**
  String get navMessages;

  /// Navigation label for Campaigns
  ///
  /// In ar, this message translates to:
  /// **'الحملات'**
  String get navCampaigns;

  /// Navigation label for Sending History
  ///
  /// In ar, this message translates to:
  /// **'السجل'**
  String get navHistory;

  /// Navigation label for Reports
  ///
  /// In ar, this message translates to:
  /// **'التقارير'**
  String get navReports;

  /// Navigation label for Settings
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get navSettings;

  /// Save action label
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get actionSave;

  /// Cancel action label
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get actionCancel;

  /// Confirm action label
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get actionConfirm;

  /// Retry action label
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get actionRetry;

  /// Delete action label
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get actionDelete;

  /// Search action label
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get actionSearch;

  /// Export action label
  ///
  /// In ar, this message translates to:
  /// **'تصدير'**
  String get actionExport;

  /// Start campaign dispatch button label
  ///
  /// In ar, this message translates to:
  /// **'بدء الإرسال'**
  String get actionStartSending;

  /// Generic loading indicator message
  ///
  /// In ar, this message translates to:
  /// **'جاري التحميل...'**
  String get stateLoading;

  /// Generic empty state message
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات حالياً'**
  String get stateEmpty;

  /// Generic error state message
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.'**
  String get stateErrorGeneric;

  /// Message displayed when a route does not exist
  ///
  /// In ar, this message translates to:
  /// **'الصفحة غير موجودة: {route}'**
  String routeNotFound(String route);

  /// Validation error for empty required input
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get validationRequiredField;

  /// Validation error when phone input is empty
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال رقم الهاتف'**
  String get validationPhoneEmpty;

  /// Validation error when phone number is invalid
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف غير صالح'**
  String get validationPhoneInvalid;

  /// Validation error when phone number is too short or incomplete
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف غير مكتمل'**
  String get validationPhoneIncomplete;

  /// Validation error when phone number is ambiguous
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف غير واضح أو يفتقر إلى رمز الدولة الدولي'**
  String get validationPhoneAmbiguous;

  /// Validation error for malformed monetary amount
  ///
  /// In ar, this message translates to:
  /// **'قيمة المبلغ غير صالحة'**
  String get validationAmountInvalid;

  /// Validation error when debt amount is zero or negative
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون مبلغ الدين أكبر من صفر'**
  String get validationAmountNegativeOrZero;

  /// Title of the design system preview screen
  ///
  /// In ar, this message translates to:
  /// **'معاينة نظام التصميم'**
  String get designSystemPreviewTitle;

  /// Button label to open the design system preview screen
  ///
  /// In ar, this message translates to:
  /// **'فتح معاينة نظام التصميم'**
  String get openDesignSystemPreview;

  /// Label for theme mode selector
  ///
  /// In ar, this message translates to:
  /// **'مظهر التطبيق'**
  String get themeModeLabel;

  /// System theme mode option
  ///
  /// In ar, this message translates to:
  /// **'النظام'**
  String get themeSystem;

  /// Light theme mode option
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeLight;

  /// Dark theme mode option
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeDark;

  /// Label for language selector
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get languageSwitchLabel;

  /// Arabic language label
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// English language label
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Preview section header for buttons
  ///
  /// In ar, this message translates to:
  /// **'الأزرار'**
  String get previewButtonsSection;

  /// Preview section header for inputs and cards
  ///
  /// In ar, this message translates to:
  /// **'حقول الإدخال والبطاقات'**
  String get previewInputsSection;

  /// Preview section header for status badges
  ///
  /// In ar, this message translates to:
  /// **'شارات الحالة'**
  String get previewBadgesSection;

  /// Preview section header for empty, loading, and error states
  ///
  /// In ar, this message translates to:
  /// **'حالات الواجهة'**
  String get previewStatesSection;

  /// Preview section header for confirmation dialogs
  ///
  /// In ar, this message translates to:
  /// **'نوافذ التأكيد'**
  String get previewDialogSection;

  /// Label shown on loading button demo
  ///
  /// In ar, this message translates to:
  /// **'جاري التنفيذ...'**
  String get previewLoadingButton;

  /// Label shown on disabled button demo
  ///
  /// In ar, this message translates to:
  /// **'زر معطّل'**
  String get previewDisabledButton;

  /// Button label to open confirmation dialog demo
  ///
  /// In ar, this message translates to:
  /// **'عرض نافذة التأكيد'**
  String get previewShowDialogButton;

  /// Demo confirmation dialog title
  ///
  /// In ar, this message translates to:
  /// **'تأكيد إرسال الحملة'**
  String get previewConfirmDialogTitle;

  /// Demo confirmation dialog body message
  ///
  /// In ar, this message translates to:
  /// **'سيتم إرسال تذكيرات الديون إلى العملاء المؤهلين بعد المراجعة. هل تريد المتابعة؟'**
  String get previewConfirmDialogMessage;

  /// Snackbar feedback when demo confirmation dialog is confirmed
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد الإجراء'**
  String get previewDialogConfirmed;

  /// Sample customer name input label
  ///
  /// In ar, this message translates to:
  /// **'اسم العميل'**
  String get previewSampleNameLabel;

  /// Sample customer name input hint
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسم العميل'**
  String get previewSampleNameHint;

  /// Sample phone input label
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get previewSamplePhoneLabel;

  /// Sample phone input hint
  ///
  /// In ar, this message translates to:
  /// **'+967771234567'**
  String get previewSamplePhoneHint;

  /// Sample debt amount input label
  ///
  /// In ar, this message translates to:
  /// **'مبلغ الدين (ر.ي)'**
  String get previewSampleAmountLabel;

  /// Sample debt amount input hint
  ///
  /// In ar, this message translates to:
  /// **'15000.00'**
  String get previewSampleAmountHint;

  /// Sample card title in design system preview
  ///
  /// In ar, this message translates to:
  /// **'ملخص سجل عميل تجريبي'**
  String get previewCardTitle;

  /// Sample card subtitle in design system preview
  ///
  /// In ar, this message translates to:
  /// **'مثال يوضح تنسيق البطاقة والتسلسل البصري للنصوص'**
  String get previewCardSubtitle;

  /// Success status badge demo label
  ///
  /// In ar, this message translates to:
  /// **'تم التسليم'**
  String get statusSuccess;

  /// Warning status badge demo label
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get statusWarning;

  /// Error status badge demo label
  ///
  /// In ar, this message translates to:
  /// **'فشل الإرسال'**
  String get statusError;

  /// Info status badge demo label
  ///
  /// In ar, this message translates to:
  /// **'قيد التنفيذ'**
  String get statusInfo;

  /// Neutral status badge demo label
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get statusNeutral;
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
    'that was used.',
  );
}
