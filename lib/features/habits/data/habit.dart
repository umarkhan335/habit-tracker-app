import 'package:cloud_firestore/cloud_firestore.dart';

class HabitReminder {
  final bool enabled;
  final int hour;
  final int minute;

  const HabitReminder({
    required this.enabled,
    required this.hour,
    required this.minute,
  });

  String get displayTime =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  HabitReminder copyWith({bool? enabled, int? hour, int? minute}) {
    return HabitReminder(
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
    );
  }

  Map<String, dynamic> toMap() => {
        'enabled': enabled,
        'hour': hour,
        'minute': minute,
      };

  factory HabitReminder.fromMap(Map<String, dynamic> map) => HabitReminder(
        enabled: (map['enabled'] as bool?) ?? false,
        hour: (map['hour'] as int?) ?? 8,
        minute: (map['minute'] as int?) ?? 0,
      );

  static HabitReminder get defaultReminder =>
      const HabitReminder(enabled: false, hour: 8, minute: 0);
}

class Habit {
  final String id;
  final String title;
  final String description;
  final int colorValue;
  final String iconName;
  final List<String> completedDates;
  final HabitReminder reminder;
  final DateTime createdAt;

  const Habit({
    required this.id,
    required this.title,
    required this.description,
    required this.colorValue,
    required this.iconName,
    required this.completedDates,
    required this.reminder,
    required this.createdAt,
  });

  static String dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  bool isCompletedOn(DateTime date) => completedDates.contains(dateKey(date));

  int get totalCompletions => completedDates.length;

  int get currentStreak {
    if (completedDates.isEmpty) return 0;

    final today = DateTime.now();
    final todayKey = dateKey(today);
    final yesterdayKey = dateKey(today.subtract(const Duration(days: 1)));

    // Start counting from today if completed, otherwise from yesterday
    DateTime cursor;
    if (completedDates.contains(todayKey)) {
      cursor = today;
    } else if (completedDates.contains(yesterdayKey)) {
      cursor = today.subtract(const Duration(days: 1));
    } else {
      return 0;
    }

    int streak = 0;
    while (completedDates.contains(dateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get bestStreak {
    if (completedDates.isEmpty) return 0;

    final sorted = completedDates.toList()..sort();
    int best = 1;
    int current = 1;

    for (int i = 1; i < sorted.length; i++) {
      final prev = DateTime.parse(sorted[i - 1]);
      final curr = DateTime.parse(sorted[i]);
      final diff = curr.difference(prev).inDays;
      if (diff == 1) {
        current++;
        if (current > best) best = current;
      } else if (diff > 1) {
        current = 1;
      }
    }
    return best;
  }

  Habit copyWith({
    String? id,
    String? title,
    String? description,
    int? colorValue,
    String? iconName,
    List<String>? completedDates,
    HabitReminder? reminder,
    DateTime? createdAt,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      colorValue: colorValue ?? this.colorValue,
      iconName: iconName ?? this.iconName,
      completedDates: completedDates ?? this.completedDates,
      reminder: reminder ?? this.reminder,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'colorValue': colorValue,
        'iconName': iconName,
        'completedDates': completedDates,
        'reminder': reminder.toMap(),
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory Habit.fromMap(Map<String, dynamic> map) {
    DateTime createdAt;
    final raw = map['createdAt'];
    if (raw is Timestamp) {
      createdAt = raw.toDate();
    } else if (raw is DateTime) {
      createdAt = raw;
    } else {
      createdAt = DateTime.now();
    }

    return Habit(
      id: (map['id'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      colorValue: (map['colorValue'] as int?) ?? 0xFF7C3AED,
      iconName: (map['iconName'] as String?) ?? 'star',
      completedDates: List<String>.from(map['completedDates'] as List? ?? []),
      reminder: map['reminder'] != null
          ? HabitReminder.fromMap(Map<String, dynamic>.from(map['reminder'] as Map))
          : HabitReminder.defaultReminder,
      createdAt: createdAt,
    );
  }
}
