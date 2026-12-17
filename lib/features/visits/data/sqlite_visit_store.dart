import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../domain/visit.dart';
import 'visit_store.dart';

class SqliteVisitStore implements VisitStore {
  SqliteVisitStore(this.db);
  final Database db;

  static Future<SqliteVisitStore> open() async {
    final location = path.join(await getDatabasesPath(), 'visits.db');
    final db = await openDatabase(
      location,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
        CREATE TABLE visits (
          id TEXT PRIMARY KEY,
          shop_name TEXT NOT NULL,
          outcome TEXT NOT NULL,
          note TEXT NOT NULL,
          created_at INTEGER NOT NULL,
          synced_at INTEGER,
          attempts INTEGER NOT NULL DEFAULT 0,
          next_attempt_at INTEGER
        )
      ''');
        await db.execute('CREATE INDEX visits_created ON visits(created_at)');
      },
    );
    return SqliteVisitStore(db);
  }

  @override
  Future<void> insert(Visit visit) async {
    await db.insert('visits', visit.toMap());
  }

  @override
  Future<List<Visit>> between(DateTime start, DateTime end) async {
    final rows = await db.query(
      'visits',
      where: 'created_at >= ? AND created_at < ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(Visit.fromMap).toList();
  }

  @override
  Future<List<Visit>> pending(DateTime now, {bool force = false}) async {
    final rows = await db.query(
      'visits',
      where: force ? 'synced_at IS NULL' : 'synced_at IS NULL AND (next_attempt_at IS NULL OR next_attempt_at <= ?)',
      whereArgs: force ? null : [now.millisecondsSinceEpoch],
      orderBy: 'created_at ASC',
    );
    return rows.map(Visit.fromMap).toList();
  }

  @override
  Future<void> markSynced(String id, DateTime at) async {
    await db.update(
      'visits',
      {'synced_at': at.millisecondsSinceEpoch, 'next_attempt_at': null},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> markFailed(
    String id,
    int attempts,
    DateTime nextAttemptAt,
  ) async {
    await db.update(
      'visits',
      {
        'attempts': attempts,
        'next_attempt_at': nextAttemptAt.millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
