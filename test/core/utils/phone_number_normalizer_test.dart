import 'package:flutter_test/flutter_test.dart';

import 'package:debt_reminder/core/utils/phone_number_normalizer.dart';
import 'package:debt_reminder/core/utils/phone_number_result.dart';

void main() {
  group('PhoneNumberNormalizer', () {
    test('normalizes valid Yemen local mobile numbers preserving original', () {
      final samples = <String, String>{
        '0771234567': '+967771234567',
        '0712345678': '+967712345678',
        '0731234567': '+967731234567',
        '0701234567': '+967701234567',
        '0781234567': '+967781234567',
        '771234567': '+967771234567',
        '077-123-4567': '+967771234567',
      };

      for (final entry in samples.entries) {
        final result = normalizePhoneNumber(entry.key);
        expect(result.isValid, isTrue, reason: 'Failed for ${entry.key}');
        expect(result.isAmbiguous, isFalse);
        expect(result.normalizedNumber, entry.value);
        expect(result.regionCode, 'YE');
        expect(result.originalInput, entry.key);
        expect(result.error, isNull);
      }
    });

    test('normalizes Yemen landline numbers with leading zero', () {
      final result = normalizePhoneNumber('01234567');
      expect(result.isValid, isTrue);
      expect(result.normalizedNumber, '+9671234567');
      expect(result.regionCode, 'YE');
      expect(result.originalInput, '01234567');
    });

    test('normalizes valid Yemen international and Arabic-Indic inputs', () {
      const inputs = <String>[
        '+967771234567',
        '+967 77 123 4567',
        '00967771234567',
        '00967 771 234 567',
        '\u200F٠٧٧١٢٣٤٥٦٧\u200E',
        '+٩٦٧٧٧١٢٣٤٥٦٧',
      ];

      for (final input in inputs) {
        final result = normalizePhoneNumber(input);
        expect(result.isValid, isTrue, reason: 'Failed for $input');
        expect(result.normalizedNumber, '+967771234567');
        expect(result.regionCode, 'YE');
        expect(result.originalInput, input);
      }
    });

    test('normalizes valid international numbers across regions', () {
      final saudi = normalizePhoneNumber('+966501234567');
      expect(saudi.isValid, isTrue);
      expect(saudi.normalizedNumber, '+966501234567');
      expect(saudi.regionCode, 'SA');

      final saudiExitCode = normalizePhoneNumber('00966501234567');
      expect(saudiExitCode.isValid, isTrue);
      expect(saudiExitCode.normalizedNumber, '+966501234567');
      expect(saudiExitCode.regionCode, 'SA');
      expect(saudiExitCode.originalInput, '00966501234567');

      final us = normalizePhoneNumber('+1 (212) 555-0199');
      expect(us.isValid, isTrue);
      expect(us.normalizedNumber, '+12125550199');
      expect(us.regionCode, 'US');

      final uk = normalizePhoneNumber('+44 20 7946 0958');
      expect(uk.isValid, isTrue);
      expect(uk.normalizedNumber, '+442079460958');
      expect(uk.regionCode, 'GB');
    });

    test('supports non-YE defaultRegion when explicitly provided', () {
      final result = normalizePhoneNumber('0501234567', defaultRegion: 'SA');
      expect(result.isValid, isTrue);
      expect(result.normalizedNumber, '+966501234567');
      expect(result.regionCode, 'SA');
    });

    test('rejects empty and invisible-only inputs', () {
      for (final input in const ['', '   ', '\u200F\u200E']) {
        final result = normalizePhoneNumber(input);
        expect(result.isValid, isFalse);
        expect(result.isAmbiguous, isFalse);
        expect(result.normalizedNumber, isNull);
        expect(result.error, PhoneNumberValidationError.empty);
        expect(result.originalInput, input);
      }
    });

    test('rejects inputs containing letters or unsupported symbols', () {
      for (final input in const [
        '771234567abc',
        'abc',
        '0771234567 ext 12',
        '077#1234567',
        'رقم: 0771234567',
      ]) {
        final result = normalizePhoneNumber(input);
        expect(result.isValid, isFalse, reason: 'Should reject $input');
        expect(result.isAmbiguous, isFalse);
        expect(result.normalizedNumber, isNull);
        expect(result.error, PhoneNumberValidationError.invalidCharacters);
      }
    });

    test('rejects incomplete numbers without fabricating digits', () {
      for (final input in const ['077123', '7712', '00000', '0']) {
        final result = normalizePhoneNumber(input);
        expect(result.isValid, isFalse, reason: 'Should reject $input');
        expect(result.isAmbiguous, isFalse);
        expect(result.normalizedNumber, isNull);
        expect(result.error, PhoneNumberValidationError.incomplete);
      }
    });

    test('rejects too-long numbers and malformed + placements', () {
      final tooLong = normalizePhoneNumber('+9677712345678901234');
      expect(tooLong.isValid, isFalse);
      expect(tooLong.error, PhoneNumberValidationError.tooLong);

      final midPlus = normalizePhoneNumber('967+771234567');
      expect(midPlus.isValid, isFalse);
      expect(midPlus.error, PhoneNumberValidationError.invalidFormat);

      final doublePlus = normalizePhoneNumber('++967771234567');
      expect(doublePlus.isValid, isFalse);
      expect(doublePlus.error, PhoneNumberValidationError.invalidFormat);
    });

    test('rejects invalid Yemen prefixes and invalid defaultRegion', () {
      final invalidPrefix = normalizePhoneNumber('0791234567');
      expect(invalidPrefix.isValid, isFalse);
      expect(invalidPrefix.isAmbiguous, isFalse);
      expect(invalidPrefix.error, PhoneNumberValidationError.invalidFormat);

      final badRegion = normalizePhoneNumber('0771234567', defaultRegion: 'XX');
      expect(badRegion.isValid, isFalse);
      expect(badRegion.error, PhoneNumberValidationError.invalidRegion);
    });

    test('flags ambiguous international numbers missing + or 00 prefix', () {
      final missingPrefix = normalizePhoneNumber('966501234567');
      expect(missingPrefix.isValid, isFalse);
      expect(missingPrefix.isAmbiguous, isTrue);
      expect(missingPrefix.normalizedNumber, isNull);
      expect(
        missingPrefix.error,
        PhoneNumberValidationError.ambiguousMissingCountryPrefix,
      );
      expect(missingPrefix.regionCode, 'SA');
      expect(missingPrefix.originalInput, '966501234567');
    });

    test('flags cells containing multiple candidate phone numbers', () {
      for (final input in const [
        '0771234567 / 0712345678',
        '771234567, 731234567',
        '0771234567\n0712345678',
        '0771234567 - 0712345678',
      ]) {
        final result = normalizePhoneNumber(input);
        expect(result.isValid, isFalse, reason: 'Failed for $input');
        expect(result.isAmbiguous, isTrue);
        expect(result.normalizedNumber, isNull);
        expect(
          result.error,
          PhoneNumberValidationError.ambiguousMultipleNumbers,
        );
      }
    });
  });
}
