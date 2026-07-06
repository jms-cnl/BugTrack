import 'package:intl/intl.dart';

import 'constants.dart';

abstract final class Helpers {
  static final DateFormat _dateTimeFormatter =
      DateFormat(AppConstants.dateTimeFormat);

  static String formatBugId(int counterValue) {
    return '${AppConstants.bugIdPrefix}${counterValue.toString().padLeft(AppConstants.bugIdPadWidth, '0')}';
  }

  static String formatTimestamp(DateTime dateTime) {
    return _dateTimeFormatter.format(dateTime.toLocal());
  }

  static DateTime? parseTimestamp(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    try {
      return _dateTimeFormatter.parseStrict(value);
    } catch (_) {
      return DateTime.tryParse(value);
    }
  }

  static String nowTimestamp() => formatTimestamp(DateTime.now());

  static bool canTransitionStatus(String fromStatus, String toStatus) {
    if (fromStatus == toStatus) {
      return true;
    }

    final fromIndex = BugStatus.values.indexOf(fromStatus);
    final toIndex = BugStatus.values.indexOf(toStatus);

    if (fromIndex == -1 || toIndex == -1) {
      return false;
    }

    return toIndex == fromIndex + 1;
  }

  static String? validateTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Title is required.';
    }
    if (trimmed.length < AppConstants.titleMinLength) {
      return 'Title must be at least ${AppConstants.titleMinLength} characters.';
    }
    if (trimmed.length > AppConstants.titleMaxLength) {
      return 'Title must be at most ${AppConstants.titleMaxLength} characters.';
    }
    return null;
  }

  static String? validateDescription(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Description is required.';
    }
    if (trimmed.length < AppConstants.descriptionMinLength) {
      return 'Description must be at least ${AppConstants.descriptionMinLength} characters.';
    }
    return null;
  }

  static String? validateReporter(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Reporter is required.';
    }
    if (trimmed.length > AppConstants.reporterMaxLength) {
      return 'Reporter must be at most ${AppConstants.reporterMaxLength} characters.';
    }
    return null;
  }

  static String? validateAssignedTo(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > AppConstants.assignedToMaxLength) {
      return 'Assigned developer must be at most ${AppConstants.assignedToMaxLength} characters.';
    }
    return null;
  }

  static String? validateResolutionNotes({
    required String status,
    required String? notes,
  }) {
    final requiresNotes =
        status == BugStatus.fixed || status == BugStatus.closed;
    if (!requiresNotes) {
      return null;
    }

    final trimmed = notes?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Resolution notes are required when status is $status.';
    }
    return null;
  }

  static bool requiresResolutionNotes(String status) {
    return status == BugStatus.fixed || status == BugStatus.closed;
  }
}
