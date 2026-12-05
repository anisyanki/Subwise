import 'dart:ui' show PlatformDispatcher, Locale;

/// Strings for scheduled notifications (no BuildContext available when
/// rescheduling). Uses the platform locale; English fallback.
class NotifStrings {
  final String code;
  const NotifStrings(this.code);

  String dayLabel(int days) {
    if (days == 0) {
      return {'ar': 'اليوم', 'fr': "aujourd'hui"}[code] ?? 'today';
    }
    if (days == 1) {
      return {'ar': 'غدًا', 'fr': 'demain'}[code] ?? 'tomorrow';
    }
    final inWord = {'ar': 'خلال', 'fr': 'dans'}[code] ?? 'in';
    final unit = {'ar': 'أيام', 'fr': 'jours'}[code] ?? 'days';
    return '$inWord $days $unit';
  }

  String renewalBody(String name, String dayLabel) {
    switch (code) {
      case 'ar':
        return '$name يتجدد $dayLabel';
      case 'fr':
        return '$name se renouvelle $dayLabel';
      default:
        return '$name renews $dayLabel';
    }
  }

  String trialBody(String name, String dayLabel) {
    switch (code) {
      case 'ar':
        return 'الفترة التجريبية لـ $name تنتهي $dayLabel';
      case 'fr':
        return "L'essai de $name se termine $dayLabel";
      default:
        return 'The $name trial ends $dayLabel';
    }
  }
}

NotifStrings notifStrings() {
  Locale l = PlatformDispatcher.instance.locale;
  final code = ['en', 'ar', 'fr'].contains(l.languageCode) ? l.languageCode : 'en';
  return NotifStrings(code);
}
