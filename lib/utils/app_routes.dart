/// Named route identifiers for BugTrack Pro navigation shell.
abstract final class AppRoutes {
  static const String dashboard = '/dashboard';
  static const String bugList = '/bugs';
  static const String createBug = '/bugs/create';
  static const String reports = '/reports';
  static const String settings = '/settings';

  static const String initialRoute = dashboard;

  static const List<AppRouteDefinition> mobileRoutes = [
    AppRouteDefinition(
      route: dashboard,
      label: 'Dashboard',
      iconName: 'dashboard',
    ),
    AppRouteDefinition(
      route: bugList,
      label: 'Bugs',
      iconName: 'bug_report',
    ),
    AppRouteDefinition(
      route: createBug,
      label: 'Create Bug',
      iconName: 'add_circle_outline',
    ),
    AppRouteDefinition(
      route: reports,
      label: 'Reports',
      iconName: 'assessment',
    ),
    AppRouteDefinition(
      route: settings,
      label: 'Settings',
      iconName: 'settings',
    ),
  ];

  static const List<AppRouteDefinition> desktopRoutes = [
    AppRouteDefinition(
      route: dashboard,
      label: 'Dashboard',
      iconName: 'dashboard',
    ),
    AppRouteDefinition(
      route: bugList,
      label: 'Bug List',
      iconName: 'bug_report',
    ),
    AppRouteDefinition(
      route: reports,
      label: 'Reports',
      iconName: 'assessment',
    ),
    AppRouteDefinition(
      route: settings,
      label: 'Settings',
      iconName: 'settings',
    ),
  ];
}

class AppRouteDefinition {
  const AppRouteDefinition({
    required this.route,
    required this.label,
    required this.iconName,
  });

  final String route;
  final String label;
  final String iconName;
}
