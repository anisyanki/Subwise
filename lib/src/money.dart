/// Money and currency helpers. Pure Dart.

/// Currencies with their decimal places and display symbols.
class CurrencyInfo {
  final String code;
  final String symbol;
  final int decimals;
  const CurrencyInfo(this.code, this.symbol, this.decimals);
}

const Map<String, CurrencyInfo> kCurrencies = {
  'USD': CurrencyInfo('USD', '\$', 2),
  'EUR': CurrencyInfo('EUR', '€', 2),
  'GBP': CurrencyInfo('GBP', '£', 2),
  'QAR': CurrencyInfo('QAR', 'ر.ق', 2),
  'SAR': CurrencyInfo('SAR', 'ر.س', 2),
  'AED': CurrencyInfo('AED', 'د.إ', 2),
  'KWD': CurrencyInfo('KWD', 'د.ك', 3),
  'BHD': CurrencyInfo('BHD', 'د.ب', 3),
  'OMR': CurrencyInfo('OMR', 'ر.ع', 3),
  'JOD': CurrencyInfo('JOD', 'د.أ', 3),
  'EGP': CurrencyInfo('EGP', 'ج.م', 2),
  'MAD': CurrencyInfo('MAD', 'د.م.', 2),
  'TND': CurrencyInfo('TND', 'د.ت', 3),
  'DZD': CurrencyInfo('DZD', 'د.ج', 2),
  'TRY': CurrencyInfo('TRY', '₺', 2),
  'INR': CurrencyInfo('INR', '₹', 2),
  'PKR': CurrencyInfo('PKR', '₨', 2),
  'CAD': CurrencyInfo('CAD', '\$', 2),
  'AUD': CurrencyInfo('AUD', '\$', 2),
  'JPY': CurrencyInfo('JPY', '¥', 0),
  'CHF': CurrencyInfo('CHF', 'CHF', 2),
  'SEK': CurrencyInfo('SEK', 'kr', 2),
  'NGN': CurrencyInfo('NGN', '₦', 2),
  'BRL': CurrencyInfo('BRL', 'R\$', 2),
  'MXN': CurrencyInfo('MXN', '\$', 2),
};

CurrencyInfo currencyInfo(String code) =>
    kCurrencies[code.toUpperCase()] ?? CurrencyInfo(code.toUpperCase(), code.toUpperCase(), 2);

/// Parse user-entered text ("12.99", "12,99", "45") into cents for [code].
/// Returns null on garbage input.
int? parsePriceToCents(String input, String code) {
  var s = input.trim().replaceAll(' ', '');
  if (s.isEmpty) return null;
  // Normalize comma decimal when there is no dot.
  if (!s.contains('.') && s.contains(',')) {
    s = s.replaceAll(',', '.');
  } else {
    s = s.replaceAll(',', '');
  }
  final v = double.tryParse(s);
  if (v == null || v.isNaN || v < 0 || v > 100000000) return null;
  final dec = currencyInfo(code).decimals;
  return (v * _pow10(dec)).round();
}

int _pow10(int n) {
  var r = 1;
  for (var i = 0; i < n; i++) {
    r *= 10;
  }
  return r;
}

/// Format cents as a human string: 1299 USD -> "12.99" (no symbol).
String formatCents(num cents, String code) {
  final dec = currencyInfo(code).decimals;
  final v = cents / _pow10(dec);
  return v.toStringAsFixed(dec);
}

/// Format with currency symbol, honoring Arabic-style suffix symbols.
String formatMoney(num cents, String code, {bool arabic = false}) {
  final info = currencyInfo(code);
  final amount = formatCents(cents, code);
  final symbol = info.symbol;
  const suffixSymbols = {'QAR', 'SAR', 'AED', 'KWD', 'BHD', 'OMR', 'JOD', 'EGP', 'MAD', 'TND', 'DZD'};
  if (suffixSymbols.contains(info.code)) {
    return '$amount $symbol';
  }
  if (symbol == info.code) return '$amount ${info.code}';
  return '$symbol$amount';
}

/// Sum helper for a list of (currency, cents) pairs grouped by currency.
Map<String, double> groupTotals(Iterable<({String currency, double cents})> items) {
  final out = <String, double>{};
  for (final it in items) {
    out[it.currency] = (out[it.currency] ?? 0) + it.cents;
  }
  return out;
}
