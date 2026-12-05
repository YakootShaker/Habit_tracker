import 'package:flutter/material.dart';

String _two(int n) => n.toString().padLeft(2, '0');

/// 'yyyy-MM-dd' key for a day. Used to decide whether a habit is done "today".
String todayKey([DateTime? now]) {
  final d = now ?? DateTime.now();
  return '${d.year}-${_two(d.month)}-${_two(d.day)}';
}

class Habit {
  static const frequencies = ['Daily', 'Weekdays', 'Weekends'];

  final int? id;
  final String name;
  final String description;

  /// 'HH:mm' (24h) or '' when no reminder time is set.
  final String time;
  final String frequency;

  /// Index into AppTheme.habitColors.
  final int color;

  /// Day the habit was last marked done ('yyyy-MM-dd'), or null.
  /// Because it is a date, "Done" resets automatically every new day.
  final String? lastDoneDate;

  const Habit({
    this.id,
    required this.name,
    this.description = '',
    this.time = '',
    this.frequency = 'Daily',
    this.color = 0,
    this.lastDoneDate,
  });

  bool get isDoneToday => lastDoneDate == todayKey();

  TimeOfDay? get timeOfDay {
    if (time.isEmpty) return null;
    final parts = time.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  static String encodeTime(TimeOfDay t) => '${_two(t.hour)}:${_two(t.minute)}';

  Habit copyWith({
    String? name,
    String? description,
    String? time,
    String? frequency,
    int? color,
    String? lastDoneDate,
    bool clearDone = false,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      time: time ?? this.time,
      frequency: frequency ?? this.frequency,
      color: color ?? this.color,
      lastDoneDate: clearDone ? null : (lastDoneDate ?? this.lastDoneDate),
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'time': time,
        'frequency': frequency,
        'color': color,
        'last_done_date': lastDoneDate,
      };

  factory Habit.fromMap(Map<String, Object?> m) => Habit(
        id: m['id'] as int?,
        name: m['name'] as String,
        description: (m['description'] as String?) ?? '',
        time: (m['time'] as String?) ?? '',
        frequency: (m['frequency'] as String?) ?? 'Daily',
        color: (m['color'] as int?) ?? 0,
        lastDoneDate: m['last_done_date'] as String?,
      );
}
