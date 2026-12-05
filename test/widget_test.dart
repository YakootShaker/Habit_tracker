import 'package:flutter_test/flutter_test.dart';
import 'package:smart_habit_tracker/models/habit.dart';
import 'package:smart_habit_tracker/models/quote.dart';

void main() {
  test('Habit toMap / fromMap round trip', () {
    const habit = Habit(
      id: 3,
      name: 'Read',
      description: 'Before bed',
      time: '21:30',
      frequency: 'Weekdays',
      color: 2,
      lastDoneDate: '2026-12-05',
    );
    final copy = Habit.fromMap(habit.toMap());
    expect(copy.id, 3);
    expect(copy.name, 'Read');
    expect(copy.time, '21:30');
    expect(copy.frequency, 'Weekdays');
    expect(copy.color, 2);
    expect(copy.lastDoneDate, '2026-12-05');
  });

  test('isDoneToday only for today', () {
    expect(Habit(name: 'A', lastDoneDate: todayKey()).isDoneToday, isTrue);
    expect(const Habit(name: 'A', lastDoneDate: '2000-01-01').isDoneToday, isFalse);
    expect(const Habit(name: 'A').isDoneToday, isFalse);
  });

  test('Quote.fromJson reads the ZenQuotes format', () {
    final q = Quote.fromJson({'q': 'Keep going.', 'a': 'Someone', 'h': '<blockquote/>'});
    expect(q.text, 'Keep going.');
    expect(q.author, 'Someone');
  });
}
