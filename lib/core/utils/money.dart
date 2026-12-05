import 'package:decimal/decimal.dart';

import '../constants/app_constants.dart';
import 'money_parser.dart';

/// Supported rounding modes for explicit monetary rounding operations.
///
/// Imported debt amounts are NEVER rounded automatically; rounding occurs only
/// when callers invoke [Money.round] explicitly.
enum MoneyRoundingMode {
  /// Rounds halfway values away from zero (e.g., `1.25 -> 1.3`, `-1.25 -> -1.3`).
  halfUp,

  /// Rounds toward negative infinity.
  floor,

  /// Rounds toward positive infinity.
  ceil,

  /// Truncates fractional digits toward zero.
  truncate,
}

/// Immutable value object representing an exact monetary [amount] paired with
/// a separate ISO 4217 [currency] code.
///
/// Uses [Decimal] internally and never converts monetary values to IEEE 754
/// binary floating-point (`double`).
final class Money implements Comparable<Money> {
  /// Creates a [Money] value from an exact [Decimal] and [currency].
  Money({required this.amount, String currency = AppConstants.defaultCurrency})
    : currency = _normalizeCurrency(currency);

  /// Creates a [Money] value from an exact decimal string (e.g., `'1500.50'`).
  factory Money.fromString(
    String value, {
    String currency = AppConstants.defaultCurrency,
  }) {
    return Money(amount: Decimal.parse(value.trim()), currency: currency);
  }

  /// Creates a [Money] value from an integer amount without floating-point math.
  factory Money.fromInt(
    int value, {
    String currency = AppConstants.defaultCurrency,
  }) {
    return Money(amount: Decimal.fromInt(value), currency: currency);
  }

  /// Deserializes a [Money] map produced by [toJson].
  factory Money.fromJson(Map<String, dynamic> json) {
    final rawAmount = json['amount'];
    final rawCurrency = json['currency'];
    if (rawAmount is! String || rawCurrency is! String) {
      throw const FormatException('Invalid Money JSON payload');
    }
    return Money.fromString(rawAmount, currency: rawCurrency);
  }

  /// Parses an untrusted user/Excel string via [MoneyParser.parse].
  static MoneyParseResult tryParse(
    String input, {
    String currency = AppConstants.defaultCurrency,
  }) {
    return MoneyParser.parse(input, currency: currency);
  }

  /// Exact decimal amount.
  final Decimal amount;

  /// Uppercase ISO 4217 currency code (e.g., `'YER'`, `'SAR'`, `'USD'`).
  final String currency;

  /// Zero value for [currency].
  static Money zero({String currency = AppConstants.defaultCurrency}) =>
      Money(amount: Decimal.zero, currency: currency);

  /// Whether [amount] is strictly greater than zero.
  bool get isPositive => amount > Decimal.zero;

  /// Whether [amount] is equal to zero.
  bool get isZero => amount == Decimal.zero;

  /// Whether [amount] is strictly less than zero.
  bool get isNegative => amount < Decimal.zero;

  /// Returns the sum of `this` and [other]. Throws [ArgumentError] on currency mismatch.
  Money operator +(Money other) {
    _assertSameCurrency(other);
    return Money(amount: amount + other.amount, currency: currency);
  }

  /// Returns the difference of `this` minus [other]. Throws [ArgumentError] on currency mismatch.
  Money operator -(Money other) {
    _assertSameCurrency(other);
    return Money(amount: amount - other.amount, currency: currency);
  }

  /// Returns the negated [Money] amount preserving [currency].
  Money operator -() => Money(amount: -amount, currency: currency);

  /// Compares `this` to [other]. Throws [ArgumentError] on currency mismatch.
  @override
  int compareTo(Money other) {
    _assertSameCurrency(other);
    return amount.compareTo(other.amount);
  }

  /// Whether `this` is strictly less than [other].
  bool operator <(Money other) => compareTo(other) < 0;

  /// Whether `this` is less than or equal to [other].
  bool operator <=(Money other) => compareTo(other) <= 0;

  /// Whether `this` is strictly greater than [other].
  bool operator >(Money other) => compareTo(other) > 0;

  /// Whether `this` is greater than or equal to [other].
  bool operator >=(Money other) => compareTo(other) >= 0;

  /// Explicitly rounds [amount] to [scale] fractional digits using [mode].
  Money round({
    int scale = 2,
    MoneyRoundingMode mode = MoneyRoundingMode.halfUp,
  }) {
    if (scale < 0) {
      throw ArgumentError.value(scale, 'scale', 'Scale must be non-negative');
    }
    final rounded = switch (mode) {
      MoneyRoundingMode.halfUp => amount.round(scale: scale),
      MoneyRoundingMode.floor => amount.floor(scale: scale),
      MoneyRoundingMode.ceil => amount.ceil(scale: scale),
      MoneyRoundingMode.truncate => amount.truncate(scale: scale),
    };
    return Money(amount: rounded, currency: currency);
  }

  /// Returns exact unformatted decimal string (e.g., `'1500.5'` or `'1500.50'` -> `'1500.5'`).
  ///
  /// When [fractionDigits] is specified, formats to that exact fixed scale
  /// without floating-point conversion.
  String toExactString({int? fractionDigits}) {
    if (fractionDigits == null) {
      return amount.toString();
    }
    if (fractionDigits < 0) {
      throw ArgumentError.value(
        fractionDigits,
        'fractionDigits',
        'fractionDigits must be non-negative',
      );
    }
    return _padOrFormatScale(amount, fractionDigits);
  }

  /// Formats [amount] deterministically with ASCII grouping commas without
  /// converting to `double`.
  ///
  /// Example: `Money.fromString('15000.50').formatAmount(fractionDigits: 2)`
  /// returns `'15,000.50'`.
  String formatAmount({
    int? fractionDigits,
    String thousandsSeparator = ',',
    String decimalSeparator = '.',
  }) {
    final raw = fractionDigits == null
        ? amount.toString()
        : _padOrFormatScale(amount, fractionDigits);

    final isNeg = raw.startsWith('-');
    final unsigned = isNeg ? raw.substring(1) : raw;
    final parts = unsigned.split('.');
    final intPart = parts[0];
    final fracPart = parts.length > 1 ? parts[1] : null;

    final groupedInt = _groupThousands(intPart, thousandsSeparator);
    final prefix = isNeg ? '-' : '';
    if (fracPart == null || fracPart.isEmpty) {
      return '$prefix$groupedInt';
    }
    return '$prefix$groupedInt$decimalSeparator$fracPart';
  }

  /// Formats [amount] together with [currency] (e.g., `'15,000.50 YER'`).
  String formatWithCurrency({int? fractionDigits, String? currencyLabel}) {
    final formatted = formatAmount(fractionDigits: fractionDigits);
    return '$formatted ${currencyLabel ?? currency}';
  }

  /// Serializes exact [amount] as a JSON string and [currency] separately.
  Map<String, String> toJson() => <String, String>{
    'amount': amount.toString(),
    'currency': currency,
  };

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Money && other.amount == amount && other.currency == currency;
  }

  @override
  int get hashCode => Object.hash(amount, currency);

  @override
  String toString() => '${amount.toString()} $currency';

  void _assertSameCurrency(Money other) {
    if (currency != other.currency) {
      throw ArgumentError(
        'Cannot operate on different currencies: $currency vs ${other.currency}',
      );
    }
  }

  static String _normalizeCurrency(String currency) {
    final normalized = currency.trim().toUpperCase();
    if (normalized.isEmpty) {
      throw ArgumentError.value(
        currency,
        'currency',
        'Currency cannot be empty',
      );
    }
    return normalized;
  }

  static String _padOrFormatScale(Decimal value, int fractionDigits) {
    if (fractionDigits == 0) {
      return value.round(scale: 0).toBigInt().toString();
    }
    return value.toStringAsFixed(fractionDigits);
  }

  static String _groupThousands(String digits, String separator) {
    if (digits.length <= 3) return digits;
    final buffer = StringBuffer();
    final remainder = digits.length % 3;
    if (remainder != 0) {
      buffer.write(digits.substring(0, remainder));
      if (digits.length > remainder) {
        buffer.write(separator);
      }
    }
    for (var i = remainder; i < digits.length; i += 3) {
      buffer.write(digits.substring(i, i + 3));
      if (i + 3 < digits.length) {
        buffer.write(separator);
      }
    }
    return buffer.toString();
  }
}
