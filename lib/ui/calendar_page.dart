import 'package:flutter/material.dart';
import '../src/l10n.dart';
import '../src/models.dart';
import '../src/money.dart';
import '../src/state.dart';
import '../src/theme.dart';
import 'icons.dart';
import 'detail_page.dart';

class CalendarPage extends StatefulWidget {
  final AppState state;
  const CalendarPage({super.key, required this.state});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime month; // first of month
  late DateTime selected;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    month = DateTime(now.year, now.month);
    selected = DateTime(now.year, now.month, now.day);
  }

  /// Collect renewal events for [day] across the surrounding years, walking
  /// each subscription's cycle forward from its renewalDate.
  List<Subscription> eventsOn(DateTime day) {
    final dayStart = DateTime(day.year, day.month, day.day);
    final out = <Subscription>[];
    for (final s in widget.state.subs) {
      if (s.status != SubStatus.active) continue;
      var r = DateTime.fromMillisecondsSinceEpoch(s.renewalDate);
      var guard = 0;
      while (!r.isAfter(dayStart) && guard++ < 600) {
        if (r.year == dayStart.year && r.month == dayStart.month && r.day == dayStart.day) {
          out.add(s);
          break;
        }
        switch (s.cycle) {
          case BillingCycle.weekly:
            r = r.add(const Duration(days: 7));
            break;
          case BillingCycle.monthly:
            r = DateTime(r.year, r.month + 1, r.day);
            break;
          case BillingCycle.yearly:
            r = DateTime(r.year + 1, r.month, r.day);
            break;
          case BillingCycle.customDays:
            r = r.add(Duration(days: s.intervalDays <= 0 ? 30 : s.intervalDays));
            break;
        }
      }
      if (r.year == dayStart.year && r.month == dayStart.month && r.day == dayStart.day && !out.contains(s)) {
        out.add(s);
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final s = L10n.of(context);
    final firstWeekday = DateTime(month.year, month.month, 1).weekday; // 1=Mon
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final cells = <DateTime?>[
      ...List.filled(firstWeekday - 1, null),
      ...List.generate(daysInMonth, (i) => DateTime(month.year, month.month, i + 1)),
    ];
    const weekEn = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const weekAr = ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];
    const weekFr = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    final week = s.code == 'ar' ? weekAr : s.code == 'fr' ? weekFr : weekEn;
    final monthNames = {
      'en': ['January','February','March','April','May','June','July','August','September','October','November','December'],
      'ar': ['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'],
      'fr': ['janvier','février','mars','avril','mai','juin','juillet','août','septembre','octobre','novembre','décembre'],
    }[s.code]!;
    final events = eventsOn(selected);
    final today = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: Text(s.t('tabCalendar'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                Row(children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: () => setState(() => month = DateTime(month.year, month.month - 1)),
                  ),
                  Expanded(
                    child: Text('${monthNames[month.month - 1]} ${month.year}',
                        textAlign: TextAlign.center,
                        style: SubwiseTheme.text(context, monthNames[month.month - 1], size: 16, weight: FontWeight.w700)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: () => setState(() => month = DateTime(month.year, month.month + 1)),
                  ),
                ]),
                Row(
                  children: week.map((w) => Expanded(
                        child: Center(
                          child: Text(w, style: SubwiseTheme.text(context, w, size: 12, weight: FontWeight.w600, color: SubwiseTheme.inkSoft)),
                        ),
                      )).toList(),
                ),
                const SizedBox(height: 4),
                GridView.count(
                  crossAxisCount: 7,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: cells.map((d) {
                    if (d == null) return const SizedBox.shrink();
                    final has = eventsOn(d).isNotEmpty;
                    final isSel = d.year == selected.year && d.month == selected.month && d.day == selected.day;
                    final isToday = d.year == today.year && d.month == today.month && d.day == today.day;
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setState(() => selected = d),
                      child: Container(
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: isSel ? SubwiseTheme.midnight : null,
                          border: isToday && !isSel
                              ? Border.all(color: SubwiseTheme.lavenderDeep, width: 1.5)
                              : null,
                          shape: BoxShape.circle,
                        ),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text('${d.day}',
                              style: SubwiseTheme.text(context, '${d.day}',
                                  size: 13,
                                  weight: isSel ? FontWeight.w700 : FontWeight.w400,
                                  color: isSel ? Colors.white : SubwiseTheme.ink)),
                          if (has)
                            Container(
                              width: 5, height: 5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSel ? SubwiseTheme.lavender : SubwiseTheme.lavenderDeep,
                              ),
                            )
                          else
                            const SizedBox(height: 5),
                        ]),
                      ),
                    );
                  }).toList(),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          if (events.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(s.t('nothingThatDay'),
                    style: SubwiseTheme.text(context, s.t('nothingThatDay'), color: SubwiseTheme.inkSoft)),
              ),
            )
          else
            ...events.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      leading: SubAvatar(iconKey: e.iconKey, colorValue: e.colorValue, size: 40),
                      title: Text(e.name, style: SubwiseTheme.text(context, e.name, weight: FontWeight.w600)),
                      subtitle: Text(formatMoney(e.priceCents, e.currency),
                          style: SubwiseTheme.text(context, e.currency, size: 13, color: SubwiseTheme.inkSoft)),
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => DetailPage(state: widget.state, sub: e))),
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}
