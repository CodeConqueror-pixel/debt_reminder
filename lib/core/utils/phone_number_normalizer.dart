import 'package:phone_numbers_parser/phone_numbers_parser.dart';

import '../constants/app_constants.dart';
import 'phone_number_result.dart';

/// Normalizes and validates raw phone numbers into E.164 format while
/// preserving [PhoneNumberResult.originalInput] for auditing.
PhoneNumberResult normalizePhoneNumber(
  String input, {
  String defaultRegion = AppConstants.defaultRegion,
}) {
  return PhoneNumberNormalizer.normalize(input, defaultRegion: defaultRegion);
}

/// Pure-Dart phone number normalization utility backed by `phone_numbers_parser`.
abstract final class PhoneNumberNormalizer {
  static final RegExp _directionalMarks = RegExp(
    r'[\u200E\u200F\u202A-\u202E\u2066-\u2069\uFEFF]',
  );
  static final RegExp _allowedChars = RegExp(r'^[0-9+\s\-()./]+$');
  static final RegExp _multiNumberSeparators = RegExp(r'[,;|\n\r/]');

  /// Normalizes [input] using [defaultRegion] (defaults to Yemen `'YE'`).
  ///
  /// Leading zeros and `+` prefixes in [input] are preserved through parsing
  /// rather than stripped blindly, and invalid/ambiguous inputs return a typed
  /// [PhoneNumberResult] without throwing.
  static PhoneNumberResult normalize(
    String input, {
    String defaultRegion = AppConstants.defaultRegion,
  }) {
    final callerIso = _resolveIsoCode(defaultRegion);
    if (callerIso == null) {
      return PhoneNumberResult.invalid(
        originalInput: input,
        error: PhoneNumberValidationError.invalidRegion,
      );
    }

    final cleaned = _normalizeDigitsAndSpaces(input);
    if (cleaned.isEmpty) {
      return PhoneNumberResult.invalid(
        originalInput: input,
        error: PhoneNumberValidationError.empty,
      );
    }

    if (_looksLikeMultipleNumbers(cleaned)) {
      return PhoneNumberResult.ambiguous(
        originalInput: input,
        error: PhoneNumberValidationError.ambiguousMultipleNumbers,
      );
    }

    if (!_allowedChars.hasMatch(cleaned)) {
      return PhoneNumberResult.invalid(
        originalInput: input,
        error: PhoneNumberValidationError.invalidCharacters,
      );
    }

    if (!_hasValidPlusPlacement(cleaned)) {
      return PhoneNumberResult.invalid(
        originalInput: input,
        error: PhoneNumberValidationError.invalidFormat,
      );
    }

    final digitsOnly = cleaned.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) {
      return PhoneNumberResult.invalid(
        originalInput: input,
        error: PhoneNumberValidationError.invalidFormat,
      );
    }

    final hasExplicitPlus = cleaned.contains('+');
    final hasExitCodeZeroZero = digitsOnly.startsWith('00');

    // A bare "0" or repeated zeros can never be a valid number.
    if (RegExp(r'^0+$').hasMatch(digitsOnly)) {
      return PhoneNumberResult.invalid(
        originalInput: input,
        error: PhoneNumberValidationError.incomplete,
      );
    }

    try {
      final parsed = PhoneNumber.parse(cleaned, callerCountry: callerIso);

      if (parsed.isValid()) {
        return PhoneNumberResult.valid(
          originalInput: input,
          normalizedNumber: parsed.international,
          regionCode: parsed.isoCode.name,
        );
      }

      // If input has no explicit '+' or '00' international prefix and failed
      // default-region validation, check if prepending '+' forms a valid
      // foreign international number (e.g., "966501234567"). Rather than
      // fabricating '+' silently, flag it as ambiguous for operator review.
      if (!hasExplicitPlus && !hasExitCodeZeroZero) {
        final foreignCandidate = _tryForeignInternationalCandidate(
          digitsOnly: digitsOnly,
          callerIso: callerIso,
        );
        if (foreignCandidate != null) {
          return PhoneNumberResult.ambiguous(
            originalInput: input,
            error: PhoneNumberValidationError.ambiguousMissingCountryPrefix,
            regionCode: foreignCandidate.isoCode.name,
          );
        }
      }

      if (digitsOnly.length > 15) {
        return PhoneNumberResult.invalid(
          originalInput: input,
          regionCode: parsed.isoCode.name,
          error: PhoneNumberValidationError.tooLong,
        );
      }

      if (!parsed.isValidLength()) {
        return PhoneNumberResult.invalid(
          originalInput: input,
          regionCode: parsed.isoCode.name,
          error: _classifyInvalidLength(parsed),
        );
      }

      return PhoneNumberResult.invalid(
        originalInput: input,
        regionCode: parsed.isoCode.name,
        error: PhoneNumberValidationError.invalidFormat,
      );
    } on PhoneNumberException catch (e) {
      final error = switch (e.code) {
        Code.inputIsTooLong => PhoneNumberValidationError.tooLong,
        Code.notFound ||
        Code.invalid ||
        Code.invalidCountryCallingCode ||
        Code.invalidIsoCode => PhoneNumberValidationError.invalidFormat,
      };
      return PhoneNumberResult.invalid(originalInput: input, error: error);
    }
  }

  static IsoCode? _resolveIsoCode(String region) {
    final normalized = region.trim().toUpperCase();
    for (final code in IsoCode.values) {
      if (code.name == normalized) {
        return code;
      }
    }
    return null;
  }

  static String _normalizeDigitsAndSpaces(String input) {
    final buffer = StringBuffer();
    final stripped = input
        .replaceAll(_directionalMarks, '')
        .replaceAll('\u00A0', ' ')
        .trim();
    for (final rune in stripped.runes) {
      if (rune >= 0x0660 && rune <= 0x0669) {
        // Arabic-Indic digits ٠..٩
        buffer.writeCharCode(0x30 + (rune - 0x0660));
      } else if (rune >= 0x06F0 && rune <= 0x06F9) {
        // Extended Arabic-Indic digits ۰..۹
        buffer.writeCharCode(0x30 + (rune - 0x06F0));
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }

  static bool _looksLikeMultipleNumbers(String cleaned) {
    final segments = cleaned.split(_multiNumberSeparators);
    if (segments.length > 1) {
      final phoneLikeSegments = segments
          .where((s) => s.replaceAll(RegExp(r'[^0-9]'), '').length >= 6)
          .length;
      if (phoneLikeSegments >= 2) {
        return true;
      }
    }

    // Also catch two full phone numbers separated by whitespace/dash, e.g.
    // "0771234567 - 0712345678" or "771234567   712345678".
    final spacedGroups = cleaned.split(RegExp(r'\s+-\s+|\s{2,}'));
    if (spacedGroups.length > 1) {
      final fullGroups = spacedGroups
          .where((s) => s.replaceAll(RegExp(r'[^0-9]'), '').length >= 7)
          .length;
      if (fullGroups >= 2) {
        return true;
      }
    }

    return false;
  }

  static bool _hasValidPlusPlacement(String cleaned) {
    final firstPlus = cleaned.indexOf('+');
    if (firstPlus == -1) return true;
    // Reject multiple '+' signs.
    if (cleaned.indexOf('+', firstPlus + 1) != -1) return false;

    // '+' may only appear at the beginning (optionally inside leading '(').
    final beforePlus = cleaned.substring(0, firstPlus).trim();
    return beforePlus.isEmpty || beforePlus == '(';
  }

  static PhoneNumber? _tryForeignInternationalCandidate({
    required String digitsOnly,
    required IsoCode callerIso,
  }) {
    if (digitsOnly.length < 8) return null;
    try {
      final candidate = PhoneNumber.parse('+$digitsOnly');
      if (candidate.isValid() && candidate.isoCode != callerIso) {
        return candidate;
      }
    } on PhoneNumberException {
      return null;
    }
    return null;
  }

  static PhoneNumberValidationError _classifyInvalidLength(PhoneNumber parsed) {
    final effectiveNsn = parsed.nsn.startsWith('0')
        ? parsed.nsn.substring(1)
        : parsed.nsn;

    if (effectiveNsn.length < 7) {
      return PhoneNumberValidationError.incomplete;
    }
    if (parsed.isoCode == IsoCode.YE) {
      if (effectiveNsn.startsWith('7') && effectiveNsn.length < 9) {
        return PhoneNumberValidationError.incomplete;
      }
      if (effectiveNsn.length > 9) {
        return PhoneNumberValidationError.tooLong;
      }
      return PhoneNumberValidationError.invalidFormat;
    }
    if (effectiveNsn.length > 11) {
      return PhoneNumberValidationError.tooLong;
    }
    return PhoneNumberValidationError.invalidFormat;
  }
}
