import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/habit.dart';
import '../../providers/logs_provider.dart';
import '../../widgets/error_snack.dart';

class DailyLogScreen extends ConsumerStatefulWidget {
  final Habit habit;
  const DailyLogScreen({super.key, required this.habit});

  @override
  ConsumerState<DailyLogScreen> createState() => _DailyLogScreenState();
}

class _DailyLogScreenState extends ConsumerState<DailyLogScreen> {
  DateTime _selectedDate = DateTime.now();
  bool _logging = false;

  Future<void> _log(bool completed) async {
    setState(() => _logging = true);
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    try {
      await ref.read(logActionProvider(widget.habit.id)).log(
            date: dateStr,
            completed: completed,
          );
      if (mounted) {
        showSuccessSnack(context,
            '${completed ? "✅ Completed" : "❌ Missed"} logged for $dateStr');
      }
    } catch (e) {
      if (mounted) showErrorSnack(context, e.toString());
    } finally {
      if (mounted) setState(() => _logging = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(logsProvider(widget.habit.id));
    final dateStr = DateFormat('MMM d, yyyy').format(_selectedDate);

    return Scaffold(
      appBar: AppBar(title: Text(widget.habit.name)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Date selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const Text('Logging for',
                          style: TextStyle(
                              color: Colors.white54, fontSize: 12)),
                      Text(dateStr,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18)),
                    ]),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today_outlined,
                          size: 16),
                      label: const Text('Change'),
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime.now()
                              .subtract(const Duration(days: 30)),
                          lastDate: DateTime.now(),
                        );
                        if (d != null)
                          setState(() => _selectedDate = d);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Log buttons
            Row(children: [
              Expanded(
                child: _LogButton(
                  label: 'Completed ✅',
                  color: const Color(0xFF2E7D32),
                  loading: _logging,
                  onTap: () => _log(true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _LogButton(
                  label: 'Missed ❌',
                  color: const Color(0xFFC62828),
                  loading: _logging,
                  onTap: () => _log(false),
                ),
              ),
            ]),
            const SizedBox(height: 24),

            // Streak stats
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _Stat(
                        label: 'Current Streak',
                        value: '${widget.habit.currentStreak} 🔥'),
                    _Stat(
                        label: 'Best Streak',
                        value: '${widget.habit.longestStreak}'),
                    _Stat(
                        label: 'Total Done',
                        value: '${widget.habit.totalCompletions}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            const Text('Recent Logs',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
            const SizedBox(height: 8),

            Expanded(
              child: logsAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error: $e',
                    style: const TextStyle(color: Colors.red)),
                data: (logs) => logs.isEmpty
                    ? Center(
                        child: Text('No logs yet',
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.4))))
                    : ListView.separated(
                        itemCount: logs.length,
                        separatorBuilder: (_, __) =>
                            Divider(color: Colors.white.withOpacity(0.08)),
                        itemBuilder: (_, i) {
                          final log = logs[i];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(log.date,
                                style: const TextStyle(
                                    color: Colors.white)),
                            trailing: Icon(
                              log.completed
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              color: log.completed
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogButton extends StatelessWidget {
  final String label;
  final Color color;
  final bool loading;
  final VoidCallback onTap;
  const _LogButton(
      {required this.label,
      required this.color,
      required this.loading,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: color),
        onPressed: loading ? null : onTap,
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
            : Text(label,
                style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text(value,
          style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20)),
      const SizedBox(height: 4),
      Text(label,
          style: TextStyle(
              color: Colors.white.withOpacity(0.5), fontSize: 11)),
    ]);
  }
}
