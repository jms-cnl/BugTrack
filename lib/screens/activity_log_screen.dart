import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../database/sqlite_service.dart';
import '../models/activity_log.dart';
import '../providers/activity_log_provider.dart';

class ActivityLogScreen extends StatelessWidget {
  const ActivityLogScreen({
    super.key,
    required this.bugId,
  });

  final String bugId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ActivityLogProvider(
        sqliteService: context.read<SqliteService>(),
      )..loadLogs(bugId),
      child: Scaffold(
        appBar: AppBar(
          title: Text('Activity Logs - $bugId'),
        ),
        body: Consumer<ActivityLogProvider>(
          builder: (context, provider, _) {
            final logs = provider.logs;

            if (logs.isEmpty) {
              return const Center(
                child: Text(
                  'No activity logs found.',
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: logs.length,
              itemBuilder: (context, index) {
                final ActivityLog log = logs[index];

                return Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.history,
                    ),
                    title: Text(log.action),
                    subtitle: Text(log.timestamp),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}