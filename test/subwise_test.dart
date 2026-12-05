import 'package:flutter_test/flutter_test.dart';
import 'package:subwise/src/models.dart';
import 'package:subwise/src/money.dart';
import 'package:subwise/src/csv_io.dart';

Subscription make({
  String id = 'a',
  String name = 'Netflix',
  int priceCents = 1299,
  String currency = 'USD',
  BillingCycle cycle = BillingCycle.monthly,
  int intervalDays = 30,
  int? renewalDate,
  int? trialEndDate,
  SubStatus status = SubStatus.active,
}) =>
    Subscription(
      id: id,
      name: name,
      iconKey: 'tv',
      colorValue: 0xFF161B3C,
      category: 'streaming',
      priceCents: priceCents,
      currency: currency,
      cycle: cycle,
      intervalDays: intervalDays,
      startDate: 1700000000000,
      renewalDate: renewalDate ?? 1700000000000,
      trialEndDate: trialEndDate,
      status: status,
      createdAt: 1700000000000,
      updatedAt: 1700000000000,
    );

void main() {
  test('subscription map roundtrip', () {
    final s = make(trialEndDate: 1700100000000);
    final back = Subscription.fromMap(s.toMap());
    expect(back.name, 'Netflix');
    expect(back.priceCents, 1299);
    expect(back.cycle, BillingCycle.monthly);
    expect(back.trialEndDate, 1700100000000);
    expect(back.remindDaysBefore, [3, 1]);
    expect(back.status, SubStatus.active);
  });

  test('monthly normalization', () {
    expect(make(priceCents: 1200, cycle: BillingCycle.monthly).monthlyCents, 1200);
    expect(make(priceCents: 1200, cycle: BillingCycle.yearly).monthlyCents, 100);
    expect(make(priceCents: 700, cycle: BillingCycle.weekly).monthlyCents,
        closeTo(3033.33, 0.01));
    expect(
        make(priceCents: 1000, cycle: BillingCycle.customDays, intervalDays: 10)
            .monthlyCents,
        closeTo(3043.75, 0.01));
  });

  test('yearly is 12x monthly', () {
    final s = make(priceCents: 1599);
    expect(s.yearlyCents, closeTo(s.monthlyCents * 12, 0.001));
  });

  test('nextRenewalAfter advances past now', () {
    final start = DateTime(2024, 1, 31).millisecondsSinceEpoch;
    final s = make(renewalDate: start, cycle: BillingCycle.monthly);
    final now = DateTime(2024, 3, 15).millisecondsSinceEpoch;
    final next = s.nextRenewalAfter(now);
    expect(next, greaterThan(now));
    // 31 Jan -> Feb 31 rolls to Mar 2, still <= now -> Apr 2.
    expect(DateTime.fromMillisecondsSinceEpoch(next).month, 4);
  });

  test('weekly renewal steps by 7 days', () {
    final start = DateTime(2024, 6, 1).millisecondsSinceEpoch;
    final s = make(renewalDate: start, cycle: BillingCycle.weekly);
    final now = DateTime(2024, 6, 20).millisecondsSinceEpoch;
    final next = DateTime.fromMillisecondsSinceEpoch(s.nextRenewalAfter(now));
    expect(next.difference(DateTime(2024, 6, 1)).inDays % 7, 0);
    expect(next.isAfter(DateTime.fromMillisecondsSinceEpoch(now)), isTrue);
  });

  test('parse prices', () {
    expect(parsePriceToCents('12.99', 'USD'), 1299);
    expect(parsePriceToCents('12,99', 'USD'), 1299);
    expect(parsePriceToCents('45', 'QAR'), 4500);
    expect(parsePriceToCents('garbage', 'USD'), isNull);
    expect(parsePriceToCents('', 'USD'), isNull);
    expect(parsePriceToCents('-5', 'USD'), isNull);
  });

  test('format money', () {
    expect(formatMoney(1299, 'USD'), '\$12.99');
    expect(formatMoney(4500, 'QAR'), '45.00 ر.ق');
    expect(formatMoney(100, 'JPY'), '¥100'); // JPY: 0 decimals, minor unit == yen
  });

  test('csv roundtrip', () {
    final now = DateTime.now().millisecondsSinceEpoch;
    final csv = CsvIO.export([
      make(name: 'Spotify', priceCents: 999, currency: 'EUR'),
      make(id: 'b', name: 'Gym', priceCents: 30000, currency: 'QAR', cycle: BillingCycle.yearly),
    ]);
    final back = CsvIO.importCsv(csv, nowMs: now);
    expect(back.length, 2);
    expect(back[0].name, 'Spotify');
    expect(back[0].priceCents, 999);
    expect(back[0].currency, 'EUR');
    expect(back[1].cycle, BillingCycle.yearly);
  });

  test('csv import rejects junk', () {
    expect(() => CsvIO.importCsv('hello world', nowMs: 0), throwsFormatException);
    expect(() => CsvIO.importCsv('name,price\nonly-name,', nowMs: 0),
        throwsFormatException);
  });

  test('csv import custom cycle', () {
    final csv = 'name,price,currency,cycle\nVPN,5.00,USD,every_90_days';
    final back = CsvIO.importCsv(csv, nowMs: 0);
    expect(back.single.cycle, BillingCycle.customDays);
    expect(back.single.intervalDays, 90);
  });
}
