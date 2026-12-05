import 'package:flutter/widgets.dart';

/// Subwise strings: English, Arabic, French. Hand-rolled like Paperly:
/// L10n.of(context).t('key'), English fallback.
class L10n {
  final Locale locale;
  const L10n(this.locale);

  static const supported = [Locale('en'), Locale('ar'), Locale('fr')];

  static L10n of(BuildContext context) =>
      Localizations.of<L10n>(context, L10n) ?? const L10n(Locale('en'));

  String get code => supported.any((l) => l.languageCode == locale.languageCode)
      ? locale.languageCode
      : 'en';

  String t(String key) =>
      _strings[key]?[code] ?? _strings[key]?['en'] ?? key;

  static const _delegate = _L10nDelegate();
  static LocalizationsDelegate<L10n> get delegate => _delegate;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();
  @override
  bool isSupported(Locale l) => ['en', 'ar', 'fr'].contains(l.languageCode);
  @override
  Future<L10n> load(Locale l) async => L10n(l);
  @override
  bool shouldReload(_L10nDelegate old) => false;
}

const Map<String, Map<String, String>> _strings = {
  'appName': {'en': 'Subwise', 'ar': 'سابوايز', 'fr': 'Subwise'},

  // Tabs
  'tabHome': {'en': 'Home', 'ar': 'الرئيسية', 'fr': 'Accueil'},
  'tabCalendar': {'en': 'Calendar', 'ar': 'التقويم', 'fr': 'Calendrier'},
  'tabInsights': {'en': 'Insights', 'ar': 'الإحصاءات', 'fr': 'Analyses'},
  'tabSettings': {'en': 'Settings', 'ar': 'الإعدادات', 'fr': 'Réglages'},

  // Onboarding
  'obTitle1': {'en': 'Every subscription, one place', 'ar': 'كل اشتراكاتك في مكان واحد', 'fr': 'Tous vos abonnements, un seul endroit'},
  'obBody1': {'en': 'Track streaming, music, apps, gym and bills. Add them in seconds from the directory or create your own.', 'ar': 'تتبع البث والموسيقى والتطبيقات والنادي والفواتير. أضفها في ثوانٍ من الدليل أو أنشئ اشتراكك الخاص.', 'fr': 'Suivez streaming, musique, apps, sport et factures. Ajoutez-les depuis le répertoire ou créez les vôtres.'},
  'obTitle2': {'en': 'Never miss a renewal', 'ar': 'لا تفوّت أي تجديد', 'fr': 'Ne manquez aucun renouvellement'},
  'obBody2': {'en': 'Renewal and trial-expiry reminders, kept separate, so a free trial never turns into a surprise charge.', 'ar': 'تذكيرات التجديد وانتهاء التجربة منفصلة، حتى لا تتحول التجربة المجانية إلى خصم مفاجئ.', 'fr': 'Rappels de renouvellement et de fin d\'essai séparés, pour éviter toute charge surprise.'},
  'obTitle3': {'en': 'Your data stays on your phone', 'ar': 'بياناتك تبقى على هاتفك', 'fr': 'Vos données restent sur votre téléphone'},
  'obBody3': {'en': 'No bank credentials, no accounts, no cloud. Subwise works fully offline. Subwise never cancels services for you.', 'ar': 'لا بيانات بنكية، لا حسابات، لا سحابة. يعمل سابوايز دون اتصال بالكامل، ولا يلغي أي خدمة نيابة عنك.', 'fr': 'Aucun identifiant bancaire, aucun compte, aucun cloud. Subwise fonctionne hors ligne et n\'annule jamais de service à votre place.'},
  'getStarted': {'en': 'Get started', 'ar': 'ابدأ', 'fr': 'Commencer'},
  'skip': {'en': 'Skip', 'ar': 'تخطي', 'fr': 'Passer'},
  'next': {'en': 'Next', 'ar': 'التالي', 'fr': 'Suivant'},

  // Home
  'totalMonthly': {'en': 'Monthly total', 'ar': 'الإجمالي الشهري', 'fr': 'Total mensuel'},
  'totalYearly': {'en': 'Yearly total', 'ar': 'الإجمالي السنوي', 'fr': 'Total annuel'},
  'upcoming': {'en': 'Upcoming', 'ar': 'القادمة', 'fr': 'À venir'},
  'searchHint': {'en': 'Search subscriptions', 'ar': 'ابحث في الاشتراكات', 'fr': 'Rechercher'},
  'emptyHome': {'en': 'No subscriptions yet', 'ar': 'لا اشتراكات بعد', 'fr': 'Aucun abonnement'},
  'emptyHomeHint': {'en': 'Tap + to add your first one from the directory or create a custom one.', 'ar': 'اضغط + لإضافة أول اشتراك من الدليل أو أنشئ اشتراكًا مخصصًا.', 'fr': 'Touchez + pour ajouter le premier depuis le répertoire ou en créer un.'},
  'inTrial': {'en': 'Trial', 'ar': 'تجربة', 'fr': 'Essai'},
  'renewsIn': {'en': 'renews in', 'ar': 'يتجدد خلال', 'fr': 'renouvelé dans'},
  'trialEndsIn': {'en': 'trial ends in', 'ar': 'تنتهي التجربة خلال', 'fr': 'fin d\'essai dans'},
  'today': {'en': 'today', 'ar': 'اليوم', 'fr': 'aujourd\'hui'},
  'tomorrow': {'en': 'tomorrow', 'ar': 'غدًا', 'fr': 'demain'},
  'daysUnit': {'en': 'days', 'ar': 'أيام', 'fr': 'jours'},
  'overdue': {'en': 'overdue', 'ar': 'متأخر', 'fr': 'en retard'},
  'sortName': {'en': 'Name', 'ar': 'الاسم', 'fr': 'Nom'},
  'sortRenewal': {'en': 'Next renewal', 'ar': 'التجديد التالي', 'fr': 'Prochain renouvellement'},
  'sortCost': {'en': 'Monthly cost', 'ar': 'التكلفة الشهرية', 'fr': 'Coût mensuel'},

  // Statuses
  'active': {'en': 'Active', 'ar': 'نشط', 'fr': 'Actif'},
  'paused': {'en': 'Paused', 'ar': 'متوقف مؤقتًا', 'fr': 'En pause'},
  'cancelled': {'en': 'Cancelled', 'ar': 'ملغى', 'fr': 'Résilié'},
  'expired': {'en': 'Expired', 'ar': 'منتهي', 'fr': 'Expiré'},

  // Cycles
  'weekly': {'en': 'Weekly', 'ar': 'أسبوعي', 'fr': 'Hebdomadaire'},
  'monthly': {'en': 'Monthly', 'ar': 'شهري', 'fr': 'Mensuel'},
  'yearly': {'en': 'Yearly', 'ar': 'سنوي', 'fr': 'Annuel'},
  'everyNDays': {'en': 'Every N days', 'ar': 'كل عدد من الأيام', 'fr': 'Tous les N jours'},
  'daysEvery': {'en': 'Interval (days)', 'ar': 'الفترة (أيام)', 'fr': 'Intervalle (jours)'},
  'perWeek': {'en': '/week', 'ar': '/أسبوع', 'fr': '/sem.'},
  'perMonth': {'en': '/month', 'ar': '/شهر', 'fr': '/mois'},
  'perYear': {'en': '/year', 'ar': '/سنة', 'fr': '/an'},

  // Edit page
  'addSubscription': {'en': 'Add subscription', 'ar': 'إضافة اشتراك', 'fr': 'Ajouter un abonnement'},
  'editSubscription': {'en': 'Edit subscription', 'ar': 'تعديل الاشتراك', 'fr': 'Modifier'},
  'pickFromDirectory': {'en': 'From directory', 'ar': 'من الدليل', 'fr': 'Depuis le répertoire'},
  'customOne': {'en': 'Custom', 'ar': 'مخصص', 'fr': 'Personnalisé'},
  'directorySearch': {'en': 'Search services (Netflix, Spotify...)', 'ar': 'ابحث عن خدمة (نتفليكس، سبوتيفاي...)', 'fr': 'Rechercher un service (Netflix, Spotify...)'},
  'name': {'en': 'Name', 'ar': 'الاسم', 'fr': 'Nom'},
  'price': {'en': 'Price', 'ar': 'السعر', 'fr': 'Prix'},
  'currency': {'en': 'Currency', 'ar': 'العملة', 'fr': 'Devise'},
  'cycle': {'en': 'Billing cycle', 'ar': 'دورة الفوترة', 'fr': 'Cycle de facturation'},
  'startDate': {'en': 'Start date', 'ar': 'تاريخ البدء', 'fr': 'Date de début'},
  'renewalDate': {'en': 'Next renewal', 'ar': 'التجديد التالي', 'fr': 'Prochain renouvellement'},
  'trialEnd': {'en': 'Trial ends', 'ar': 'نهاية التجربة', 'fr': 'Fin d\'essai'},
  'addTrial': {'en': 'Add trial period', 'ar': 'إضافة فترة تجربة', 'fr': 'Ajouter un essai'},
  'removeTrial': {'en': 'Remove trial', 'ar': 'إزالة التجربة', 'fr': 'Retirer l\'essai'},
  'endDate': {'en': 'Access ends', 'ar': 'نهاية الوصول', 'fr': 'Fin d\'accès'},
  'paymentMethod': {'en': 'Payment method', 'ar': 'طريقة الدفع', 'fr': 'Moyen de paiement'},
  'paymentHint': {'en': 'e.g. Visa •• 4242 (label only)', 'ar': 'مثال: فيزا •• 4242 (للتسمية فقط)', 'fr': 'ex. Visa •• 4242 (étiquette)'},
  'category': {'en': 'Category', 'ar': 'الفئة', 'fr': 'Catégorie'},
  'notes': {'en': 'Notes', 'ar': 'ملاحظات', 'fr': 'Notes'},
  'reminders': {'en': 'Renewal reminders', 'ar': 'تذكيرات التجديد', 'fr': 'Rappels de renouvellement'},
  'trialReminders': {'en': 'Trial reminders', 'ar': 'تذكيرات التجربة', 'fr': 'Rappels d\'essai'},
  'remindDaysHint': {'en': 'Days before, comma separated (e.g. 7, 3, 1, 0)', 'ar': 'أيام قبل الموعد، مفصولة بفواصل (مثال: 7، 3، 1، 0)', 'fr': 'Jours avant, séparés par des virgules (ex. 7, 3, 1, 0)'},
  'sharedSub': {'en': 'Household subscription', 'ar': 'اشتراك عائلي مشترك', 'fr': 'Abonnement partagé'},
  'sharedWith': {'en': 'Shared with (people)', 'ar': 'مشترك مع (أشخاص)', 'fr': 'Partagé avec (personnes)'},
  'iconLabel': {'en': 'Icon', 'ar': 'الأيقونة', 'fr': 'Icône'},
  'colorLabel': {'en': 'Color', 'ar': 'اللون', 'fr': 'Couleur'},
  'invalidPrice': {'en': 'Enter a valid price', 'ar': 'أدخل سعرًا صحيحًا', 'fr': 'Prix invalide'},
  'invalidName': {'en': 'Enter a name', 'ar': 'أدخل اسمًا', 'fr': 'Nom requis'},

  // Detail page
  'markRenewed': {'en': 'Mark renewed', 'ar': 'تم التجديد', 'fr': 'Marquer renouvelé'},
  'changePrice': {'en': 'Price changed', 'ar': 'تغيّر السعر', 'fr': 'Changer le prix'},
  'priceHistory': {'en': 'Price history', 'ar': 'سجل الأسعار', 'fr': 'Historique des prix'},
  'noHistory': {'en': 'No price changes recorded yet.', 'ar': 'لا تغييرات سعر مسجلة بعد.', 'fr': 'Aucun changement de prix.'},
  'pause': {'en': 'Pause', 'ar': 'إيقاف مؤقت', 'fr': 'Pause'},
  'resume': {'en': 'Resume', 'ar': 'استئناف', 'fr': 'Reprendre'},
  'cancelSub': {'en': 'Mark cancelled', 'ar': 'وضع كملغى', 'fr': 'Marquer résilié'},
  'reactivate': {'en': 'Reactivate', 'ar': 'إعادة تفعيل', 'fr': 'Réactiver'},
  'cancelNote': {'en': 'Subwise does not cancel the service for you. Cancel it with the provider, then mark it here.', 'ar': 'سابوايز لا يلغي الخدمة نيابة عنك. ألغها لدى المزود ثم سجّل ذلك هنا.', 'fr': 'Subwise ne résilie pas le service. Résiliez-le chez le fournisseur, puis marquez-le ici.'},
  'monthlyEquivalent': {'en': 'Monthly equivalent', 'ar': 'المعادل الشهري', 'fr': 'Équivalent mensuel'},
  'yourShare': {'en': 'Your share', 'ar': 'حصتك', 'fr': 'Votre part'},
  'since': {'en': 'since', 'ar': 'منذ', 'fr': 'depuis'},

  // Calendar
  'nothingThatDay': {'en': 'No renewals this day', 'ar': 'لا تجديدات في هذا اليوم', 'fr': 'Aucun renouvellement ce jour'},

  // Insights
  'monthlyTotal': {'en': 'Monthly', 'ar': 'شهريًا', 'fr': 'Mensuel'},
  'yearlyTotal': {'en': 'Yearly', 'ar': 'سنويًا', 'fr': 'Annuel'},
  'activeCount': {'en': 'active subscriptions', 'ar': 'اشتراكات نشطة', 'fr': 'abonnements actifs'},
  'byCategory': {'en': 'By category (monthly)', 'ar': 'حسب الفئة (شهريًا)', 'fr': 'Par catégorie (mensuel)'},
  'potentialSavings': {'en': 'Potential savings', 'ar': 'توفير محتمل', 'fr': 'Économies possibles'},
  'savingsHint': {'en': 'paid yearly at a typical ~17% discount', 'ar': 'عند الدفع سنويًا بخصم نموذجي ‎~17%‎', 'fr': 'en payant annuellement (~17% de remise typique)'},
  'savingsBody': {'en': 'Switching these monthly plans to annual billing could save about', 'ar': 'تحويل هذه الخطط الشهرية إلى دفع سنوي قد يوفر حوالي', 'fr': 'Passer ces forfaits mensuels à l\'annuel pourrait économiser environ'},
  'duplicates': {'en': 'Possible duplicates', 'ar': 'تكرارات محتملة', 'fr': 'Doublons possibles'},
  'duplicatesHint': {'en': 'These look similar. Keep both or remove one.', 'ar': 'هذه الاشتراكات متشابهة. احتفظ بكليهما أو احذف أحدهما.', 'fr': 'Ceux-ci se ressemblent. Gardez les deux ou supprimez-en un.'},
  'noDuplicates': {'en': 'No duplicates found.', 'ar': 'لا توجد تكرارات.', 'fr': 'Aucun doublon.'},
  'trialsEnding': {'en': 'Trials ending soon', 'ar': 'تجارب تنتهي قريبًا', 'fr': 'Essais bientôt terminés'},
  'multiCurrencyNote': {'en': 'Totals are grouped by currency; no conversion is applied.', 'ar': 'المجاميع مجمعة حسب العملة دون تحويل.', 'fr': 'Les totaux sont groupés par devise, sans conversion.'},

  // Settings
  'defaultCurrency': {'en': 'Default currency', 'ar': 'العملة الافتراضية', 'fr': 'Devise par défaut'},
  'language': {'en': 'Language', 'ar': 'اللغة', 'fr': 'Langue'},
  'systemDefault': {'en': 'System default', 'ar': 'لغة النظام', 'fr': 'Langue du système'},
  'notifications': {'en': 'Notifications', 'ar': 'الإشعارات', 'fr': 'Notifications'},
  'exactAlarmsOn': {'en': 'Exact reminders: on', 'ar': 'تذكيرات دقيقة: مفعّلة', 'fr': 'Rappels exacts : activés'},
  'exactAlarmsOff': {'en': 'Exact reminders: off (reminders may arrive a few minutes late)', 'ar': 'تذكيرات دقيقة: غير مفعّلة (قد تصل متأخرة دقائق)', 'fr': 'Rappels exacts : désactivés (quelques minutes de retard possibles)'},
  'exportCsv': {'en': 'Export CSV', 'ar': 'تصدير CSV', 'fr': 'Exporter en CSV'},
  'importCsv': {'en': 'Import CSV', 'ar': 'استيراد CSV', 'fr': 'Importer un CSV'},
  'importOk': {'en': 'Imported', 'ar': 'تم الاستيراد', 'fr': 'Importé'},
  'importFail': {'en': 'Import failed', 'ar': 'فشل الاستيراد', 'fr': 'Échec de l\'import'},
  'csvHint': {'en': 'Columns: name, price, currency, cycle, start_date, renewal_date, trial_end, status, payment_method, category, notes, shared, shared_with', 'ar': 'الأعمدة: name, price, currency, cycle, start_date, renewal_date, trial_end, status, payment_method, category, notes, shared, shared_with', 'fr': 'Colonnes : name, price, currency, cycle, start_date, renewal_date, trial_end, status, payment_method, category, notes, shared, shared_with'},
  'privacyTitle': {'en': 'Privacy', 'ar': 'الخصوصية', 'fr': 'Confidentialité'},
  'privacyBody': {'en': 'Subwise stores everything on this device. No accounts, no bank connections, no analytics, no ads. Notifications are scheduled locally. Deleting the app deletes its data.', 'ar': 'يخزّن سابوايز كل شيء على هذا الجهاز. لا حسابات، لا ربط بنكي، لا تحليلات، لا إعلانات. الإشعارات مجدولة محليًا. حذف التطبيق يحذف بياناته.', 'fr': 'Subwise stocke tout sur cet appareil. Aucun compte, aucune connexion bancaire, aucune analyse, aucune pub. Notifications programmées localement. Supprimer l\'app supprime ses données.'},
  'version': {'en': 'Version', 'ar': 'الإصدار', 'fr': 'Version'},

  // Actions
  'save': {'en': 'Save', 'ar': 'حفظ', 'fr': 'Enregistrer'},
  'cancel': {'en': 'Cancel', 'ar': 'إلغاء', 'fr': 'Annuler'},
  'delete': {'en': 'Delete', 'ar': 'حذف', 'fr': 'Supprimer'},
  'deleteConfirm': {'en': 'Delete this subscription and its history?', 'ar': 'حذف هذا الاشتراك وسجله؟', 'fr': 'Supprimer cet abonnement et son historique ?'},
  'done': {'en': 'Done', 'ar': 'تم', 'fr': 'OK'},
  'edit': {'en': 'Edit', 'ar': 'تعديل', 'fr': 'Modifier'},
  'optional': {'en': 'optional', 'ar': 'اختياري', 'fr': 'optionnel'},

  // Notification bodies
  'notifRenewalTitle': {'en': 'Renewal coming up', 'ar': 'تجديد قادم', 'fr': 'Renouvellement à venir'},
  'notifTrialTitle': {'en': 'Trial ending', 'ar': 'التجربة تنتهي', 'fr': 'Fin d\'essai'},
  'dayToday': {'en': 'today', 'ar': 'اليوم', 'fr': 'aujourd\'hui'},
  'dayTomorrow': {'en': 'tomorrow', 'ar': 'غدًا', 'fr': 'demain'},
  'inDays': {'en': 'in', 'ar': 'خلال', 'fr': 'dans'},

  // Categories
  'cat_streaming': {'en': 'Streaming', 'ar': 'بث', 'fr': 'Streaming'},
  'cat_music': {'en': 'Music', 'ar': 'موسيقى', 'fr': 'Musique'},
  'cat_cloud': {'en': 'Cloud', 'ar': 'سحابة', 'fr': 'Cloud'},
  'cat_software': {'en': 'Software', 'ar': 'برامج', 'fr': 'Logiciels'},
  'cat_gaming': {'en': 'Gaming', 'ar': 'ألعاب', 'fr': 'Jeux'},
  'cat_fitness': {'en': 'Fitness', 'ar': 'لياقة', 'fr': 'Sport'},
  'cat_food': {'en': 'Food', 'ar': 'طعام', 'fr': 'Restauration'},
  'cat_transport': {'en': 'Transport', 'ar': 'نقل', 'fr': 'Transport'},
  'cat_utilities': {'en': 'Utilities', 'ar': 'مرافق', 'fr': 'Services'},
  'cat_telecom': {'en': 'Telecom', 'ar': 'اتصالات', 'fr': 'Télécom'},
  'cat_education': {'en': 'Education', 'ar': 'تعليم', 'fr': 'Éducation'},
  'cat_news': {'en': 'News', 'ar': 'أخبار', 'fr': 'Actualités'},
  'cat_finance': {'en': 'Finance', 'ar': 'مالية', 'fr': 'Finance'},
  'cat_health': {'en': 'Health', 'ar': 'صحة', 'fr': 'Santé'},
  'cat_shopping': {'en': 'Shopping', 'ar': 'تسوق', 'fr': 'Shopping'},
  'cat_other': {'en': 'Other', 'ar': 'أخرى', 'fr': 'Autre'},
};
