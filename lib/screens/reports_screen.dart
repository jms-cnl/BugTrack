import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/bug_provider.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  Widget _metricCard(
    BuildContext context,
    String title,
    int value,
    IconData icon,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28),
            const SizedBox(height: 12),
            Text(
              value.toString(),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(title),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final metrics = context.watch<BugProvider>().metrics;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: ListView(
        children: [
          Text(
            'Reports',
            style: Theme.of(context).textTheme.headlineMedium,
          ),

          const SizedBox(height: 24),

          SizedBox(
            height: 320,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: PieChart(
                  PieChartData(
                    centerSpaceRadius: 50,
                    sectionsSpace: 2,
                    sections: [
                      PieChartSectionData(
                        value: metrics.openBugs.toDouble(),
                        title: 'Open\n${metrics.openBugs}',
                        radius: 90,
                      ),
                      PieChartSectionData(
                        value: metrics.inProgressBugs.toDouble(),
                        title:
                            'Progress\n${metrics.inProgressBugs}',
                        radius: 90,
                      ),
                      PieChartSectionData(
                        value: metrics.fixedBugs.toDouble(),
                        title: 'Fixed\n${metrics.fixedBugs}',
                        radius: 90,
                      ),
                      PieChartSectionData(
                        value: metrics.closedBugs.toDouble(),
                        title: 'Closed\n${metrics.closedBugs}',
                        radius: 90,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          GridView.count(
            shrinkWrap: true,
            physics:
                const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            childAspectRatio: 1.8,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _metricCard(
                context,
                'Total Bugs',
                metrics.totalBugs,
                Icons.bug_report,
              ),
              _metricCard(
                context,
                'Open',
                metrics.openBugs,
                Icons.error_outline,
              ),
              _metricCard(
                context,
                'In Progress',
                metrics.inProgressBugs,
                Icons.pending_actions,
              ),
              _metricCard(
                context,
                'Fixed',
                metrics.fixedBugs,
                Icons.check_circle,
              ),
              _metricCard(
                context,
                'Closed',
                metrics.closedBugs,
                Icons.task_alt,
              ),
              _metricCard(
                context,
                'Critical',
                metrics.criticalBugs,
                Icons.warning,
              ),
            ],
          ),
        ],
      ),
    );
  }
}