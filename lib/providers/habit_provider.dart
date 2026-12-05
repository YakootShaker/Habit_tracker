import 'package:flutter/foundation.dart';

import '../db/database_helper.dart';
import '../models/habit.dart';

/// State management for habits (Provider + ChangeNotifier).
class HabitProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Habit> _habits = [];
  bool _loading = true;

  List<Habit> get habits => List.unmodifiable(_habits);
  bool get isLoading => _loading;
  int get doneCount => _habits.where((h) => h.isDoneToday).length;

  Future<void> load() async {
    _habits = await _db.getHabits();
    _loading = false;
    notifyListeners();
  }

  bool nameExists(String name, {int? exceptId}) {
    final n = name.trim().toLowerCase();
    return _habits.any((h) => h.id != exceptId && h.name.trim().toLowerCase() == n);
  }

  Future<void> add(Habit habit) async {
    await _db.insert(habit);
    await load();
  }

  Future<void> update(Habit habit) async {
    await _db.update(habit);
    await load();
  }

  /// Removes from the list first so a swiped-away tile disappears immediately.
  Future<void> delete(int id) async {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
    await _db.delete(id);
  }

  Future<void> toggleDone(Habit habit) async {
    final updated = habit.isDoneToday
        ? habit.copyWith(clearDone: true)
        : habit.copyWith(lastDoneDate: todayKey());
    final i = _habits.indexWhere((h) => h.id == habit.id);
    if (i != -1) {
      _habits[i] = updated;
      notifyListeners();
    }
    await _db.update(updated);
  }

  Future<void> resetToday() async {
    await _db.clearAllDone();
    await load();
  }
}
