import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'database/sqlite_service.dart';
import 'providers/bug_provider.dart';
import 'providers/theme_provider.dart';
import 'services/export_service.dart';
import 'theme/app_theme.dart';
import 'utils/app_routes.dart';
import 'widgets/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final sqliteService = SqliteService();
  await sqliteService.initialize();

  final themeProvider = ThemeProvider();
  await themeProvider.initialize();

  final bugProvider = BugProvider(sqliteService: sqliteService);
  await bugProvider.initialize();

  runApp(
    BugTrackProApp(
      sqliteService: sqliteService,
      themeProvider: themeProvider,
      bugProvider: bugProvider,
    ),
  );
}

class BugTrackProApp extends StatelessWidget {
  const BugTrackProApp({
    super.key,
    required this.sqliteService,
    required this.themeProvider,
    required this.bugProvider,
  });

  final SqliteService sqliteService;
  final ThemeProvider themeProvider;
  final BugProvider bugProvider;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<BugProvider>.value(value: bugProvider),
        Provider<SqliteService>.value(value: sqliteService),
        Provider<ExportService>(
          create: (context) => ExportService(
            sqliteService: context.read<SqliteService>(),
          ),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) {
          return MaterialApp(
            title: 'BugTrack Pro',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: theme.themeMode,
            initialRoute: AppRoutes.initialRoute,
            onGenerateRoute: _onGenerateRoute,
          );
        },
      ),
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => const AppShell(),
    );
  }
}
