import 'package:flutter/material.dart';

import '../database/sqlite_service.dart';
import '../models/bug.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class BugProvider extends ChangeNotifier {
  BugProvider({required SqliteService sqliteService})
      : _sqliteService = sqliteService;

  final SqliteService _sqliteService;

  List<Bug> _bugs = [];
  DashboardMetrics _metrics = DashboardMetrics.empty;
  bool _isLoading = false;
  String? _errorMessage;

  List<Bug> get bugs => List.unmodifiable(_bugs);
  DashboardMetrics get metrics => _metrics;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasBugs => _bugs.isNotEmpty;

  Future<void> initialize() async {
    await refresh();
  }

  Future<void> refresh() async {
    _setLoading(true);
    try {
      _bugs = await _sqliteService.getAllBugs();
      _metrics = await _sqliteService.getDashboardMetrics();
      _errorMessage = null;
    } catch (error) {
      _errorMessage = 'Unable to load bugs. Please try again.';
      _bugs = [];
      _metrics = DashboardMetrics.empty;
    } finally {
      _setLoading(false);
    }
  }

  Future<Bug?> getBugById(int id) {
    return _sqliteService.getBugById(id);
  }

  Future<Bug> createBug({
  required String title,
  required String description,
  required String severity,
  required String reporter,
  String? assignedTo,
  String? screenshotPath,
}) async {
  final bug = Bug(
    bugId: '',
    title: title,
    description: description,
    severity: severity,
    status: BugStatus.open,
    reporter: reporter,
    assignedTo: assignedTo,
    screenshotPath: screenshotPath,
    createdAt: '',
    updatedAt: '',
  );

  final createdBug = await _sqliteService.insertBug(bug);
  await refresh();
  return createdBug;
}

  Future<Bug> updateBug(Bug updatedBug, {required Bug previousBug}) async {
    if (!Helpers.canTransitionStatus(previousBug.status, updatedBug.status)) {
      throw StateError(
        'Invalid status transition from ${previousBug.status} to ${updatedBug.status}.',
      );
    }

    final resolutionError = Helpers.validateResolutionNotes(
      status: updatedBug.status,
      notes: updatedBug.resolutionNotes,
    );
    if (resolutionError != null) {
      throw ArgumentError(resolutionError);
    }

    final activityMessage = _buildUpdateActivityMessage(
      previousBug: previousBug,
      updatedBug: updatedBug,
    );

    final savedBug = await _sqliteService.updateBug(
      bug: updatedBug,
      previousBug: previousBug,
      activityMessage: activityMessage,
    );

    await refresh();
    return savedBug;
  }

  Future<void> deleteBug(Bug bug) async {
    await _sqliteService.deleteBug(bug);
    await refresh();
  }

Future<void> resetDatabase() async {
  await _sqliteService.resetDatabase();
  await refresh();
}

  String _buildUpdateActivityMessage({
    required Bug previousBug,
    required Bug updatedBug,
  }) {
    if (previousBug.status != updatedBug.status) {
      if (updatedBug.status == BugStatus.fixed) {
        return ActivityLogAction.bugFixed;
      }
      if (updatedBug.status == BugStatus.closed) {
        return ActivityLogAction.bugClosed;
      }
      return '${ActivityLogAction.statusChanged}: ${previousBug.status} -> ${updatedBug.status}';
    }

    final previousAssignee = previousBug.assignedTo ?? 'Unassigned';
    final updatedAssignee = updatedBug.assignedTo ?? 'Unassigned';
    if (previousAssignee != updatedAssignee) {
      return '${ActivityLogAction.assignmentChanged}: Assigned to $updatedAssignee';
    }

    return ActivityLogAction.bugUpdated;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
