import 'package:flutter/material.dart';
import '../main.dart' show daysUntil, countdownText, formatDate;
import '../src/l10n.dart';
import '../src/models.dart';
import '../src/money.dart';
import '../src/state.dart';
import '../src/theme.dart';
import 'icons.dart';
import 'edit_page.dart';

class DetailPage extends StatefulWidget {
  final AppState state;
  final Subscription sub;
  const DetailPage({super.key, required this.state, required this.sub});
  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  List<PriceChange> history = [];

  Subscription get sub =>
      widget.state.subs.firstWhere((e) => e.id == widget.sub.id, orElse: () => widget.sub);

  @override
  void initState() {
    super.initState();
    widget.state.historyFor(widget.sub.id).then((h) {
      if (mounted) setState(() => history = h);
    });
  }

  Future<void> refreshHistory() async {
    final h = await widget.state.historyFor(widget.sub.id);
    if (mounted) setState(() => history = h);
  }

  @override
  Widget build(BuildContext context) {
    final s = L10n.of(context);
    final e = sub;
    final days = daysUntil(e.renewalDate);
    return Scaffold(
      appBar: AppBar(
        title: Text(e.name, style: SubwiseTheme.text(context, e.name)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: s.t('edit'),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => EditPage(state: widget.state, existing: e))),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: s.t('delete'),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(s.t('delete')),
                  content: Text(s.t('deleteConfirm')),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.t('cancel'))),
                    TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.t('delete'))),
                  ],
                ),
              );
              if (ok == true) {
                await widget.state.remove(e.id);
                if (mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: widget.state,
        builder: (context, _) {
          final cur = sub;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Color(cur.colorValue),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(children: [
                  Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(subIcon(cur.iconKey), color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(cur.name,
                          style: SubwiseTheme.text(context, cur.name, size: 22, weight: FontWeight.w700, color: Colors.white)),
                      Text('${formatMoney(cur.priceCents, cur.currency)}${_suffix(s, cur.cycle, cur.intervalDays)}',
                          style: SubwiseTheme.text(context, cur.name, size: 15, color: Colors.white.withValues(alpha: 0.85))),
                    ]),
                  ),
                  _statusChip(context, s, cur.status),
                ]),
              ),
              const SizedBox(height: 16),
              _infoCard(context, s, cur, days),
              const SizedBox(height: 16),
              _actions(context, s, cur),
              const SizedBox(height: 16),
              _historyCard(context, s, cur),
            ],
          );
        },
      ),
    );
  }

  String _suffix(L10n s, BillingCycle c, int interval) {
    switch (c) {
      case BillingCycle.weekly: return s.t('perWeek');
      case BillingCycle.monthly: return s.t('perMonth');
      case BillingCycle.yearly: return s.t('perYear');
      case BillingCycle.customDays: return ' / $interval ${s.t('daysUnit')}';
    }
  }

  Widget _statusChip(BuildContext context, L10n s, SubStatus st) {
    final color = st == SubStatus.active
        ? SubwiseTheme.good
        : st == SubStatus.paused
            ? SubwiseTheme.warn
            : SubwiseTheme.bad;
    final txt = s.t(st.name);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
      child: Text(txt, style: SubwiseTheme.text(context, txt, size: 12, weight: FontWeight.w700, color: color)),
    );
  }

  Widget _infoCard(BuildContext context, L10n s, Subscription e, int days) {
    final rows = <(String, String)>[
      (s.t('renewalDate'), '${formatDate(context, e.renewalDate)}  ·  ${countdownText(s, days)}'),
      if (e.trialEndDate != null)
        (s.t('trialEnd'), '${formatDate(context, e.trialEndDate!)}  ·  ${countdownText(s, daysUntil(e.trialEndDate!))}'),
      (s.t('monthlyEquivalent'), formatMoney(e.monthlyCents.round(), e.currency)),
      (s.t('totalYearly'), formatMoney(e.yearlyCents.round(), e.currency)),
      if (e.shared && e.sharedWith > 0)
        (s.t('yourShare'), formatMoney(e.myShareCents.round(), e.currency)),
      if (e.paymentMethod.isNotEmpty) (s.t('paymentMethod'), e.paymentMethod),
      (s.t('category'), s.t('cat_${e.category}')),
      (s.t('startDate'), formatDate(context, e.startDate)),
      if (e.notes.isNotEmpty) (s.t('notes'), e.notes),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: rows.map((r) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                    width: 130,
                    child: Text(r.$1, style: SubwiseTheme.text(context, r.$1, size: 13, color: SubwiseTheme.inkSoft)),
                  ),
                  Expanded(child: Text(r.$2, style: SubwiseTheme.text(context, r.$2, size: 14, weight: FontWeight.w500))),
                ]),
              )).toList(),
        ),
      ),
    );
  }

  Widget _actions(BuildContext context, L10n s, Subscription e) {
    return Card(
      child: Column(children: [
        if (e.status == SubStatus.active) ...[
          _actionTile(Icons.autorenew_rounded, s.t('markRenewed'), () => widget.state.markRenewed(e)),
          const Divider(height: 1, indent: 56),
          _actionTile(Icons.price_change_outlined, s.t('changePrice'), () => _changePriceDialog(s, e)),
          const Divider(height: 1, indent: 56),
          _actionTile(Icons.pause_circle_outline_rounded, s.t('pause'),
              () => widget.state.setStatus(e, SubStatus.paused)),
          const Divider(height: 1, indent: 56),
          _actionTile(Icons.cancel_outlined, s.t('cancelSub'), () => _cancelDialog(s, e)),
        ] else ...[
          _actionTile(Icons.play_circle_outline_rounded,
              e.status == SubStatus.paused ? s.t('resume') : s.t('reactivate'),
              () => widget.state.setStatus(e, SubStatus.active)),
          if (e.status == SubStatus.cancelled) ...[
            const Divider(height: 1, indent: 56),
            _actionTile(Icons.event_busy_outlined, s.t('expired'),
                () => widget.state.setStatus(e, SubStatus.expired)),
          ],
        ],
      ]),
    );
  }

  Widget _actionTile(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: SubwiseTheme.midnight),
      title: Text(label, style: SubwiseTheme.text(context, label, weight: FontWeight.w600, size: 14)),
      onTap: onTap,
    );
  }

  Future<void> _changePriceDialog(L10n s, Subscription e) async {
    final ctrl = TextEditingController(text: formatCents(e.priceCents, e.currency));
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('changePrice')),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: InputDecoration(suffixText: e.currency),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.t('cancel'))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.t('save'))),
        ],
      ),
    );
    if (ok == true) {
      final cents = parsePriceToCents(ctrl.text, e.currency);
      if (cents != null && cents != e.priceCents) {
        await widget.state.save(e.copyWith(
            priceCents: cents, updatedAt: DateTime.now().millisecondsSinceEpoch));
        await refreshHistory();
      }
    }
  }

  Future<void> _cancelDialog(L10n s, Subscription e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('cancelSub')),
        content: Text(s.t('cancelNote')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.t('cancel'))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.t('done'))),
        ],
      ),
    );
    if (ok == true) {
      final now = DateTime.now().millisecondsSinceEpoch;
      await widget.state.save(e.copyWith(
          status: SubStatus.cancelled, endDate: () => now, updatedAt: now));
    }
  }

  Widget _historyCard(BuildContext context, L10n s, Subscription e) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s.t('priceHistory'),
              style: SubwiseTheme.text(context, s.t('priceHistory'), size: 15, weight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (history.isEmpty)
            Text(s.t('noHistory'), style: SubwiseTheme.text(context, s.t('noHistory'), size: 13, color: SubwiseTheme.inkSoft))
          else
            ...history.map((h) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    Icon(
                      h.newCents > h.oldCents ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                      size: 20,
                      color: h.newCents > h.oldCents ? SubwiseTheme.bad : SubwiseTheme.good,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${formatMoney(h.oldCents, h.currency)} → ${formatMoney(h.newCents, h.currency)}',
                        style: SubwiseTheme.text(context, h.currency, size: 14, weight: FontWeight.w600),
                      ),
                    ),
                    Text(formatDate(context, h.changedAt),
                        style: SubwiseTheme.text(context, 'x', size: 12, color: SubwiseTheme.inkSoft)),
                  ]),
                )),
        ]),
      ),
    );
  }
}
