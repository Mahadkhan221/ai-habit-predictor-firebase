// ─────────────────────────────────────────────────────────────────────────────
//  screens/dashboard/dashboard_screen.dart
//
//  Main screen after login. Shows all habits in a card list.
//  Real-time: Firestore stream updates the list automatically.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/habits_provider.dart';
import '../../models/habit.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('My Habits',
              style:
                  TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          if (user?.displayName != null)
            Text('Hi, ${user!.displayName}!',
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.6))),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Sign out',
            onPressed: () =>
                ref.read(authNotifierProvider.notifier).signOut(),
          )
        ],
      ),
      body: habitsAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => _ErrorState(message: e.toString()),
        data: (habits) => habits.isEmpty
            ? const _EmptyState()
            : _HabitList(habits: habits),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add-habit'),
        icon: const Icon(Icons.add),
        label: const Text('New Habit'),
        backgroundColor: const Color(0xFF7C4DFF),
      ),
    );
  }
}

// ── Habit list ────────────────────────────────────────────────────────────────

class _HabitList extends ConsumerWidget {
  final List<Habit> habits;
  const _HabitList({required this.habits});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: habits.length,
      itemBuilder: (context, i) => _HabitCard(habit: habits[i]),
    );
  }
}

class _HabitCard extends ConsumerWidget {
  final Habit habit;
  const _HabitCard({required this.habit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: ValueKey(habit.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade900,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Habit'),
            content:
                Text('Delete "${habit.name}"? This cannot be undone.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel')),
              TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Delete',
                      style: TextStyle(color: Colors.red))),
            ],
          ),
        );
      },
      onDismissed: (_) {
        ref
            .read(habitsActionProvider.notifier)
            .deleteHabit(habit.id);
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push('/log/${habit.id}', extra: habit),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Streak badge
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFF7C4DFF), Color(0xFF448AFF)]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${habit.currentStreak}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18)),
                          const Text('🔥',
                              style: TextStyle(fontSize: 10)),
                        ]),
                  ),
                ),
                const SizedBox(width: 14),
                // Name + meta
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(habit.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(
                          '${habit.totalCompletions} completions · ${habit.targetDays}x/week target',
                          style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.5))),
                    ],
                  ),
                ),
                // Actions
                Column(children: [
                  IconButton(
                    icon: const Icon(Icons.analytics_outlined,
                        color: Color(0xFF448AFF), size: 22),
                    tooltip: 'Insights',
                    onPressed: () =>
                        context.push('/insights/${habit.id}', extra: habit),
                  ),
                  IconButton(
                    icon: const Icon(Icons.check_circle_outline,
                        color: Color(0xFF4CAF50), size: 22),
                    tooltip: 'Log today',
                    onPressed: () =>
                        context.push('/log/${habit.id}', extra: habit),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Empty / error states ──────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.track_changes,
              size: 72, color: Colors.white.withOpacity(0.2)),
          const SizedBox(height: 16),
          const Text('No habits yet',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
          const SizedBox(height: 8),
          Text('Tap + to add your first habit',
              style: TextStyle(
                  color: Colors.white.withOpacity(0.5))),
        ]),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  const _ErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.wifi_off, size: 56, color: Colors.orange),
          const SizedBox(height: 16),
          const Text('Could not load habits',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
          const SizedBox(height: 8),
          Text(message,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.5), fontSize: 13)),
        ]),
      ),
    );
  }
}
