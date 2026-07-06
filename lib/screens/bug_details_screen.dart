import 'dart:io';

import 'package:flutter/material.dart';

import '../models/bug.dart';
import 'activity_log_screen.dart';
import 'edit_bug_screen.dart';

class BugDetailsScreen extends StatelessWidget {
  const BugDetailsScreen({
    super.key,
    required this.bug,
  });

  final Bug bug;

  Widget _detailTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(bug.bugId),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bug.title,
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium,
                ),

                const SizedBox(height: 24),

                _detailTile('Bug ID', bug.bugId),
                _detailTile('Status', bug.status),
                _detailTile('Severity', bug.severity),
                _detailTile('Reporter', bug.reporter),

                _detailTile(
                  'Assigned To',
                  bug.assignedTo ?? 'Unassigned',
                ),

                _detailTile(
                  'Created',
                  bug.createdAt,
                ),

                _detailTile(
                  'Updated',
                  bug.updatedAt,
                ),

                const SizedBox(height: 24),

                const Text(
                  'Description',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(bug.description),

                if (bug.screenshotPath != null &&
                    bug.screenshotPath!.isNotEmpty) ...[
                  const SizedBox(height: 24),

                  const Text(
                    'Screenshot',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(bug.screenshotPath!),
                      height: 300,
                      fit: BoxFit.contain,
                      errorBuilder:
                          (context, error, stackTrace) {
                        return const Text(
                          'Unable to load screenshot',
                        );
                      },
                    ),
                  ),
                ],

                if (bug.resolutionNotes != null &&
                    bug.resolutionNotes!.isNotEmpty) ...[
                  const SizedBox(height: 24),

                  const Text(
                    'Resolution Notes',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(bug.resolutionNotes!),
                ],

                const SizedBox(height: 24),

                Row(
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit'),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditBugScreen(
                              bug: bug,
                            ),
                          ),
                        );

                        if (context.mounted) {
                          Navigator.pop(context);
                        }
                      },
                    ),

                    const SizedBox(width: 12),

                    ElevatedButton.icon(
                      icon: const Icon(Icons.history),
                      label: const Text('Activity Logs'),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ActivityLogScreen(
                              bugId: bug.bugId,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}