import 'package:flutter/material.dart';

import '../screens/settings_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/bug_list_screen.dart';
import '../screens/reports_screen.dart';
import '../utils/app_routes.dart';
import '../utils/constants.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  bool _isDesktop(BuildContext context) {
    return MediaQuery.sizeOf(context).width >=
        AppConstants.desktopBreakpoint;
  }

  List<AppRouteDefinition> _routesForLayout(bool isDesktop) {
    return isDesktop
        ? AppRoutes.desktopRoutes
        : AppRoutes.mobileRoutes;
  }

  IconData _iconForRoute(String iconName) {
    switch (iconName) {
      case 'dashboard':
        return Icons.dashboard_outlined;

      case 'bug_report':
        return Icons.bug_report_outlined;

      case 'add_circle_outline':
        return Icons.add_circle_outline;

      case 'assessment':
        return Icons.assessment_outlined;

      case 'settings':
        return Icons.settings_outlined;

      default:
        return Icons.circle_outlined;
    }
  }

  Widget _buildBody(AppRouteDefinition route) {
  switch (route.route) {
    case AppRoutes.dashboard:
      return const DashboardScreen();

    case AppRoutes.bugList:
      return const BugListScreen();

    case AppRoutes.reports:
      return const ReportsScreen();

    case AppRoutes.settings:
      return const SettingsScreen();

    default:
      return const BugListScreen();
  }
}

  @override
  Widget build(BuildContext context) {
    final isDesktop = _isDesktop(context);
    final routes = _routesForLayout(isDesktop);

    final safeIndex = _selectedIndex.clamp(
      0,
      routes.length - 1,
    );

    final selectedRoute = routes[safeIndex];

    if (isDesktop) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(AppConstants.appName),
        ),
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: safeIndex,
              extended:
                  MediaQuery.sizeOf(context).width >= 1200,
              onDestinationSelected: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              destinations: [
                for (final route in routes)
                  NavigationRailDestination(
                    icon: Icon(
                      _iconForRoute(route.iconName),
                    ),
                    label: Text(route.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: _buildBody(selectedRoute),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
      ),
      body: _buildBody(selectedRoute),
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: [
          for (final route in routes)
            NavigationDestination(
              icon: Icon(
                _iconForRoute(route.iconName),
              ),
              label: route.label,
            ),
        ],
      ),
    );
  }
}