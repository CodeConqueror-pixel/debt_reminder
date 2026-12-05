// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Debt Reminder';

  @override
  String get bootstrapReadyMessage => 'Debt Reminder — Core Foundation Ready';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navCustomers => 'Customers';

  @override
  String get navDebts => 'Debts';

  @override
  String get navImports => 'Import Excel';

  @override
  String get navMessages => 'Messages';

  @override
  String get navCampaigns => 'Campaigns';

  @override
  String get navHistory => 'History';

  @override
  String get navReports => 'Reports';

  @override
  String get navSettings => 'Settings';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionSearch => 'Search';

  @override
  String get actionExport => 'Export';

  @override
  String get actionStartSending => 'Start Sending';

  @override
  String get stateLoading => 'Loading...';

  @override
  String get stateEmpty => 'No data available';

  @override
  String get stateErrorGeneric =>
      'An unexpected error occurred. Please try again.';

  @override
  String routeNotFound(String route) {
    return 'Route not found: $route';
  }

  @override
  String get validationRequiredField => 'This field is required';

  @override
  String get validationPhoneEmpty => 'Please enter a phone number';

  @override
  String get validationPhoneInvalid => 'Invalid phone number';

  @override
  String get validationPhoneIncomplete => 'Incomplete phone number';

  @override
  String get validationPhoneAmbiguous =>
      'Ambiguous phone number or missing international country code';

  @override
  String get validationAmountInvalid => 'Invalid monetary amount';

  @override
  String get validationAmountNegativeOrZero =>
      'Debt amount must be greater than zero';

  @override
  String get designSystemPreviewTitle => 'Design System Preview';

  @override
  String get openDesignSystemPreview => 'Open Design System Preview';

  @override
  String get themeModeLabel => 'Theme Mode';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageSwitchLabel => 'Language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get previewButtonsSection => 'Buttons';

  @override
  String get previewInputsSection => 'Inputs & Cards';

  @override
  String get previewBadgesSection => 'Status Badges';

  @override
  String get previewStatesSection => 'UI States';

  @override
  String get previewDialogSection => 'Confirmation Dialogs';

  @override
  String get previewLoadingButton => 'Processing...';

  @override
  String get previewDisabledButton => 'Disabled Button';

  @override
  String get previewShowDialogButton => 'Show Confirm Dialog';

  @override
  String get previewConfirmDialogTitle => 'Confirm Campaign Dispatch';

  @override
  String get previewConfirmDialogMessage =>
      'Debt reminders will be dispatched to eligible customers after review. Do you want to continue?';

  @override
  String get previewDialogConfirmed => 'Action confirmed';

  @override
  String get previewSampleNameLabel => 'Customer Name';

  @override
  String get previewSampleNameHint => 'Enter customer name';

  @override
  String get previewSamplePhoneLabel => 'Phone Number';

  @override
  String get previewSamplePhoneHint => '+967771234567';

  @override
  String get previewSampleAmountLabel => 'Debt Amount (YER)';

  @override
  String get previewSampleAmountHint => '15000.00';

  @override
  String get previewCardTitle => 'Sample Customer Record';

  @override
  String get previewCardSubtitle =>
      'Example demonstrating card layout and text hierarchy';

  @override
  String get statusSuccess => 'Delivered';

  @override
  String get statusWarning => 'Pending';

  @override
  String get statusError => 'Failed';

  @override
  String get statusInfo => 'In Progress';

  @override
  String get statusNeutral => 'Draft';
}
