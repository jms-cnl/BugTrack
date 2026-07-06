import 'bug_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/bug_provider.dart';
import '../utils/constants.dart';
import '../widgets/dashboard_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BugProvider>();

    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final metrics = provider.metrics;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard',
            style: Theme.of(context).textTheme.headlineMedium,
          ),

          const SizedBox(height: AppSpacing.lg),

          LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth > 900;

              return GridView.count(
                crossAxisCount: isDesktop ? 3 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 2.4,
                children: [
                  DashboardCard(
                    title: 'Total Bugs',
                    count: metrics.totalBugs,
                    icon: Icons.bug_report,
                  ),
                  DashboardCard(
                    title: 'Open',
                    count: metrics.openBugs,
                    icon: Icons.error_outline,
                  ),
                  DashboardCard(
                    title: 'In Progress',
                    count: metrics.inProgressBugs,
                    icon: Icons.pending_actions,
                  ),
                  DashboardCard(
                    title: 'Fixed',
                    count: metrics.fixedBugs,
                    icon: Icons.check_circle_outline,
                  ),
                  DashboardCard(
                    title: 'Closed',
                    count: metrics.closedBugs,
                    icon: Icons.task_alt,
                  ),
                  DashboardCard(
                    title: 'Critical',
                    count: metrics.criticalBugs,
                    icon: Icons.warning_amber,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: AppSpacing.xl),

          Text(
            'Recent Bugs',
            style: Theme.of(context).textTheme.titleLarge,
          ),

          const SizedBox(height: AppSpacing.md),

          if (!provider.hasBugs)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No bug reports available.',
                ),
              ),
            ),

          if (provider.hasBugs)
            ...provider.bugs.take(5).map(
              (bug) => Card(
  child: ListTile(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BugDetailsScreen(
            bug: bug,
          ),
        ),
      );
    },
    title: Text(bug.title),
    subtitle: Text(
      '${bug.bugId} • ${bug.status}',
    ),
  ),
),
            ),
        ],
      ),
    );
  }
}