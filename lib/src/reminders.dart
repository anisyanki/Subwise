import 'dart:io' show Platform;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'models.dart';

/// Renewal and trial reminders. Local notifications only, no network.
///
/// Exact alarms: Android 13+ may require the user to grant the exact-alarm
/// permission. We check canScheduleExactNotifications(); if not granted we
/// ask once (requestExactAlarmsPermission) and fall back to inexact
/// scheduling so reminders always work, just possibly a few minutes late.
class Reminders {
  Reminders._();
  static final Reminders instance = Reminders._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool _exactAllowed = false;

  static const _channelId = 'subwise_reminders';
  static const _channelName = 'Subscription reminders';
  static const _channelDesc = 'Renewal and trial expiry reminders';

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(const InitializationSettings(android: androidInit));
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (Platform.isAndroid && android != null) {
      await android.requestNotificationsPermission();
      try {
        _exactAllowed = (await android.canScheduleExactNotifications()) ?? false;
        if (!_exactAllowed) {
          _exactAllowed =
              (await android.requestExactAlarmsPermission()) ?? false;
        }
      } catch (_) {
        _exactAllowed = false;
      }
    }
    _ready = true;
  }

  /// Stable int id per subscription + reminder kind + days-before.
  int _notifId(String subId, int kind, int days) {
    var h = 0;
    final s = '$subId:$kind:$days';
    for (final c in s.codeUnits) {
      h = (h * 31 + c) & 0x3FFFFFFF;
    }
    return h;
  }

  Future<void> cancelFor(Subscription s) async {
    if (!_ready) return;
    for (final d in s.remindDaysBefore) {
      await _plugin.cancel(_notifId(s.id, 0, d));
    }
    for (final d in s.trialRemindDaysBefore) {
      await _plugin.cancel(_notifId(s.id, 1, d));
    }
  }

  /// Schedule renewal + trial reminders for one subscription.
  /// [title]/[bodyRenewal]/[bodyTrial] are localized by the caller.
  Future<void> scheduleFor(
    Subscription s, {
    required String title,
    required String Function(String days) bodyRenewal,
    required String Function(String days) bodyTrial,
    required String Function(int days) dayLabel,
  }) async {
    if (!_ready) return;
    await cancelFor(s);
    if (s.status != SubStatus.active) return;
    final now = tz.TZDateTime.now(tz.local);
    final mode = _exactAllowed
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    Future<void> zoned(int id, int eventMs, int daysBefore, String body) async {
      final event = tz.TZDateTime.fromMillisecondsSinceEpoch(tz.local, eventMs);
      var at = tz.TZDateTime(tz.local, event.year, event.month, event.day, 9)
          .subtract(Duration(days: daysBefore));
      if (!at.isAfter(now)) {
        // Reminder moment already passed; only same-day reminder still matters.
        if (daysBefore == 0) {
          at = now.add(const Duration(minutes: 1));
        } else {
          return;
        }
      }
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        at,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId, _channelName,
            channelDescription: _channelDesc,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: mode,
        matchDateTimeComponents: null,
      );
    }

    for (final d in s.remindDaysBefore) {
      await zoned(_notifId(s.id, 0, d), s.renewalDate, d, bodyRenewal(dayLabel(d)));
    }
    if (s.trialEndDate != null) {
      for (final d in s.trialRemindDaysBefore) {
        await zoned(
            _notifId(s.id, 1, d), s.trialEndDate!, d, bodyTrial(dayLabel(d)));
      }
    }
  }

  bool get exactAllowed => _exactAllowed;
}
