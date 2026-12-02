import 'package:cash_trail/core/formatters/currency_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CurrencyFormatter', () {
    test('converts PHP pesos to minor units and back', () {
      final formatter = CurrencyFormatter(CurrencyConfig.forCode('PHP'));

      expect(formatter.parse('12.50').minorUnits, 1250);
      expect(formatter.format(1250), '₱12.50');
    });

    test('parses grouped and ungrouped decimal input', () {
      final formatter = CurrencyFormatter(CurrencyConfig.forCode('PHP'));

      expect(formatter.parse('1,250.50').minorUnits, 125050);
      expect(formatter.parse('1250.5').minorUnits, 125050);
    });

    test('rejects too many decimal places', () {
      final formatter = CurrencyFormatter(CurrencyConfig.forCode('PHP'));
      final result = formatter.parse('12.505');

      expect(result.minorUnits, isNull);
      expect(result.error, isNotNull);
    });

    test('JPY uses zero decimal places', () {
      final formatter = CurrencyFormatter(CurrencyConfig.forCode('JPY'));

      expect(formatter.parse('1250').minorUnits, 1250);
      expect(formatter.parse('1250.5').minorUnits, isNull);
    });
  });
}
