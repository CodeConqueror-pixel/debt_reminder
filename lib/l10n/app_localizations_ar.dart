// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تذكير الديون';

  @override
  String get bootstrapReadyMessage => 'تذكير الديون — الأساس البرمجي جاهز';

  @override
  String get navDashboard => 'لوحة التحكم';

  @override
  String get navCustomers => 'العملاء';

  @override
  String get navDebts => 'الديون';

  @override
  String get navImports => 'استيراد إكسل';

  @override
  String get navMessages => 'الرسائل';

  @override
  String get navCampaigns => 'الحملات';

  @override
  String get navHistory => 'السجل';

  @override
  String get navReports => 'التقارير';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionConfirm => 'تأكيد';

  @override
  String get actionRetry => 'إعادة المحاولة';

  @override
  String get actionDelete => 'حذف';

  @override
  String get actionSearch => 'بحث';

  @override
  String get actionExport => 'تصدير';

  @override
  String get actionStartSending => 'بدء الإرسال';

  @override
  String get stateLoading => 'جاري التحميل...';

  @override
  String get stateEmpty => 'لا توجد بيانات حالياً';

  @override
  String get stateErrorGeneric => 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';

  @override
  String routeNotFound(String route) {
    return 'الصفحة غير موجودة: $route';
  }

  @override
  String get validationRequiredField => 'هذا الحقل مطلوب';

  @override
  String get validationPhoneEmpty => 'يرجى إدخال رقم الهاتف';

  @override
  String get validationPhoneInvalid => 'رقم الهاتف غير صالح';

  @override
  String get validationPhoneIncomplete => 'رقم الهاتف غير مكتمل';

  @override
  String get validationPhoneAmbiguous =>
      'رقم الهاتف غير واضح أو يفتقر إلى رمز الدولة الدولي';

  @override
  String get validationAmountInvalid => 'قيمة المبلغ غير صالحة';

  @override
  String get validationAmountNegativeOrZero =>
      'يجب أن يكون مبلغ الدين أكبر من صفر';

  @override
  String get designSystemPreviewTitle => 'معاينة نظام التصميم';

  @override
  String get openDesignSystemPreview => 'فتح معاينة نظام التصميم';

  @override
  String get themeModeLabel => 'مظهر التطبيق';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get languageSwitchLabel => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get previewButtonsSection => 'الأزرار';

  @override
  String get previewInputsSection => 'حقول الإدخال والبطاقات';

  @override
  String get previewBadgesSection => 'شارات الحالة';

  @override
  String get previewStatesSection => 'حالات الواجهة';

  @override
  String get previewDialogSection => 'نوافذ التأكيد';

  @override
  String get previewLoadingButton => 'جاري التنفيذ...';

  @override
  String get previewDisabledButton => 'زر معطّل';

  @override
  String get previewShowDialogButton => 'عرض نافذة التأكيد';

  @override
  String get previewConfirmDialogTitle => 'تأكيد إرسال الحملة';

  @override
  String get previewConfirmDialogMessage =>
      'سيتم إرسال تذكيرات الديون إلى العملاء المؤهلين بعد المراجعة. هل تريد المتابعة؟';

  @override
  String get previewDialogConfirmed => 'تم تأكيد الإجراء';

  @override
  String get previewSampleNameLabel => 'اسم العميل';

  @override
  String get previewSampleNameHint => 'أدخل اسم العميل';

  @override
  String get previewSamplePhoneLabel => 'رقم الهاتف';

  @override
  String get previewSamplePhoneHint => '+967771234567';

  @override
  String get previewSampleAmountLabel => 'مبلغ الدين (ر.ي)';

  @override
  String get previewSampleAmountHint => '15000.00';

  @override
  String get previewCardTitle => 'ملخص سجل عميل تجريبي';

  @override
  String get previewCardSubtitle =>
      'مثال يوضح تنسيق البطاقة والتسلسل البصري للنصوص';

  @override
  String get statusSuccess => 'تم التسليم';

  @override
  String get statusWarning => 'قيد المراجعة';

  @override
  String get statusError => 'فشل الإرسال';

  @override
  String get statusInfo => 'قيد التنفيذ';

  @override
  String get statusNeutral => 'مسودة';
}
