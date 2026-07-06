import 'package:flutter/material.dart';

/// Application-wide constants derived from the portfolio design system and SSD.
abstract final class AppConstants {
  static const String appName = 'BugTrack';
  static const String databaseName = 'bugtrack.db';
  static const String databaseVersionKey = 'database_version';
  static const int databaseVersion = 2;

  static const String themePreferenceKey = 'theme_mode';

  static const double desktopBreakpoint = 900;

  static const String csvFileName = 'bugs_report.csv';
  static const String bugIdPrefix = 'BUG-';
  static const int bugIdPadWidth = 4;

  static const int titleMinLength = 5;
  static const int titleMaxLength = 100;
  static const int descriptionMinLength = 10;
  static const int reporterMaxLength = 50;
  static const int assignedToMaxLength = 50;

  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm';
}

abstract final class BugStatus {
  static const String open = 'Open';
  static const String inProgress = 'In Progress';
  static const String fixed = 'Fixed';
  static const String closed = 'Closed';

  static const List<String> values = [
    open,
    inProgress,
    fixed,
    closed,
  ];
}

abstract final class BugSeverity {
  static const String low = 'Low';
  static const String medium = 'Medium';
  static const String high = 'High';
  static const String critical = 'Critical';

  static const List<String> values = [
    low,
    medium,
    high,
    critical,
  ];
}

abstract final class ActivityLogAction {
  static const String bugCreated = 'Bug Created';
  static const String bugUpdated = 'Bug Updated';
  static const String statusChanged = 'Status Changed';
  static const String bugFixed = 'Bug Fixed';
  static const String bugClosed = 'Bug Closed';
  static const String bugDeleted = 'Bug Deleted';
  static const String assignmentChanged = 'Assignment Changed';
}

/// Portfolio-derived color tokens for BugTrack Pro.
abstract final class AppColors {
  static const Color accent = Color(0xFFC8D5D9);

  static const Color darkBackground = Color(0xFF0B0C10);
  static const Color darkText = Color(0xFFEEF3F5);
  static const Color darkMuted = Color(0xFFA4B0B6);
  static const Color darkPanel = Color(0xB80B0C10);
  static const Color darkSurface = Color(0xFF121418);

  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF2E3438);
  static const Color lightMuted = Color(0xFF6B7780);
  static const Color lightSurface = Color(0xFFF3F5F6);

  static const Color border = Color(0x1CEEF3F5);
  static const Color borderStrong = Color(0x38EEF3F5);
  static const Color lightBorder = Color(0x1A2E3438);

  static const Color severityLow = Color(0xFF4CAF50);
  static const Color severityMedium = Color(0xFFFFC107);
  static const Color severityHigh = Color(0xFFFF9800);
  static const Color severityCritical = Color(0xFFF44336);
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class AppRadius {
  static const double card = 8;
  static const double pill = 999;
}
