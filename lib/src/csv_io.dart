import 'package:csv/csv.dart';
import 'models.dart';

/// CSV import/export for subscriptions. Header row required on import.
/// Columns: name, price, currency, cycle, start_date, renewal_date,
/// trial_end, status, payment_method, category, notes, shared, shared_with
class CsvIO {
  static const header = [
    'name', 'price', 'currency', 'cycle', 'start_date', 'renewal_date',
    'trial_end', 'status', 'payment_method', 'category', 'notes', 'shared',
    'shared_with'
  ];

  static String export(List<Subscription> subs) {
    final rows = <List<dynamic>>[header];
    for (final s in subs) {
      rows.add([
        s.name,
        (s.priceCents / 100).toStringAsFixed(2),
        s.currency,
        s.cycle == BillingCycle.customDays ? 'every_${s.intervalDays}_days' : s.cycle.name,
        _d(s.startDate),
        _d(s.renewalDate),
        s.trialEndDate == null ? '' : _d(s.trialEndDate!),
        s.status.name,
        s.paymentMethod,
        s.category,
        s.notes,
        s.shared ? 'yes' : 'no',
        s.sharedWith.toString(),
      ]);
    }
    return const ListToCsvConverter().convert(rows);
  }

  /// Parse CSV text into subscriptions. Throws FormatException with a
  /// human-readable message when the header is missing or a row is invalid.
  static List<Subscription> importCsv(String text, {required int nowMs}) {
    final rows = const CsvToListConverter(eol: '\n', shouldParseNumbers: false)
        .convert(text.replaceAll('\r\n', '\n').replaceAll('\r', '\n'));
    if (rows.isEmpty) throw const FormatException('empty');
    final head = rows.first.map((e) => e.toString().trim().toLowerCase()).toList();
    final nameIdx = head.indexOf('name');
    final priceIdx = head.indexOf('price');
    if (nameIdx < 0 || priceIdx < 0) {
      throw const FormatException('missing name/price columns');
    }
    int col(String key, int fallback) => head.indexOf(key) >= 0 ? head.indexOf(key) : fallback;
    final cur = col('currency', -1), cyc = col('cycle', -1), sd = col('start_date', -1),
        rd = col('renewal_date', -1), te = col('trial_end', -1), st = col('status', -1),
        pm = col('payment_method', -1), cat = col('category', -1), nt = col('notes', -1),
        sh = col('shared', -1), sw = col('shared_with', -1);

    final out = <Subscription>[];
    for (var i = 1; i < rows.length; i++) {
      final r = rows[i];
      if (r.isEmpty || r.every((e) => e.toString().trim().isEmpty)) continue;
      String cell(int idx) => idx >= 0 && idx < r.length ? r[idx].toString().trim() : '';
      final name = cell(nameIdx);
      final price = double.tryParse(cell(priceIdx).replaceAll(',', '.'));
      if (name.isEmpty || price == null) {
        throw FormatException('row ${i + 1}: bad name or price');
      }
      final currency = cell(cur).isEmpty ? 'USD' : cell(cur).toUpperCase();
      final cycleTxt = cell(cyc).toLowerCase();
      BillingCycle cycle = BillingCycle.monthly;
      var interval = 30;
      if (cycleTxt.startsWith('every_') && cycleTxt.endsWith('_days')) {
        cycle = BillingCycle.customDays;
        interval = int.tryParse(cycleTxt.substring(6, cycleTxt.length - 5)) ?? 30;
      } else if (cycleTxt == 'weekly' || cycleTxt == 'week') {
        cycle = BillingCycle.weekly;
      } else if (cycleTxt == 'yearly' || cycleTxt == 'annual' || cycleTxt == 'year') {
        cycle = BillingCycle.yearly;
      }
      final start = _parseDate(cell(sd)) ?? nowMs;
      var renewal = _parseDate(cell(rd));
      if (renewal == null) {
        // Default: one period after start.
        final d = DateTime.fromMillisecondsSinceEpoch(start);
        renewal = cycle == BillingCycle.yearly
            ? DateTime(d.year + 1, d.month, d.day).millisecondsSinceEpoch
            : cycle == BillingCycle.weekly
                ? d.add(const Duration(days: 7)).millisecondsSinceEpoch
                : DateTime(d.year, d.month + 1, d.day).millisecondsSinceEpoch;
      }
      final cents = (price * 100).round();
      out.add(Subscription(
        id: 'csv-$nowMs-$i',
        name: name,
        iconKey: 'star',
        colorValue: 0xFF161B3C,
        category: cell(cat).isEmpty ? 'other' : cell(cat).toLowerCase(),
        priceCents: cents,
        currency: currency,
        cycle: cycle,
        intervalDays: interval,
        startDate: start,
        renewalDate: renewal,
        trialEndDate: _parseDate(cell(te)),
        status: statusFromKey(cell(st)),
        paymentMethod: cell(pm),
        notes: cell(nt),
        shared: cell(sh).toLowerCase() == 'yes' || cell(sh) == '1',
        sharedWith: int.tryParse(cell(sw)) ?? 0,
        createdAt: nowMs,
        updatedAt: nowMs,
      ));
    }
    if (out.isEmpty) throw const FormatException('no data rows');
    return out;
  }

  static String _d(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String two(int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  static int? _parseDate(String s) {
    if (s.isEmpty) return null;
    final d = DateTime.tryParse(s);
    return d?.millisecondsSinceEpoch;
  }
}
