import 'package:decimal/decimal.dart';

import '../constants/app_constants.dart';
import 'money.dart';

/// Categorized errors produced by [MoneyParser.parse].
enum MoneyParseError {
  /// Input string is empty or whitespace-only.
  empty,

  /// Input contains non-numeric characters or unsupported symbols.
  invalidCharacters,

  /// Input contains multiple decimal points or ambiguous grouping separators.
  ambiguousSeparator,

  /// Input is structurally malformed (e.g., dangling dot or sign).
  malformedFormat,

  /// Currency code is empty or invalid.
  invalidCurrency,
}

/// Immutable outcome of parsing a raw monetary string into [Money].
final class MoneyParseResult {
  /// Creates a [MoneyParseResult].
  const MoneyParseResult({
    required this.originalInput,
    required this.money,
    required this.isValid,
    required this.error,
  });

  /// Creates a successful parse result.
  const MoneyParseResult.valid({
    required this.originalInput,
    required Money this.money,
  }) : isValid = true,
       error = null;

  /// Creates a failed parse result.
  const MoneyParseResult.invalid({
    required this.originalInput,
    required MoneyParseError this.error,
  }) : money = null,
       isValid = false;

  /// Exact raw string received by the parser.
  final String originalInput;

  /// Parsed [Money] value when [isValid] is `true`; otherwise `null`.
  final Money? money;

  /// Whether parsing succeeded without ambiguity or formatting errors.
  final bool isValid;

  /// Error reason when [isValid] is `false`.
  final MoneyParseError? error;
}

/// Strict, exact decimal parser for user and spreadsheet monetary values.
///
/// Rules:
/// - Converts Arabic-Indic digits (`٠`..`٩`) and Extended Arabic-Indic digits
///   (`۰`..`۹`) to ASCII `0`..`9`.
/// - Converts Arabic decimal separator `٫` (U+066B) to `.` and Arabic
///   thousands separator `٬` (U+066C) to `,`.
/// - Accepts valid 3-digit comma grouping (`1,500`, `1,234,567.89`).
/// - Rejects ambiguous separator patterns (e.g., `1,50`, `1,5`, `1.500,25`,
///   `1,23,456`, `1.2.3`) rather than guessing decimal vs thousands semantics.
/// - Never uses binary floating-point (`double`) and never silently rounds.
abstract final class MoneyParser {
  static final RegExp _directionalMarks = RegExp(
    r'[\u200E\u200F\u202A-\u202E\u2066-\u2069\uFEFF]',
  );
  static final RegExp _allowedChars = RegExp(r'^[0-9,+\-.]+$');
  static final RegExp _validGroupedInteger = RegExp(r'^\d{1,3}(,\d{3})+$');
  static final RegExp _plainInteger = RegExp(r'^\d+$');

  /// Parses [input] with [currency] without throwing on malformed input.
  static MoneyParseResult parse(
    String input, {
    String currency = AppConstants.defaultCurrency,
  }) {
    final normalizedCurrency = currency.trim().toUpperCase();
    if (normalizedCurrency.isEmpty) {
      return MoneyParseResult.invalid(
        originalInput: input,
        error: MoneyParseError.invalidCurrency,
      );
    }

    final normalized = _normalizeNumeralsAndMarks(input);
    if (normalized.isEmpty) {
      return MoneyParseResult.invalid(
        originalInput: input,
        error: MoneyParseError.empty,
      );
    }

    // Reject internal whitespace (e.g., "1 500" or "15 00.50") or invalid chars.
    if (!_allowedChars.hasMatch(normalized)) {
      return MoneyParseResult.invalid(
        originalInput: input,
        error: MoneyParseError.invalidCharacters,
      );
    }

    var sign = '';
    var body = normalized;
    if (body.startsWith('+') || body.startsWith('-')) {
      sign = body[0];
      body = body.substring(1);
    }

    if (body.isEmpty || body.contains('+') || body.contains('-')) {
      return MoneyParseResult.invalid(
        originalInput: input,
        error: MoneyParseError.malformedFormat,
      );
    }

    final dotCount = '.'.allMatches(body).length;
    final commaCount = ','.allMatches(body).length;

    if (dotCount > 1) {
      return MoneyParseResult.invalid(
        originalInput: input,
        error: MoneyParseError.ambiguousSeparator,
      );
    }

    late final String canonicalUnsigned;
    if (dotCount == 1) {
      final dotIndex = body.indexOf('.');
      final intPart = body.substring(0, dotIndex);
      final fracPart = body.substring(dotIndex + 1);

      // Require digits on both sides (reject ".50" or "100.") and reject commas in fraction.
      if (intPart.isEmpty || fracPart.isEmpty || fracPart.contains(',')) {
        return MoneyParseResult.invalid(
          originalInput: input,
          error: commaCount > 0 && fracPart.contains(',')
              ? MoneyParseError.ambiguousSeparator
              : MoneyParseError.malformedFormat,
        );
      }

      if (commaCount > 0 && !_validGroupedInteger.hasMatch(intPart)) {
        return MoneyParseResult.invalid(
          originalInput: input,
          error: MoneyParseError.ambiguousSeparator,
        );
      }

      if (commaCount == 0 && !_plainInteger.hasMatch(intPart)) {
        return MoneyParseResult.invalid(
          originalInput: input,
          error: MoneyParseError.malformedFormat,
        );
      }

      if (!_plainInteger.hasMatch(fracPart)) {
        return MoneyParseResult.invalid(
          originalInput: input,
          error: MoneyParseError.malformedFormat,
        );
      }

      canonicalUnsigned = '${intPart.replaceAll(',', '')}.$fracPart';
    } else if (commaCount > 0) {
      // Only commas present: accept ONLY strict 3-digit grouping (e.g., 1,500).
      // Patterns like "1,50" or "1,5" or "12,34,567" are ambiguous and rejected.
      if (!_validGroupedInteger.hasMatch(body)) {
        return MoneyParseResult.invalid(
          originalInput: input,
          error: MoneyParseError.ambiguousSeparator,
        );
      }
      canonicalUnsigned = body.replaceAll(',', '');
    } else {
      if (!_plainInteger.hasMatch(body)) {
        return MoneyParseResult.invalid(
          originalInput: input,
          error: MoneyParseError.malformedFormat,
        );
      }
      canonicalUnsigned = body;
    }

    final decimal = Decimal.tryParse('$sign$canonicalUnsigned');
    if (decimal == null) {
      return MoneyParseResult.invalid(
        originalInput: input,
        error: MoneyParseError.malformedFormat,
      );
    }

    return MoneyParseResult.valid(
      originalInput: input,
      money: Money(amount: decimal, currency: normalizedCurrency),
    );
  }

  static String _normalizeNumeralsAndMarks(String input) {
    final cleaned = input
        .replaceAll(_directionalMarks, '')
        .replaceAll('\u00A0', ' ')
        .trim();
    final buffer = StringBuffer();
    for (final rune in cleaned.runes) {
      if (rune >= 0x0660 && rune <= 0x0669) {
        buffer.writeCharCode(0x30 + (rune - 0x0660));
      } else if (rune >= 0x06F0 && rune <= 0x06F9) {
        buffer.writeCharCode(0x30 + (rune - 0x06F0));
      } else if (rune == 0x066B) {
        // Arabic decimal separator '٫'
        buffer.write('.');
      } else if (rune == 0x066C) {
        // Arabic thousands separator '٬'
        buffer.write(',');
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }
}
