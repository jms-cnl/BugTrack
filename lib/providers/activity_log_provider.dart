import 'package:flutter/material.dart';

import '../database/sqlite_service.dart';
import '../models/activity_log.dart';

class ActivityLogProvider extends ChangeNotifier {
  ActivityLogProvider({
    required SqliteService sqliteService,
  }) : _sqliteService = sqliteService;

  final SqliteService _sqliteService;

  List<ActivityLog> _logs = [];

  List<ActivityLog> get logs => _logs;

  Future<void> loadLogs(String bugId) async {
    _logs = await _sqliteService.getActivityLogsForBug(
      bugId,
    );

    notifyListeners();
  }
}