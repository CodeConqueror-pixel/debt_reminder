import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:debt_reminder/core/utils/money.dart';
import 'package:debt_reminder/core/utils/money_parser.dart';

void main() {
  group('Money', () {
    test('constructs integer and fractional amounts with exact precision', () {
      final intMoney = Money.fromInt(1500);
      expect(intMoney.amount, Decimal.fromInt(1500));
      expect(intMoney.currency, 'YER');

      final fracMoney = Money.fromString('1500.50', currency: 'sar');
      expect(fracMoney.amount, Decimal.parse('1500.50'));
      expect(fracMoney.currency, 'SAR');
      expect(fracMoney.toExactString(fractionDigits: 2), '1500.50');
    });

    test('avoids binary floating-point rounding errors', () {
      final a = Money.fromString('0.1');
      final b = Money.fromString('0.2');
      final sum = a + b;
      expect(sum, Money.fromString('0.3'));
      expect(sum.toExactString(), '0.3');

      final diff = Money.fromString('19.99') - Money.fromString('19.90');
      expect(diff, Money.fromString('0.09'));
      expect(diff.toExactString(fractionDigits: 2), '0.09');

      final large =
          Money.fromString('99999999999999999.99') + Money.fromString('0.01');
      expect(large.toExactString(), '100000000000000000');
    });

    test('supports comparisons and unary negation on matching currencies', () {
      final low = Money.fromString('100.25');
      final high = Money.fromString('100.50');
      final equal = Money.fromString('100.250');

      expect(low < high, isTrue);
      expect(low <= equal, isTrue);
      expect(high > low, isTrue);
      expect(high >= low, isTrue);
      expect(low == equal, isTrue);
      expect((-low).amount, Decimal.parse('-100.25'));
      expect((-low).isNegative, isTrue);
    });

    test('throws ArgumentError when operating across different currencies', () {
      final yer = Money.fromString('1000', currency: 'YER');
      final sar = Money.fromString('100', currency: 'SAR');

      expect(() => yer + sar, throwsArgumentError);
      expect(() => yer - sar, throwsArgumentError);
      expect(() => yer.compareTo(sar), throwsArgumentError);
      expect(() => yer < sar, throwsArgumentError);
      expect(yer == sar, isFalse);
    });

    test('serializes and deserializes without precision loss', () {
      final original = Money.fromString('12345.6789', currency: 'USD');
      final json = original.toJson();

      expect(json, {'amount': '12345.6789', 'currency': 'USD'});
      expect(Money.fromJson(json), original);
    });

    test('formats amounts deterministically without double conversion', () {
      final amount = Money.fromString('1500000.5', currency: 'YER');
      expect(amount.formatAmount(fractionDigits: 2), '1,500,000.50');
      expect(amount.formatWithCurrency(fractionDigits: 2), '1,500,000.50 YER');

      final negative = Money.fromString('-1234.50', currency: 'YER');
      expect(negative.formatAmount(fractionDigits: 2), '-1,234.50');
    });

    test('applies explicit rounding modes without mutating original', () {
      final positive = Money.fromString('10.255');
      expect(
        positive.round(scale: 2, mode: MoneyRoundingMode.halfUp),
        Money.fromString('10.26'),
      );
      expect(
        positive.round(scale: 2, mode: MoneyRoundingMode.floor),
        Money.fromString('10.25'),
      );
      expect(
        positive.round(scale: 2, mode: MoneyRoundingMode.ceil),
        Money.fromString('10.26'),
      );
      expect(
        positive.round(scale: 2, mode: MoneyRoundingMode.truncate),
        Money.fromString('10.25'),
      );

      final negative = Money.fromString('-10.255');
      expect(
        negative.round(scale: 2, mode: MoneyRoundingMode.halfUp),
        Money.fromString('-10.26'),
      );
      expect(
        negative.round(scale: 2, mode: MoneyRoundingMode.floor),
        Money.fromString('-10.26'),
      );
      expect(
        negative.round(scale: 2, mode: MoneyRoundingMode.ceil),
        Money.fromString('-10.25'),
      );
      expect(
        negative.round(scale: 2, mode: MoneyRoundingMode.truncate),
        Money.fromString('-10.25'),
      );

      // Original remains unrounded.
      expect(positive.toExactString(), '10.255');
    });
  });

  group('MoneyParser', () {
    test('parses integers, fractions, and approved comma grouping', () {
      final cases = <String, String>{
        '1500': '1500',
        '1500.50': '1500.5',
        '0.75': '0.75',
        '1,500': '1500',
        '1,234,567.89': '1234567.89',
        '-250.25': '-250.25',
        '+100': '100',
      };

      for (final entry in cases.entries) {
        final result = MoneyParser.parse(entry.key);
        expect(result.isValid, isTrue, reason: 'Failed for ${entry.key}');
        expect(result.money!.amount, Decimal.parse(entry.value));
        expect(result.money!.currency, 'YER');
        expect(result.originalInput, entry.key);
      }
    });

    test('does not silently round imported fractional precision', () {
      final result = MoneyParser.parse('1500.555');
      expect(result.isValid, isTrue);
      expect(result.money!.toExactString(), '1500.555');
    });

    test('parses Arabic-Indic digits and Arabic separators', () {
      final result1 = MoneyParser.parse('١٥٠٠٫٥٠');
      expect(result1.isValid, isTrue);
      expect(result1.money, Money.fromString('1500.50'));

      final result2 = MoneyParser.parse('١٬٢٥٠٬٠٠٠٫٧٥', currency: 'SAR');
      expect(result2.isValid, isTrue);
      expect(result2.money, Money.fromString('1250000.75', currency: 'SAR'));

      final persian = MoneyParser.parse('۱۲۳۴.۵');
      expect(persian.isValid, isTrue);
      expect(persian.money, Money.fromString('1234.5'));
    });

    test('rejects empty and invalid-character monetary inputs', () {
      expect(MoneyParser.parse('').error, MoneyParseError.empty);
      expect(MoneyParser.parse('   ').error, MoneyParseError.empty);

      for (final bad in const ['1500 YER', 'abc', 'NaN', '1 500', '1e5']) {
        final result = MoneyParser.parse(bad);
        expect(result.isValid, isFalse, reason: 'Should reject $bad');
        expect(result.money, isNull);
        expect(result.error, MoneyParseError.invalidCharacters);
      }
    });

    test('rejects malformed and ambiguous separator inputs', () {
      for (final ambiguous in const [
        '1,50',
        '1,5',
        '1,2345',
        '1,23,456',
        '1.500,25',
        '1.2.3',
        '1,234.56,7',
      ]) {
        final result = MoneyParser.parse(ambiguous);
        expect(result.isValid, isFalse, reason: 'Should reject $ambiguous');
        expect(result.money, isNull);
        expect(result.error, MoneyParseError.ambiguousSeparator);
      }

      for (final malformed in const [
        '.50',
        '100.',
        '--100',
        '100-',
        '+',
        '.',
      ]) {
        final result = MoneyParser.parse(malformed);
        expect(result.isValid, isFalse, reason: 'Should reject $malformed');
        expect(result.money, isNull);
        expect(result.error, MoneyParseError.malformedFormat);
      }
    });
  });
}
