import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'models.dart';

class SubwiseDb {
  SubwiseDb._();
  static final SubwiseDb instance = SubwiseDb._();

  Database? _db;

  Future<Database> get db async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    return openDatabase(
      p.join(dir, 'subwise.db'),
      version: 1,
      onCreate: (d, v) async {
        await d.execute('''
CREATE TABLE subscriptions(
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  iconKey TEXT NOT NULL,
  colorValue INTEGER NOT NULL,
  category TEXT NOT NULL,
  priceCents INTEGER NOT NULL,
  currency TEXT NOT NULL,
  cycle TEXT NOT NULL,
  intervalDays INTEGER NOT NULL,
  startDate INTEGER NOT NULL,
  renewalDate INTEGER NOT NULL,
  trialEndDate INTEGER,
  endDate INTEGER,
  status TEXT NOT NULL,
  paymentMethod TEXT NOT NULL,
  notes TEXT NOT NULL,
  remindDaysBefore TEXT NOT NULL,
  trialRemindDaysBefore TEXT NOT NULL,
  shared INTEGER NOT NULL,
  sharedWith INTEGER NOT NULL,
  createdAt INTEGER NOT NULL,
  updatedAt INTEGER NOT NULL
)''');
        await d.execute('''
CREATE TABLE price_changes(
  id TEXT PRIMARY KEY,
  subscriptionId TEXT NOT NULL,
  oldCents INTEGER NOT NULL,
  newCents INTEGER NOT NULL,
  currency TEXT NOT NULL,
  changedAt INTEGER NOT NULL
)''');
        await d.execute(
            'CREATE INDEX idx_price_changes_sub ON price_changes(subscriptionId)');
      },
    );
  }

  Future<List<Subscription>> allSubscriptions() async {
    final rows = await (await db).query('subscriptions', orderBy: 'name COLLATE NOCASE');
    return rows.map(Subscription.fromMap).toList();
  }

  Future<void> upsert(Subscription s) async {
    await (await db).insert('subscriptions', s.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> delete(String id) async {
    final d = await db;
    await d.delete('subscriptions', where: 'id = ?', whereArgs: [id]);
    await d.delete('price_changes', where: 'subscriptionId = ?', whereArgs: [id]);
  }

  Future<List<PriceChange>> historyFor(String subscriptionId) async {
    final rows = await (await db).query('price_changes',
        where: 'subscriptionId = ?', whereArgs: [subscriptionId], orderBy: 'changedAt DESC');
    return rows.map(PriceChange.fromMap).toList();
  }

  Future<List<PriceChange>> allHistory() async {
    final rows =
        await (await db).query('price_changes', orderBy: 'changedAt DESC');
    return rows.map(PriceChange.fromMap).toList();
  }

  Future<void> addPriceChange(PriceChange c) async {
    await (await db).insert('price_changes', c.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
