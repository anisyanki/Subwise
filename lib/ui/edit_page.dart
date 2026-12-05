import 'package:flutter/material.dart';
import '../src/directory.dart';
import '../src/l10n.dart';
import '../src/models.dart';
import '../src/money.dart';
import '../src/state.dart';
import '../src/theme.dart';
import 'icons.dart';

class EditPage extends StatefulWidget {
  final AppState state;
  final Subscription? existing;
  const EditPage({super.key, required this.state, this.existing});
  @override
  State<EditPage> createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {
  late TextEditingController name;
  late TextEditingController price;
  late TextEditingController payment;
  late TextEditingController notes;
  late TextEditingController remindDays;
  late TextEditingController trialRemindDays;
  late TextEditingController intervalDays;
  late TextEditingController sharedWith;
  late String currency;
  late BillingCycle cycle;
  late int startDate;
  late int renewalDate;
  int? trialEndDate;
  int? endDate;
  late SubStatus status;
  late String iconKey;
  late int colorValue;
  late String category;
  late bool shared;
  String? error;

  bool get isNew => widget.existing == null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    name = TextEditingController(text: e?.name ?? '');
    price = TextEditingController(
        text: e == null ? '' : formatCents(e.priceCents, e.currency));
    payment = TextEditingController(text: e?.paymentMethod ?? '');
    notes = TextEditingController(text: e?.notes ?? '');
    remindDays = TextEditingController(
        text: (e?.remindDaysBefore ?? const [3, 1]).join(', '));
    trialRemindDays = TextEditingController(
        text: (e?.trialRemindDaysBefore ?? const [1]).join(', '));
    intervalDays = TextEditingController(text: '${e?.intervalDays ?? 30}');
    sharedWith = TextEditingController(text: '${e?.sharedWith ?? 0}');
    currency = e?.currency ?? widget.state.defaultCurrency;
    cycle = e?.cycle ?? BillingCycle.monthly;
    final now = DateTime.now();
    startDate = e?.startDate ?? DateTime(now.year, now.month, now.day).millisecondsSinceEpoch;
    renewalDate = e?.renewalDate ??
        DateTime(now.year, now.month + 1, now.day).millisecondsSinceEpoch;
    trialEndDate = e?.trialEndDate;
    endDate = e?.endDate;
    status = e?.status ?? SubStatus.active;
    iconKey = e?.iconKey ?? 'star';
    colorValue = e?.colorValue ?? 0xFF161B3C;
    category = e?.category ?? 'other';
    shared = e?.shared ?? false;
  }

  @override
  void dispose() {
    for (final c in [name, price, payment, notes, remindDays, trialRemindDays, intervalDays, sharedWith]) {
      c.dispose();
    }
    super.dispose();
  }

  void applyDirectory(DirectoryEntry d) {
    setState(() {
      name.text = d.name;
      iconKey = d.iconKey;
      colorValue = d.colorValue;
      category = d.category;
    });
  }

  Future<void> pickDate(String which) async {
    final now = DateTime.now();
    int current = which == 'start' ? startDate : which == 'renewal' ? renewalDate : which == 'trial' ? (trialEndDate ?? now.millisecondsSinceEpoch) : (endDate ?? now.millisecondsSinceEpoch);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.fromMillisecondsSinceEpoch(current),
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
    );
    if (picked == null) return;
    setState(() {
      final ms = picked.millisecondsSinceEpoch;
      if (which == 'start') startDate = ms;
      if (which == 'renewal') renewalDate = ms;
      if (which == 'trial') trialEndDate = ms;
      if (which == 'end') endDate = ms;
    });
  }

  List<int> parseDays(String s2) {
    final out = <int>[];
    for (final p in s2.split(RegExp(r'[,،\s]+'))) {
      final v = int.tryParse(p.trim());
      if (v != null && v >= 0 && v <= 60) out.add(v);
    }
    out.sort((a, b) => b.compareTo(a));
    return out;
  }

  Future<void> save() async {
    final s = L10n.of(context);
    if (name.text.trim().isEmpty) {
      setState(() => error = s.t('invalidName'));
      return;
    }
    final cents = parsePriceToCents(price.text, currency);
    if (cents == null) {
      setState(() => error = s.t('invalidPrice'));
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final e = widget.existing;
    final sub = Subscription(
      id: e?.id ?? 'sub-$now',
      name: name.text.trim(),
      iconKey: iconKey,
      colorValue: colorValue,
      category: category,
      priceCents: cents,
      currency: currency,
      cycle: cycle,
      intervalDays: int.tryParse(intervalDays.text) ?? 30,
      startDate: startDate,
      renewalDate: renewalDate,
      trialEndDate: trialEndDate,
      endDate: endDate,
      status: status,
      paymentMethod: payment.text.trim(),
      notes: notes.text.trim(),
      remindDaysBefore: parseDays(remindDays.text).isEmpty ? const [3, 1] : parseDays(remindDays.text),
      trialRemindDaysBefore: parseDays(trialRemindDays.text).isEmpty ? const [1] : parseDays(trialRemindDays.text),
      shared: shared,
      sharedWith: int.tryParse(sharedWith.text) ?? 0,
      createdAt: e?.createdAt ?? now,
      updatedAt: now,
    );
    await widget.state.save(sub);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(isNew ? s.t('addSubscription') : s.t('editSubscription'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          if (isNew) ...[
            _directoryPicker(context, s),
            const SizedBox(height: 16),
          ],
          _field(s.t('name'), TextField(controller: name, textCapitalization: TextCapitalization.words)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              flex: 2,
              child: _field(s.t('price'),
                  TextField(controller: price, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _field(
                s.t('currency'),
                DropdownButtonFormField<String>(
                  initialValue: kCurrencies.containsKey(currency) ? currency : 'USD',
                  items: kCurrencies.keys
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => currency = v ?? 'USD'),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          _field(
            s.t('cycle'),
            DropdownButtonFormField<BillingCycle>(
              initialValue: cycle,
              items: [
                DropdownMenuItem(value: BillingCycle.weekly, child: Text(s.t('weekly'))),
                DropdownMenuItem(value: BillingCycle.monthly, child: Text(s.t('monthly'))),
                DropdownMenuItem(value: BillingCycle.yearly, child: Text(s.t('yearly'))),
                DropdownMenuItem(value: BillingCycle.customDays, child: Text(s.t('everyNDays'))),
              ],
              onChanged: (v) => setState(() => cycle = v ?? BillingCycle.monthly),
            ),
          ),
          if (cycle == BillingCycle.customDays) ...[
            const SizedBox(height: 12),
            _field(s.t('daysEvery'),
                TextField(controller: intervalDays, keyboardType: TextInputType.number)),
          ],
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _dateTile(s.t('startDate'), startDate, () => pickDate('start'))),
            const SizedBox(width: 8),
            Expanded(child: _dateTile(s.t('renewalDate'), renewalDate, () => pickDate('renewal'))),
          ]),
          const SizedBox(height: 12),
          if (trialEndDate == null)
            TextButton.icon(
              onPressed: () => setState(() {
                final d = DateTime.fromMillisecondsSinceEpoch(startDate);
                trialEndDate = d.add(const Duration(days: 7)).millisecondsSinceEpoch;
              }),
              icon: const Icon(Icons.hourglass_top_rounded),
              label: Text(s.t('addTrial')),
            )
          else
            Row(children: [
              Expanded(child: _dateTile(s.t('trialEnd'), trialEndDate!, () => pickDate('trial'))),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                tooltip: s.t('removeTrial'),
                onPressed: () => setState(() => trialEndDate = null),
              ),
            ]),
          if (status == SubStatus.cancelled || status == SubStatus.expired) ...[
            const SizedBox(height: 12),
            _dateTile(s.t('endDate'), endDate ?? renewalDate, () => pickDate('end')),
          ],
          const SizedBox(height: 12),
          _field(s.t('paymentMethod'),
              TextField(controller: payment, decoration: InputDecoration(hintText: s.t('paymentHint')))),
          const SizedBox(height: 12),
          _field(
            s.t('category'),
            DropdownButtonFormField<String>(
              initialValue: kCategories.contains(category) ? category : 'other',
              items: kCategories
                  .map((c) => DropdownMenuItem(value: c, child: Text(s.t('cat_$c'))))
                  .toList(),
              onChanged: (v) => setState(() => category = v ?? 'other'),
            ),
          ),
          const SizedBox(height: 12),
          _field(s.t('reminders'),
              TextField(controller: remindDays, decoration: InputDecoration(hintText: s.t('remindDaysHint')))),
          if (trialEndDate != null) ...[
            const SizedBox(height: 12),
            _field(s.t('trialReminders'),
                TextField(controller: trialRemindDays, decoration: InputDecoration(hintText: s.t('remindDaysHint')))),
          ],
          const SizedBox(height: 12),
          SwitchListTile(
            value: shared,
            onChanged: (v) => setState(() => shared = v),
            title: Text(s.t('sharedSub')),
            contentPadding: EdgeInsets.zero,
          ),
          if (shared)
            _field(s.t('sharedWith'),
                TextField(controller: sharedWith, keyboardType: TextInputType.number)),
          const SizedBox(height: 12),
          _field(s.t('notes'), TextField(controller: notes, maxLines: 2)),
          const SizedBox(height: 16),
          Text(s.t('iconLabel'), style: SubwiseTheme.text(context, s.t('iconLabel'), weight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: kIconKeys.map((k) {
              final on = k == iconKey;
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => iconKey = k),
                child: Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: on ? Color(colorValue).withValues(alpha: 0.18) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: on ? Border.all(color: Color(colorValue), width: 2) : null,
                  ),
                  child: Icon(subIcon(k), size: 22, color: on ? Color(colorValue) : SubwiseTheme.inkSoft),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text(s.t('colorLabel'), style: SubwiseTheme.text(context, s.t('colorLabel'), weight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: kColorChoices.map((c) {
              final on = c == colorValue;
              return InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => setState(() => colorValue = c),
                child: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: Color(c),
                    shape: BoxShape.circle,
                    border: on ? Border.all(color: SubwiseTheme.midnight, width: 3) : Border.all(color: Colors.black12),
                  ),
                ),
              );
            }).toList(),
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            Text(error!, style: SubwiseTheme.text(context, error!, color: SubwiseTheme.bad, weight: FontWeight.w600)),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: SubwiseTheme.midnight,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: save,
              child: Text(s.t('save'),
                  style: SubwiseTheme.text(context, s.t('save'), size: 16, weight: FontWeight.w600, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, Widget child) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: SubwiseTheme.text(context, label, size: 13, weight: FontWeight.w600, color: SubwiseTheme.inkSoft)),
      const SizedBox(height: 6),
      child,
    ]);
  }

  Widget _dateTile(String label, int ms, VoidCallback onTap) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    final txt = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: SubwiseTheme.text(context, label, size: 12, color: SubwiseTheme.inkSoft)),
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.calendar_month_outlined, size: 18, color: SubwiseTheme.midnight),
            const SizedBox(width: 8),
            Text(txt, style: SubwiseTheme.text(context, txt, weight: FontWeight.w600)),
          ]),
        ]),
      ),
    );
  }

  Widget _directoryPicker(BuildContext context, L10n s) {
    String q = '';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(s.t('pickFromDirectory'),
          style: SubwiseTheme.text(context, s.t('pickFromDirectory'), size: 13, weight: FontWeight.w600, color: SubwiseTheme.inkSoft)),
      const SizedBox(height: 6),
      StatefulBuilder(builder: (context, setInner) {
        final matches = q.isEmpty
            ? kDirectory
            : kDirectory.where((d) => d.name.toLowerCase().contains(q.toLowerCase())).toList();
        return Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: Column(children: [
            TextField(
              onChanged: (v) => setInner(() => q = v),
              decoration: InputDecoration(
                hintText: s.t('directorySearch'),
                prefixIcon: const Icon(Icons.search_rounded),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: matches.length,
                itemBuilder: (context, i) {
                  final d = matches[i];
                  return ListTile(
                    dense: true,
                    leading: SubAvatar(iconKey: d.iconKey, colorValue: d.colorValue, size: 34),
                    title: Text(d.name, style: SubwiseTheme.text(context, d.name, weight: FontWeight.w600, size: 14)),
                    subtitle: Text(s.t('cat_${d.category}'), style: SubwiseTheme.text(context, d.category, size: 12, color: SubwiseTheme.inkSoft)),
                    onTap: () => applyDirectory(d),
                  );
                },
              ),
            ),
          ]),
        );
      }),
    ]);
  }
}
