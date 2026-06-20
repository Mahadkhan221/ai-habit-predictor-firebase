class Habit {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final int targetDays;
  final int currentStreak;
  final int longestStreak;
  final int totalCompletions;
  final DateTime createdAt;

  const Habit({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.targetDays,
    required this.currentStreak,
    required this.longestStreak,
    required this.totalCompletions,
    required this.createdAt,
  });

  factory Habit.fromFirestore(Map<String, dynamic> data, String id) {
    return Habit(
      id: id,
      userId: data['userId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      description: data['description'] as String?,
      targetDays: (data['targetDays'] as num?)?.toInt() ?? 7,
      currentStreak: (data['currentStreak'] as num?)?.toInt() ?? 0,
      longestStreak: (data['longestStreak'] as num?)?.toInt() ?? 0,
      totalCompletions: (data['totalCompletions'] as num?)?.toInt() ?? 0,
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'userId': userId,
        'name': name,
        'description': description,
        'targetDays': targetDays,
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'totalCompletions': totalCompletions,
        'createdAt': createdAt.toIso8601String(),
      };

  Habit copyWith({
    int? currentStreak,
    int? longestStreak,
    int? totalCompletions,
    String? name,
    String? description,
    int? targetDays,
  }) {
    return Habit(
      id: id,
      userId: userId,
      name: name ?? this.name,
      description: description ?? this.description,
      targetDays: targetDays ?? this.targetDays,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      totalCompletions: totalCompletions ?? this.totalCompletions,
      createdAt: createdAt,
    );
  }
}
