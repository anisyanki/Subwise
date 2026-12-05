import 'package:flutter/material.dart';
import '../main.dart' show daysUntil, countdownText;
import '../src/l10n.dart';
import '../src/models.dart';
import '../src/money.dart';
import '../src/state.dart';
import '../src/theme.dart';
import 'icons.dart';
import 'detail_page.dart';

class InsightsPage extends StatelessWidget {
  final AppState state;
  const InsightsPage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = L10n.of(context);
    final active = state.subs.where((e) => e.status == SubStatus.active).toList();

    // Totals per currency.
    final monthly = <String, double>{};
    for (final e in active) {
      monthly[e.currency] = (monthly[e.currency] ?? 0) + e.monthlyCents;
    }
    final currencies = monthly.keys.toList();

    // By category (per currency, using default/most common currency view).
    final byCat = <String, double>{};
    for (final e in active) {
      byCat[e.category] = (byCat[e.category] ?? 0) + e.monthlyCents;
    }
    final catEntries = byCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final maxCat = catEntries.isEmpty ? 1.0 : catEntries.first.value;

    // Savings: monthly-billed subs switched to yearly at ~17% discount
    // (two months free), a common annual-plan saving.
    final savings = <String, double>{};
    for (final e in active.where((e) => e.cycle == BillingCycle.monthly)) {
      savings[e.currency] = (savings[e.currency] ?? 0) + e.monthlyCents * 12 * 0.17;
    }

    final dups = state.duplicates();
    final trials = active.where((e) => e.isInTrial).toList()
      ..sort((a, b) => a.trialEndDate!.compareTo(b.trialEndDate!));

    return Scaffold(
      appBar: AppBar(title: Text(s.t('tabInsights'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${active.length} ${s.t('activeCount')}',
                    style: SubwiseTheme.text(context, s.t('activeCount'), size: 13, color: SubwiseTheme.inkSoft)),
                const SizedBox(height: 8),
                ...currencies.map((c) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(children: [
                        Expanded(
                          child: Text(formatMoney(monthly[c]!.round(), c),
                              style: SubwiseTheme.text(context, '0', size: 20, weight: FontWeight.w700)),
                        ),
                        Text(s.t('monthlyTotal'),
                            style: SubwiseTheme.text(context, s.t('monthlyTotal'), size: 12, color: SubwiseTheme.inkSoft)),
                      ]),
                    )),
                ...currencies.map((c) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(children: [
                        Expanded(
                          child: Text(formatMoney((monthly[c]! * 12).round(), c),
                              style: SubwiseTheme.text(context, '0', size: 15, weight: FontWeight.w500)),
                        ),
                        Text(s.t('yearlyTotal'),
                            style: SubwiseTheme.text(context, s.t('yearlyTotal'), size: 12, color: SubwiseTheme.inkSoft)),
                      ]),
                    )),
                if (currencies.length > 1) ...[
                  const SizedBox(height: 8),
                  Text(s.t('multiCurrencyNote'),
                      style: SubwiseTheme.text(context, s.t('multiCurrencyNote'), size: 12, color: SubwiseTheme.inkSoft)),
                ],
              ]),
            ),
          ),
          const SizedBox(height: 12),
          if (catEntries.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.t('byCategory'),
                      style: SubwiseTheme.text(context, s.t('byCategory'), size: 15, weight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  ...catEntries.take(6).map((e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Column(children: [
                          Row(children: [
                            Expanded(child: Text(s.t('cat_${e.key}'),
                                style: SubwiseTheme.text(context, e.key, size: 13, weight: FontWeight.w500))),
                            Text(formatCents(e.value, active.firstWhere((x) => x.category == e.key, orElse: () => active.first).currency),
                                style: SubwiseTheme.text(context, '0', size: 13, color: SubwiseTheme.inkSoft)),
                          ]),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: maxCat == 0 ? 0 : e.value / maxCat,
                              minHeight: 6,
                              backgroundColor: SubwiseTheme.lavender.withValues(alpha: 0.25),
                              valueColor: const AlwaysStoppedAnimation(SubwiseTheme.midnight),
                            ),
                          ),
                        ]),
                      )),
                ]),
              ),
            ),
          const SizedBox(height: 12),
          if (savings.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.t('potentialSavings'),
                      style: SubwiseTheme.text(context, s.t('potentialSavings'), size: 15, weight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  ...savings.entries.map((e) => Text(
                        '${s.t('savingsBody')} ${formatMoney(e.value.round(), e.key)} ${s.t('perYear')} (${s.t('savingsHint')}).',
                        style: SubwiseTheme.text(context, 'x', size: 13, color: SubwiseTheme.inkSoft, height: 1.4),
                      )),
                ]),
              ),
            ),
          const SizedBox(height: 12),
          if (trials.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.t('trialsEnding'),
                      style: SubwiseTheme.text(context, s.t('trialsEnding'), size: 15, weight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  ...trials.map((e) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: SubAvatar(iconKey: e.iconKey, colorValue: e.colorValue, size: 38),
                        title: Text(e.name, style: SubwiseTheme.text(context, e.name, weight: FontWeight.w600, size: 14)),
                        subtitle: Text('${s.t('trialEndsIn')} ${countdownText(s, daysUntil(e.trialEndDate!))}',
                            style: SubwiseTheme.text(context, 'x', size: 12, color: SubwiseTheme.warn)),
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => DetailPage(state: state, sub: e))),
                      )),
                ]),
              ),
            ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.t('duplicates'),
                    style: SubwiseTheme.text(context, s.t('duplicates'), size: 15, weight: FontWeight.w700)),
                const SizedBox(height: 8),
                if (dups.isEmpty)
                  Text(s.t('noDuplicates'),
                      style: SubwiseTheme.text(context, s.t('noDuplicates'), size: 13, color: SubwiseTheme.inkSoft))
                else ...[
                  Text(s.t('duplicatesHint'),
                      style: SubwiseTheme.text(context, s.t('duplicatesHint'), size: 12, color: SubwiseTheme.inkSoft)),
                  const SizedBox(height: 8),
                  ...dups.map((pair) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(children: [
                          Expanded(
                            child: Text('${pair.$1.name}  ↔  ${pair.$2.name}',
                                style: SubwiseTheme.text(context, pair.$1.name, size: 13, weight: FontWeight.w600)),
                          ),
                        ]),
                      )),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
