import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'db.dart';
import 'models.dart';
import 'reminders.dart';
import 'l10n_strings.dart' show notifStrings;

/// App state: subscription list, settings, reminder rescheduling.
class AppState extends ChangeNotifier {
  List<Subscription> subs = [];
  bool loaded = false;

  String defaultCurrency = 'USD';
  String localeCode = ''; // '' = system
  bool onboarded = false;
  bool exactAlarms = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    defaultCurrency = prefs.getString('defaultCurrency') ?? 'USD';
    localeCode = prefs.getString('localeCode') ?? '';
    onboarded = prefs.getBool('onboarded') ?? false;
    await Reminders.instance.init();
    exactAlarms = Reminders.instance.exactAllowed;
    subs = await SubwiseDb.instance.allSubscriptions();
    loaded = true;
    notifyListeners();
    await _rescheduleAll();
  }

  Future<void> setDefaultCurrency(String c) async {
    defaultCurrency = c;
    (await SharedPreferences.getInstance()).setString('defaultCurrency', c);
    notifyListeners();
  }

  Future<void> setLocaleCode(String c) async {
    localeCode = c;
    (await SharedPreferences.getInstance()).setString('localeCode', c);
    notifyListeners();
  }

  Future<void> setOnboarded() async {
    onboarded = true;
    (await SharedPreferences.getInstance()).setBool('onboarded', true);
    notifyListeners();
  }

  Future<void> _rescheduleAll() async {
    final ns = notifStrings();
    for (final s in subs) {
      await Reminders.instance.scheduleFor(
        s,
        title: s.name,
        bodyRenewal: (days) => ns.renewalBody(s.name, days),
        bodyTrial: (days) => ns.trialBody(s.name, days),
        dayLabel: ns.dayLabel,
      );
    }
  }

  Future<void> save(Subscription s) async {
    // Record price changes.
    final existing = subs.where((e) => e.id == s.id);
    if (existing.isNotEmpty &&
        existing.first.priceCents != s.priceCents) {
      await SubwiseDb.instance.addPriceChange(PriceChange(
        id: 'pc-${s.updatedAt}-${s.id}',
        subscriptionId: s.id,
        oldCents: existing.first.priceCents,
        newCents: s.priceCents,
        currency: s.currency,
        changedAt: s.updatedAt,
      ));
    }
    await SubwiseDb.instance.upsert(s);
    subs = await SubwiseDb.instance.allSubscriptions();
    final ns = notifStrings();
    await Reminders.instance.scheduleFor(
      s,
      title: s.name,
      bodyRenewal: (days) => ns.renewalBody(s.name, days),
      bodyTrial: (days) => ns.trialBody(s.name, days),
      dayLabel: ns.dayLabel,
    );
    notifyListeners();
  }

  Future<void> remove(String id) async {
    final s = subs.where((e) => e.id == id);
    if (s.isNotEmpty) await Reminders.instance.cancelFor(s.first);
    await SubwiseDb.instance.delete(id);
    subs = await SubwiseDb.instance.allSubscriptions();
    notifyListeners();
  }

  /// Mark the subscription renewed: advance renewalDate by one period.
  Future<void> markRenewed(Subscription s) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await save(s.copyWith(
        renewalDate: s.nextRenewalAfter(now), updatedAt: now));
  }

  Future<void> setStatus(Subscription s, SubStatus status) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await save(s.copyWith(status: status, updatedAt: now));
  }

  Future<List<PriceChange>> historyFor(String id) =>
      SubwiseDb.instance.historyFor(id);

  Future<void> importSubs(List<Subscription> imported) async {
    for (final s in imported) {
      await SubwiseDb.instance.upsert(s);
    }
    subs = await SubwiseDb.instance.allSubscriptions();
    await _rescheduleAll();
    notifyListeners();
  }

  /// Pairs of subscriptions that look like duplicates (similar names).
  List<(Subscription, Subscription)> duplicates() {
    String norm(String s) =>
        s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF]'), '');
    final out = <(Subscription, Subscription)>[];
    for (var i = 0; i < subs.length; i++) {
      for (var j = i + 1; j < subs.length; j++) {
        final a = norm(subs[i].name), b = norm(subs[j].name);
        if (a.isEmpty || b.isEmpty) continue;
        if (a == b || (a.length >= 4 && b.contains(a)) || (b.length >= 4 && a.contains(b))) {
          out.add((subs[i], subs[j]));
        }
      }
    }
    return out;
  }
}
