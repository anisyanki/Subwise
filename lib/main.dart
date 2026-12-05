import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'src/l10n.dart';
import 'src/state.dart';
import 'src/theme.dart';
import 'ui/onboarding.dart';
import 'ui/home_page.dart';
import 'ui/calendar_page.dart';
import 'ui/insights_page.dart';
import 'ui/settings_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SubwiseApp());
}

class SubwiseApp extends StatefulWidget {
  const SubwiseApp({super.key});
  @override
  State<SubwiseApp> createState() => _SubwiseAppState();
}

class _SubwiseAppState extends State<SubwiseApp> {
  final AppState state = AppState();

  @override
  void initState() {
    super.initState();
    state.load();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final locale = state.localeCode.isEmpty ? null : Locale(state.localeCode);
        return MaterialApp(
          title: 'Subwise',
          debugShowCheckedModeBanner: false,
          theme: SubwiseTheme.light(),
          locale: locale,
          supportedLocales: L10n.supported,
          localizationsDelegates: [
            L10n.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: !state.loaded
              ? const Scaffold(body: Center(child: CircularProgressIndicator()))
              : state.onboarded
                  ? Shell(state: state)
                  : Onboarding(state: state),
        );
      },
    );
  }
}

class Shell extends StatefulWidget {
  final AppState state;
  const Shell({super.key, required this.state});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = L10n.of(context);
    final pages = [
      HomePage(state: widget.state),
      CalendarPage(state: widget.state),
      InsightsPage(state: widget.state),
      SettingsPage(state: widget.state),
    ];
    return Scaffold(
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab,
        onTap: (i) => setState(() => tab = i),
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.credit_card_rounded), label: s.t('tabHome')),
          BottomNavigationBarItem(icon: const Icon(Icons.calendar_month_outlined), label: s.t('tabCalendar')),
          BottomNavigationBarItem(icon: const Icon(Icons.insights_outlined), label: s.t('tabInsights')),
          BottomNavigationBarItem(icon: const Icon(Icons.settings_outlined), label: s.t('tabSettings')),
        ],
      ),
    );
  }
}

/// Days from now until [ms], in whole days (date-granular).
int daysUntil(int ms) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  final day = DateTime(d.year, d.month, d.day);
  return day.difference(today).inDays;
}

String countdownText(L10n s, int days) {
  if (days < 0) return s.t('overdue');
  if (days == 0) return s.t('today');
  if (days == 1) return s.t('tomorrow');
  return '$days ${s.t('daysUnit')}';
}

String formatDate(BuildContext context, int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  const monthsEn = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  const monthsAr = ['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'];
  const monthsFr = ['janv.','févr.','mars','avr.','mai','juin','juil.','août','sept.','oct.','nov.','déc.'];
  final code = L10n.of(context).code;
  final months = code == 'ar' ? monthsAr : code == 'fr' ? monthsFr : monthsEn;
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}
