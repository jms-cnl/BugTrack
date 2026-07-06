import 'package:csv/csv.dart';

import '../database/sqlite_service.dart';
import '../models/bug.dart';
import '../utils/constants.dart';

/// Handles CSV export of bug records from SQLite.
class ExportService {
  ExportService({required SqliteService sqliteService})
      : _sqliteService = sqliteService;

  final SqliteService _sqliteService;

  Future<String> buildCsvContent() async {
    final bugs = await _sqliteService.getAllBugs();
    return _encodeBugsToCsv(bugs);
  }

  String _encodeBugsToCsv(List<Bug> bugs) {
    final rows = <List<String>>[
      const [
        'Bug ID',
        'Title',
        'Severity',
        'Status',
        'Reporter',
        'Assigned Developer',
        'Created Date',
      ],
      ...bugs.map(
        (bug) => [
          bug.bugId,
          bug.title,
          bug.severity,
          bug.status,
          bug.reporter,
          bug.assignedTo ?? '',
          bug.createdAt,
        ],
      ),
    ];

    return const ListToCsvConverter().convert(rows);
  }

  String get defaultFileName => AppConstants.csvFileName;
}
