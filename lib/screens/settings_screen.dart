import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/bug_provider.dart';
import '../providers/theme_provider.dart';
import '../services/csv_export_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: ListView(
        children: [
          Text(
            'Settings',
            style: Theme.of(context).textTheme.headlineMedium,
          ),

          const SizedBox(height: 24),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Appearance',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),

                  const SizedBox(height: 12),

                  SwitchListTile(
                    secondary: const Icon(Icons.dark_mode),
                    title: const Text('Dark Mode'),
                    subtitle: const Text(
                      'Switch between light and dark theme',
                    ),
                    value: themeProvider.isDarkMode,
                    onChanged: (_) async {
                      await themeProvider.toggleTheme();
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Database',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton.icon(
                    icon: const Icon(Icons.delete_forever),
                    label: const Text('Reset Database'),
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Reset Database'),
                          content: const Text(
                            'This will permanently delete all bugs and activity logs.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context, false);
                              },
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context, true);
                              },
                              child: const Text('Reset'),
                            ),
                          ],
                        ),
                      );

                      if (confirmed == true && context.mounted) {
                        await context
                            .read<BugProvider>()
                            .resetDatabase();

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Database reset successfully',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Application',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton.icon(
                    icon: const Icon(Icons.download),
                    label: const Text('Export Bugs CSV'),
                    onPressed: () async {
                      final bugs =
                          context.read<BugProvider>().bugs;

                      final filePath =
                          await CsvExportService()
                              .exportBugs(bugs);

                      if (context.mounted) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          SnackBar(
                            content: Text(
                              'CSV exported to:\n$filePath',
                            ),
                          ),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 12),

                  const ListTile(
                    leading: Icon(Icons.info_outline),
                    title: Text('BugTrack Pro'),
                    subtitle: Text('Version 1.0.0'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}