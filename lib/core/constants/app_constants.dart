/// Application-wide non-secret constants for Debt Reminder.
abstract final class AppConstants {
  /// Default fallback application title for non-UI diagnostics.
  static const String appTitle = 'Debt Reminder';

  /// Default ISO 3166-1 alpha-2 region code (Yemen).
  static const String defaultRegion = 'YE';

  /// Default dialing prefix (Yemen) used when normalizing local phone numbers.
  static const String defaultCountryCode = '+967';

  /// Default ISO 4217 currency code (Yemeni Rial).
  static const String defaultCurrency = 'YER';

  /// Supported spreadsheet file extensions for debt import.
  static const List<String> supportedImportExtensions = <String>[
    'xlsx',
    'xls',
    'csv',
  ];
}
