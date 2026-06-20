class HabitLog {
  final String id;
  final String habitId;
  final String date;
  final bool completed;
  final String? notes;
  final DateTime createdAt;

  const HabitLog({
    required this.id,
    required this.habitId,
    required this.date,
    required this.completed,
    this.notes,
    required this.createdAt,
  });

  factory HabitLog.fromFirestore(Map<String, dynamic> data, String id) {
    return HabitLog(
      id: id,
      habitId: data['habitId'] as String? ?? '',
      date: data['date'] as String? ?? '',
      completed: data['completed'] as bool? ?? false,
      notes: data['notes'] as String?,
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'habitId': habitId,
        'date': date,
        'completed': completed,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
      };
}
