import 'package:intl/intl.dart';

class CurrencyConfig {
  const CurrencyConfig({
    required this.code,
    required this.symbol,
    required this.locale,
    required this.decimalPlaces,
  });

  final String code;
  final String symbol;
  final String locale;
  final int decimalPlaces;

  static const currencies = <String, CurrencyConfig>{
    'PHP': CurrencyConfig(
      code: 'PHP',
      symbol: '₱',
      locale: 'en_PH',
      decimalPlaces: 2,
    ),
    'USD': CurrencyConfig(
      code: 'USD',
      symbol: '\$',
      locale: 'en_US',
      decimalPlaces: 2,
    ),
    'EUR': CurrencyConfig(
      code: 'EUR',
      symbol: '€',
      locale: 'de_DE',
      decimalPlaces: 2,
    ),
    'JPY': CurrencyConfig(
      code: 'JPY',
      symbol: '¥',
      locale: 'ja_JP',
      decimalPlaces: 0,
    ),
    'GBP': CurrencyConfig(
      code: 'GBP',
      symbol: '£',
      locale: 'en_GB',
      decimalPlaces: 2,
    ),
  };

  static CurrencyConfig forCode(String code) =>
      currencies[code] ?? currencies['PHP']!;
}

class ParsedAmount {
  const ParsedAmount(this.minorUnits);

  final int minorUnits;
}

class AmountParseResult {
  const AmountParseResult.success(this.minorUnits) : error = null;
  const AmountParseResult.failure(this.error) : minorUnits = null;

  final int? minorUnits;
  final String? error;
}

class CurrencyFormatter {
  CurrencyFormatter(this.config);

  final CurrencyConfig config;

  int get factor => 1 * (config.decimalPlaces == 0 ? 1 : 100);

  AmountParseResult parse(String input) {
    final trimmed = input.trim().replaceAll(',', '');
    if (trimmed.isEmpty) {
      return const AmountParseResult.failure('Enter an amount');
    }

    final pattern = config.decimalPlaces == 0
        ? RegExp(r'^\d+$')
        : RegExp(r'^\d+(?:\.\d{1,' + config.decimalPlaces.toString() + r'})?$');
    if (!pattern.hasMatch(trimmed)) {
      return AmountParseResult.failure(
        config.decimalPlaces == 0
            ? 'Use a whole number only'
            : 'Use at most ${config.decimalPlaces} decimal places',
      );
    }

    final parts = trimmed.split('.');
    final whole = int.tryParse(parts.first);
    if (whole == null) {
      return const AmountParseResult.failure('Enter a valid amount');
    }

    final fraction = parts.length == 2 ? parts[1] : '';
    final padded = fraction.padRight(config.decimalPlaces, '0');
    final fractionUnits = config.decimalPlaces == 0
        ? 0
        : (int.tryParse(padded) ?? -1);
    if (fractionUnits < 0) {
      return const AmountParseResult.failure('Enter a valid amount');
    }

    final minor = whole * factor + fractionUnits;
    if (minor <= 0) {
      return const AmountParseResult.failure('Amount must be greater than 0');
    }
    return AmountParseResult.success(minor);
  }

  String format(int minorUnits) {
    final formatter = NumberFormat.currency(
      locale: config.locale,
      symbol: config.symbol,
      decimalDigits: config.decimalPlaces,
    );
    final value = minorUnits / factor;
    return formatter.format(value);
  }

  String semanticsLabel(int minorUnits) {
    final amount = minorUnits / factor;
    final unit = minorUnits == factor ? config.code : config.code;
    return '${amount.toStringAsFixed(config.decimalPlaces)} $unit';
  }
}
