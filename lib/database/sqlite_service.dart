import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/activity_log.dart';
import '../models/bug.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class DashboardMetrics {
  const DashboardMetrics({
    required this.totalBugs,
    required this.openBugs,
    required this.inProgressBugs,
    required this.fixedBugs,
    required this.closedBugs,
    required this.criticalBugs,
  });

  final int totalBugs;
  final int openBugs;
  final int inProgressBugs;
  final int fixedBugs;
  final int closedBugs;
  final int criticalBugs;

  static const empty = DashboardMetrics(
    totalBugs: 0,
    openBugs: 0,
    inProgressBugs: 0,
    fixedBugs: 0,
    closedBugs: 0,
    criticalBugs: 0,
  );
}

class SqliteService {
  SqliteService();

  Database? _database;

  Future<void> initialize() async {
    if (_database != null) {
      return;
    }

    if (_isDesktopPlatform) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final directory = await getApplicationDocumentsDirectory();
    final path = p.join(directory.path, AppConstants.databaseName);

    _database = await openDatabase(
  path,
  version: AppConstants.databaseVersion,
  onConfigure: (db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  },
  onCreate: _onCreate,
  onUpgrade: (db, oldVersion, newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE bugs ADD COLUMN screenshot_path TEXT',
      );
    }
  },
);
  }

  Database get database {
    final db = _database;
    if (db == null) {
      throw StateError('SqliteService.initialize() must be called first.');
    }
    return db;
  }

  bool get _isDesktopPlatform {
    if (kIsWeb) {
      return false;
    }
    return Platform.isWindows || Platform.isLinux || Platform.isMacOS;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bugs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bug_id TEXT NOT NULL UNIQUE,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        severity TEXT NOT NULL,
        status TEXT NOT NULL,
        reporter TEXT NOT NULL,
        assigned_to TEXT,
        resolution_notes TEXT,
        screenshot_path TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE activity_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bug_id TEXT NOT NULL,
        action TEXT NOT NULL,
        timestamp TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE bug_id_counter (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        last_value INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.insert('bug_id_counter', {'id': 1, 'last_value': 0});
  }

  Future<List<Bug>> getAllBugs() async {
    final rows = await database.query(
      'bugs',
      orderBy: 'updated_at DESC',
    );
    return rows.map(Bug.fromMap).toList();
  }

  Future<Bug?> getBugById(int id) async {
    final rows = await database.query(
      'bugs',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return Bug.fromMap(rows.first);
  }

  Future<Bug?> getBugByBugId(String bugId) async {
    final rows = await database.query(
      'bugs',
      where: 'bug_id = ?',
      whereArgs: [bugId],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return Bug.fromMap(rows.first);
  }

  Future<List<ActivityLog>> getActivityLogsForBug(String bugId) async {
    final rows = await database.query(
      'activity_logs',
      where: 'bug_id = ?',
      whereArgs: [bugId],
      orderBy: 'timestamp DESC, id DESC',
    );
    return rows.map(ActivityLog.fromMap).toList();
  }

  Future<DashboardMetrics> getDashboardMetrics() async {
    final total = Sqflite.firstIntValue(
          await database.rawQuery('SELECT COUNT(*) FROM bugs'),
        ) ??
        0;

    Future<int> countByStatus(String status) async {
      return Sqflite.firstIntValue(
            await database.rawQuery(
              'SELECT COUNT(*) FROM bugs WHERE status = ?',
              [status],
            ),
          ) ??
          0;
    }

    final critical = Sqflite.firstIntValue(
          await database.rawQuery(
            'SELECT COUNT(*) FROM bugs WHERE severity = ?',
            [BugSeverity.critical],
          ),
        ) ??
        0;

    return DashboardMetrics(
      totalBugs: total,
      openBugs: await countByStatus(BugStatus.open),
      inProgressBugs: await countByStatus(BugStatus.inProgress),
      fixedBugs: await countByStatus(BugStatus.fixed),
      closedBugs: await countByStatus(BugStatus.closed),
      criticalBugs: critical,
    );
  }

  Future<String> _nextBugId(DatabaseExecutor executor) async {
    final rows = await executor.query(
      'bug_id_counter',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (rows.isEmpty) {
      await executor.insert('bug_id_counter', {'id': 1, 'last_value': 0});
    }

    final currentValue = Sqflite.firstIntValue(
          await executor.rawQuery(
            'SELECT last_value FROM bug_id_counter WHERE id = 1',
          ),
        ) ??
        0;

    final nextValue = currentValue + 1;
    await executor.update(
      'bug_id_counter',
      {'last_value': nextValue},
      where: 'id = ?',
      whereArgs: [1],
    );

    return Helpers.formatBugId(nextValue);
  }

  Future<void> _insertActivityLog(
    DatabaseExecutor executor, {
    required String bugId,
    required String action,
  }) async {
    await executor.insert('activity_logs', {
      'bug_id': bugId,
      'action': action,
      'timestamp': Helpers.nowTimestamp(),
    });
  }

  Future<Bug> insertBug(Bug bug) async {
    late Bug createdBug;

    await database.transaction((txn) async {
      final bugId = await _nextBugId(txn);
      final timestamp = Helpers.nowTimestamp();

      final id = await txn.insert('bugs', {
        'bug_id': bugId,
        'title': bug.title.trim(),
        'description': bug.description.trim(),
        'severity': bug.severity,
        'status': bug.status,
        'reporter': bug.reporter.trim(),
        'assigned_to': _nullableTrim(bug.assignedTo),
        'resolution_notes': _nullableTrim(bug.resolutionNotes),
	'screenshot_path': bug.screenshotPath,
        'created_at': timestamp,
        'updated_at': timestamp,
      });

      await _insertActivityLog(
        txn,
        bugId: bugId,
        action: ActivityLogAction.bugCreated,
      );

      createdBug = bug.copyWith(
        id: id,
        bugId: bugId,
        createdAt: timestamp,
        updatedAt: timestamp,
      );
    });

    return createdBug;
  }

  Future<Bug> updateBug({
    required Bug bug,
    required Bug previousBug,
    required String activityMessage,
  }) async {
    final timestamp = Helpers.nowTimestamp();

    await database.transaction((txn) async {
      await txn.update(
        'bugs',
        {
          'title': bug.title.trim(),
          'description': bug.description.trim(),
          'severity': bug.severity,
          'status': bug.status,
          'assigned_to': _nullableTrim(bug.assignedTo),
          'resolution_notes': _nullableTrim(bug.resolutionNotes),
          'updated_at': timestamp,
        },
        where: 'id = ?',
        whereArgs: [bug.id],
      );

      await _insertActivityLog(
        txn,
        bugId: bug.bugId,
        action: activityMessage,
      );
    });

    return bug.copyWith(updatedAt: timestamp);
  }

  Future<void> deleteBug(Bug bug) async {
    await database.transaction((txn) async {
      await txn.delete(
        'activity_logs',
        where: 'bug_id = ?',
        whereArgs: [bug.bugId],
      );

      await txn.delete(
        'bugs',
        where: 'id = ?',
        whereArgs: [bug.id],
      );
    });
  }

  String? _nullableTrim(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }

  Future<void> resetDatabase() async {
  final db = await database;

  await db.delete('activity_logs');
  await db.delete('bugs');
}

Future<void> close() async {
  await _database?.close();
  _database = null;
}
}
 
