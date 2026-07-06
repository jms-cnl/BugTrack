import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/bug.dart';

class CsvExportService {
  Future<String> exportBugs(List<Bug> bugs) async {
    final directory = await getApplicationDocumentsDirectory();

    final file = File(
      '${directory.path}/bugs_export.csv',
    );

    final buffer = StringBuffer();

    buffer.writeln(
      'Bug ID,Title,Status,Severity,Reporter,Assigned To',
    );

    for (final bug in bugs) {
      buffer.writeln(
        '${bug.bugId},'
        '${bug.title},'
        '${bug.status},'
        '${bug.severity},'
        '${bug.reporter},'
        '${bug.assignedTo ?? ''}',
      );
    }

    await file.writeAsString(
      buffer.toString(),
    );

    return file.path;
  }
}