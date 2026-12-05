/// Subwise data models. Pure Dart, no Flutter imports, fully testable.

enum BillingCycle { weekly, monthly, yearly, customDays }

enum SubStatus { active, paused, cancelled, expired }

BillingCycle cycleFromKey(String k) => BillingCycle.values.firstWhere(
    (c) => c.name == k,
    orElse: () => BillingCycle.monthly);

SubStatus statusFromKey(String k) =>
    SubStatus.values.firstWhere((s) => s.name == k, orElse: () => SubStatus.active);

class PriceChange {
  final String id;
  final String subscriptionId;
  final int oldCents;
  final int newCents;
  final String currency;
  final int changedAt; // epoch ms

  const PriceChange({
    required this.id,
    required this.subscriptionId,
    required this.oldCents,
    required this.newCents,
    required this.currency,
    required this.changedAt,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'subscriptionId': subscriptionId,
        'oldCents': oldCents,
        'newCents': newCents,
        'currency': currency,
        'changedAt': changedAt,
      };

  factory PriceChange.fromMap(Map<String, Object?> m) => PriceChange(
        id: m['id'] as String,
        subscriptionId: m['subscriptionId'] as String,
        oldCents: (m['oldCents'] as num).toInt(),
        newCents: (m['newCents'] as num).toInt(),
        currency: m['currency'] as String,
        changedAt: (m['changedAt'] as num).toInt(),
      );
}

class Subscription {
  final String id;
  final String name;
  final String iconKey;
  final int colorValue;
  final String category;
  final int priceCents;
  final String currency;
  final BillingCycle cycle;
  final int intervalDays; // used only when cycle == customDays
  final int startDate; // epoch ms
  final int renewalDate; // next charge, epoch ms
  final int? trialEndDate; // separate from renewal, epoch ms
  final int? endDate; // when cancelled/expired access ends
  final SubStatus status;
  final String paymentMethod; // free text label, e.g. "Visa •• 4242"
  final String notes;
  final List<int> remindDaysBefore; // renewal reminders
  final List<int> trialRemindDaysBefore; // trial reminders
  final bool shared; // household subscription
  final int sharedWith; // number of other people sharing the cost
  final int createdAt;
  final int updatedAt;

  const Subscription({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    required this.category,
    required this.priceCents,
    required this.currency,
    required this.cycle,
    this.intervalDays = 30,
    required this.startDate,
    required this.renewalDate,
    this.trialEndDate,
    this.endDate,
    this.status = SubStatus.active,
    this.paymentMethod = '',
    this.notes = '',
    this.remindDaysBefore = const [3, 1],
    this.trialRemindDaysBefore = const [1],
    this.shared = false,
    this.sharedWith = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isInTrial =>
      trialEndDate != null && trialEndDate! > DateTime.now().millisecondsSinceEpoch;

  /// Price per month in cents, normalized across cycles.
  double get monthlyCents {
    switch (cycle) {
      case BillingCycle.weekly:
        return priceCents * 52.0 / 12.0;
      case BillingCycle.monthly:
        return priceCents.toDouble();
      case BillingCycle.yearly:
        return priceCents / 12.0;
      case BillingCycle.customDays:
        if (intervalDays <= 0) return priceCents.toDouble();
        return priceCents * (365.25 / 12.0) / intervalDays;
    }
  }

  double get yearlyCents => monthlyCents * 12.0;

  /// What one person pays when the cost is shared with [sharedWith] others.
  double get myShareCents =>
      shared && sharedWith > 0 ? priceCents / (sharedWith + 1) : priceCents.toDouble();

  /// Advance [renewalDate] by one billing period (repeat until it is in the
  /// future relative to [now]).
  int nextRenewalAfter(int now) {
    var r = renewalDate;
    while (r <= now) {
      final d = DateTime.fromMillisecondsSinceEpoch(r);
      DateTime n;
      switch (cycle) {
        case BillingCycle.weekly:
          n = d.add(const Duration(days: 7));
          break;
        case BillingCycle.monthly:
          n = DateTime(d.year, d.month + 1, d.day, d.hour, d.minute);
          break;
        case BillingCycle.yearly:
          n = DateTime(d.year + 1, d.month, d.day, d.hour, d.minute);
          break;
        case BillingCycle.customDays:
          n = d.add(Duration(days: intervalDays <= 0 ? 30 : intervalDays));
          break;
      }
      r = n.millisecondsSinceEpoch;
    }
    return r;
  }

  Subscription copyWith({
    String? name,
    String? iconKey,
    int? colorValue,
    String? category,
    int? priceCents,
    String? currency,
    BillingCycle? cycle,
    int? intervalDays,
    int? startDate,
    int? renewalDate,
    int? Function()? trialEndDate,
    int? Function()? endDate,
    SubStatus? status,
    String? paymentMethod,
    String? notes,
    List<int>? remindDaysBefore,
    List<int>? trialRemindDaysBefore,
    bool? shared,
    int? sharedWith,
    int? updatedAt,
  }) =>
      Subscription(
        id: id,
        name: name ?? this.name,
        iconKey: iconKey ?? this.iconKey,
        colorValue: colorValue ?? this.colorValue,
        category: category ?? this.category,
        priceCents: priceCents ?? this.priceCents,
        currency: currency ?? this.currency,
        cycle: cycle ?? this.cycle,
        intervalDays: intervalDays ?? this.intervalDays,
        startDate: startDate ?? this.startDate,
        renewalDate: renewalDate ?? this.renewalDate,
        trialEndDate: trialEndDate != null ? trialEndDate() : this.trialEndDate,
        endDate: endDate != null ? endDate() : this.endDate,
        status: status ?? this.status,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        notes: notes ?? this.notes,
        remindDaysBefore: remindDaysBefore ?? this.remindDaysBefore,
        trialRemindDaysBefore: trialRemindDaysBefore ?? this.trialRemindDaysBefore,
        shared: shared ?? this.shared,
        sharedWith: sharedWith ?? this.sharedWith,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'iconKey': iconKey,
        'colorValue': colorValue,
        'category': category,
        'priceCents': priceCents,
        'currency': currency,
        'cycle': cycle.name,
        'intervalDays': intervalDays,
        'startDate': startDate,
        'renewalDate': renewalDate,
        'trialEndDate': trialEndDate,
        'endDate': endDate,
        'status': status.name,
        'paymentMethod': paymentMethod,
        'notes': notes,
        'remindDaysBefore': remindDaysBefore.join(','),
        'trialRemindDaysBefore': trialRemindDaysBefore.join(','),
        'shared': shared ? 1 : 0,
        'sharedWith': sharedWith,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory Subscription.fromMap(Map<String, Object?> m) => Subscription(
        id: m['id'] as String,
        name: m['name'] as String,
        iconKey: (m['iconKey'] as String?) ?? 'star',
        colorValue: (m['colorValue'] as num?)?.toInt() ?? 0xFF161B3C,
        category: (m['category'] as String?) ?? 'other',
        priceCents: (m['priceCents'] as num).toInt(),
        currency: (m['currency'] as String?) ?? 'USD',
        cycle: cycleFromKey((m['cycle'] as String?) ?? 'monthly'),
        intervalDays: (m['intervalDays'] as num?)?.toInt() ?? 30,
        startDate: (m['startDate'] as num).toInt(),
        renewalDate: (m['renewalDate'] as num).toInt(),
        trialEndDate: (m['trialEndDate'] as num?)?.toInt(),
        endDate: (m['endDate'] as num?)?.toInt(),
        status: statusFromKey((m['status'] as String?) ?? 'active'),
        paymentMethod: (m['paymentMethod'] as String?) ?? '',
        notes: (m['notes'] as String?) ?? '',
        remindDaysBefore: _parseDays(m['remindDaysBefore'] as String?, const [3, 1]),
        trialRemindDaysBefore:
            _parseDays(m['trialRemindDaysBefore'] as String?, const [1]),
        shared: ((m['shared'] as num?)?.toInt() ?? 0) == 1,
        sharedWith: (m['sharedWith'] as num?)?.toInt() ?? 0,
        createdAt: (m['createdAt'] as num).toInt(),
        updatedAt: (m['updatedAt'] as num).toInt(),
      );

  static List<int> _parseDays(String? s, List<int> fallback) {
    if (s == null || s.trim().isEmpty) return List<int>.from(fallback);
    final out = <int>[];
    for (final p in s.split(',')) {
      final v = int.tryParse(p.trim());
      if (v != null && v >= 0 && v <= 60) out.add(v);
    }
    out.sort((a, b) => b.compareTo(a));
    return out.isEmpty ? List<int>.from(fallback) : out;
  }
}
