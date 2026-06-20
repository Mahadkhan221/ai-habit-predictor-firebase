import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/habit.dart';
import '../../providers/insights_provider.dart';

class InsightsScreen extends ConsumerWidget {
  final Habit habit;
  const InsightsScreen({super.key, required this.habit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insight = ref.watch(insightsProvider(habit.id));

    return Scaffold(
      appBar: AppBar(title: Text('Insights: ${habit.name}')),
      body: insight == null
          ? const _NoData()
          : _InsightBody(insight: insight, habit: habit),
    );
  }
}

class _InsightBody extends StatelessWidget {
  final HabitInsight insight;
  final Habit habit;
  const _InsightBody({required this.insight, required this.habit});

  @override
  Widget build(BuildContext context) {
    final Color riskColor = switch (insight.riskLevel) {
      'high' => Colors.red,
      'medium' => Colors.orange,
      _ => Colors.green,
    };

    final pct =
        (insight.failureProbability * 100).toStringAsFixed(1);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Risk card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                const Text('Predicted Failure Risk Tomorrow',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 16),
                Text('$pct%',
                    style: TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        color: riskColor)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                      color: riskColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20)),
                  child: Text(
                      '${insight.riskLevel.toUpperCase()} RISK',
                      style: TextStyle(
                          color: riskColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13)),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 16),

          // Stats row
          Row(children: [
            Expanded(
                child: _StatCard(
                    label: 'Last 7 Days',
                    value: '${insight.completedLast7}/7')),
            const SizedBox(width: 12),
            Expanded(
                child: _StatCard(
                    label: 'Last 30 Days',
                    value: '${insight.completedLast30}/30')),
          ]),
          const SizedBox(height: 16),

          // Streak info
          Row(children: [
            Expanded(
                child: _StatCard(
                    label: 'Current Streak',
                    value: '${habit.currentStreak} 🔥')),
            const SizedBox(width: 12),
            Expanded(
                child: _StatCard(
                    label: 'Best Streak',
                    value: '${habit.longestStreak}')),
          ]),
          const SizedBox(height: 20),

          // Explanation
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text('AI Recommendation',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
                const SizedBox(height: 10),
                Text(insight.explanation,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 15,
                        height: 1.5)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22)),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.5), fontSize: 12)),
        ]),
      ),
    );
  }
}

class _NoData extends StatelessWidget {
  const _NoData();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.analytics_outlined,
              size: 64, color: Colors.white.withOpacity(0.2)),
          const SizedBox(height: 16),
          const Text('Not enough data yet',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18)),
          const SizedBox(height: 8),
          Text('Log this habit for a few days to see insights',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.5))),
        ]),
      ),
    );
  }
}
