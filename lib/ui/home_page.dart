import 'package:flutter/material.dart';
import '../main.dart' show daysUntil, countdownText;
import '../src/l10n.dart';
import '../src/models.dart';
import '../src/money.dart';
import '../src/state.dart';
import '../src/theme.dart';
import 'icons.dart';
import 'edit_page.dart';
import 'detail_page.dart';

class HomePage extends StatefulWidget {
  final AppState state;
  const HomePage({super.key, required this.state});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String query = '';
  String sort = 'renewal';

  @override
  Widget build(BuildContext context) {
    final s = L10n.of(context);
    final active = widget.state.subs.where((e) => e.status == SubStatus.active).toList();

    var list = List<Subscription>.from(widget.state.subs);
    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      list = list.where((e) => e.name.toLowerCase().contains(q)).toList();
    }
    switch (sort) {
      case 'name':
        list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case 'cost':
        list.sort((a, b) => b.monthlyCents.compareTo(a.monthlyCents));
        break;
      default:
        list.sort((a, b) => a.renewalDate.compareTo(b.renewalDate));
    }

    // Totals per currency (active only).
    final totals = <String, double>{};
    for (final e in active) {
      totals[e.currency] = (totals[e.currency] ?? 0) + e.monthlyCents;
    }

    return Scaffold(
      appBar: AppBar(title: Text(s.t('appName'))),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => EditPage(state: widget.state))),
        child: const Icon(Icons.add_rounded),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          _totalsCard(context, s, totals, active.length),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: TextField(
                onChanged: (v) => setState(() => query = v),
                decoration: InputDecoration(
                  hintText: s.t('searchHint'),
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              icon: const Icon(Icons.sort_rounded),
              onSelected: (v) => setState(() => sort = v),
              itemBuilder: (_) => [
                PopupMenuItem(value: 'renewal', child: Text(s.t('sortRenewal'))),
                PopupMenuItem(value: 'name', child: Text(s.t('sortName'))),
                PopupMenuItem(value: 'cost', child: Text(s.t('sortCost'))),
              ],
            ),
          ]),
          const SizedBox(height: 12),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 60),
              child: Column(children: [
                Icon(Icons.credit_card_off_outlined, size: 56, color: SubwiseTheme.inkSoft.withValues(alpha: 0.5)),
                const SizedBox(height: 16),
                Text(s.t('emptyHome'), style: SubwiseTheme.text(context, s.t('emptyHome'), size: 18, weight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text(s.t('emptyHomeHint'),
                    textAlign: TextAlign.center,
                    style: SubwiseTheme.text(context, s.t('emptyHomeHint'), color: SubwiseTheme.inkSoft)),
              ]),
            )
          else
            ...list.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _subTile(context, s, e),
                )),
        ],
      ),
    );
  }

  Widget _totalsCard(BuildContext context, L10n s, Map<String, double> totals, int activeCount) {
    final lines = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SubwiseTheme.midnight,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(s.t('totalMonthly'),
            style: SubwiseTheme.text(context, s.t('totalMonthly'), color: SubwiseTheme.lavender, size: 13)),
        const SizedBox(height: 6),
        if (lines.isEmpty)
          Text(formatMoney(0, widget.state.defaultCurrency),
              style: SubwiseTheme.text(context, '0', size: 32, weight: FontWeight.w700, color: Colors.white))
        else
          ...lines.map((e) => Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(formatMoney(e.value, e.key),
                      style: SubwiseTheme.text(context, '0', size: 28, weight: FontWeight.w700, color: Colors.white)),
                  const SizedBox(width: 6),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('${s.t('perMonth')}  ·  ${formatMoney(e.value * 12, e.key)} ${s.t('perYear')}',
                        style: SubwiseTheme.text(context, s.t('perMonth'), size: 12, color: SubwiseTheme.lavender)),
                  ),
                ]),
              )),
        const SizedBox(height: 6),
        Text('$activeCount ${s.t('activeCount')}',
            style: SubwiseTheme.text(context, s.t('activeCount'), size: 12, color: SubwiseTheme.lavender.withValues(alpha: 0.8))),
      ]),
    );
  }

  Widget _subTile(BuildContext context, L10n s, Subscription e) {
    final days = daysUntil(e.renewalDate);
    final inTrial = e.isInTrial;
    final trialDays = inTrial ? daysUntil(e.trialEndDate!) : 0;
    final inactive = e.status != SubStatus.active;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => DetailPage(state: widget.state, sub: e))),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            SubAvatar(iconKey: e.iconKey, colorValue: e.colorValue),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(
                    child: Text(e.name,
                        overflow: TextOverflow.ellipsis,
                        style: SubwiseTheme.text(context, e.name, size: 16, weight: FontWeight.w600)),
                  ),
                  if (inactive) ...[
                    const SizedBox(width: 8),
                    _badge(context, s.t(e.status.name), SubwiseTheme.inkSoft),
                  ],
                  if (inTrial) ...[
                    const SizedBox(width: 8),
                    _badge(context, s.t('inTrial'), SubwiseTheme.warn),
                  ],
                ]),
                const SizedBox(height: 4),
                Text(
                  '${formatMoney(e.priceCents, e.currency)}${_cycleSuffix(s, e.cycle)}'
                  '${e.paymentMethod.isNotEmpty ? '  ·  ${e.paymentMethod}' : ''}',
                  style: SubwiseTheme.text(context, e.name, size: 13, color: SubwiseTheme.inkSoft),
                ),
              ]),
            ),
            if (!inactive)
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(
                  inTrial && trialDays <= days
                      ? '${s.t('trialEndsIn')} ${countdownText(s, trialDays)}'
                      : '${s.t('renewsIn')} ${countdownText(s, days)}',
                  style: SubwiseTheme.text(context, 'x',
                      size: 12,
                      weight: FontWeight.w600,
                      color: (inTrial ? trialDays : days) <= 3 ? SubwiseTheme.bad : SubwiseTheme.midnight),
                ),
              ]),
          ]),
        ),
      ),
    );
  }

  String _cycleSuffix(L10n s, BillingCycle c) {
    switch (c) {
      case BillingCycle.weekly:
        return s.t('perWeek');
      case BillingCycle.monthly:
        return s.t('perMonth');
      case BillingCycle.yearly:
        return s.t('perYear');
      case BillingCycle.customDays:
        return '';
    }
  }

  Widget _badge(BuildContext context, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: SubwiseTheme.text(context, text, size: 11, weight: FontWeight.w600, color: color)),
    );
  }
}
