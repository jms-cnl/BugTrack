import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bug.dart';
import '../providers/bug_provider.dart';
import '../utils/constants.dart';
import 'add_bug_screen.dart';
import 'bug_details_screen.dart';

class BugListScreen extends StatefulWidget {
  const BugListScreen({super.key});

  @override
  State<BugListScreen> createState() => _BugListScreenState();
}

class _BugListScreenState extends State<BugListScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  String _searchText = '';
  String _statusFilter = 'All';
  String _severityFilter = 'All';
  String _sortBy = 'Newest';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Bug> _filteredBugs(List<Bug> bugs) {
    var results = List<Bug>.from(bugs);

    if (_searchText.isNotEmpty) {
      results = results.where((bug) {
        final query = _searchText.toLowerCase();

        return bug.title.toLowerCase().contains(query) ||
            bug.bugId.toLowerCase().contains(query) ||
            bug.reporter.toLowerCase().contains(query);
      }).toList();
    }

    if (_statusFilter != 'All') {
      results = results
          .where((bug) => bug.status == _statusFilter)
          .toList();
    }

    if (_severityFilter != 'All') {
      results = results
          .where((bug) => bug.severity == _severityFilter)
          .toList();
    }

    switch (_sortBy) {
      case 'Oldest':
        results = results.reversed.toList();
        break;

      case 'Severity':
        const severityOrder = {
          'Critical': 4,
          'High': 3,
          'Medium': 2,
          'Low': 1,
        };

        results.sort(
          (a, b) =>
              (severityOrder[b.severity] ?? 0)
                  .compareTo(
            severityOrder[a.severity] ?? 0,
          ),
        );
        break;

      case 'Status':
        results.sort(
          (a, b) => a.status.compareTo(b.status),
        );
        break;

      default:
        break;
    }

    return results;
  }

  Future<void> _confirmDelete(
    BuildContext context,
    BugProvider provider,
    Bug bug,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Delete Bug'),
          content: Text(
            'Delete ${bug.bugId}?',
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
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await provider.deleteBug(bug);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BugProvider>();

    final bugs = _filteredBugs(provider.bugs);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  'Bug List',
                  style:
                      Theme.of(context).textTheme.headlineMedium,
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const AddBugScreen(),
                      ),
                    );
                  },
                  child: const Text('Create Bug'),
                ),
              ],
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Search Bugs',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  _searchText = value;
                });
              },
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _statusFilter,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                    ),
                    items: [
                      'All',
                      ...BugStatus.values,
                    ]
                        .map(
                          (e) => DropdownMenuItem(
                            value: e,
                            child: Text(e),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _statusFilter = value!;
                      });
                    },
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _severityFilter,
                    decoration: const InputDecoration(
                      labelText: 'Severity',
                    ),
                    items: [
                      'All',
                      ...BugSeverity.values,
                    ]
                        .map(
                          (e) => DropdownMenuItem(
                            value: e,
                            child: Text(e),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _severityFilter = value!;
                      });
                    },
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _sortBy,
                    decoration: const InputDecoration(
                      labelText: 'Sort',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Newest',
                        child: Text('Newest'),
                      ),
                      DropdownMenuItem(
                        value: 'Oldest',
                        child: Text('Oldest'),
                      ),
                      DropdownMenuItem(
                        value: 'Severity',
                        child: Text('Severity'),
                      ),
                      DropdownMenuItem(
                        value: 'Status',
                        child: Text('Status'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _sortBy = value!;
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: bugs.length,
                itemBuilder: (context, index) {
                  final bug = bugs[index];

                  return Card(
                    child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                BugDetailsScreen(
                              bug: bug,
                            ),
                          ),
                        );
                      },
                      title: Text(bug.title),
                      subtitle: Text(
                        '${bug.bugId} • ${bug.status} • ${bug.severity}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          _confirmDelete(
                            context,
                            provider,
                            bug,
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}