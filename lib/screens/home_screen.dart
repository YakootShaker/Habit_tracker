import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../providers/habit_provider.dart';
import '../providers/settings_provider.dart';
import '../theme.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_card.dart';
import '../widgets/quote_card.dart';
import 'habit_form_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  String _dateLabel() {
    final n = DateTime.now();
    return '${_days[n.weekday - 1]}, ${n.day} ${_months[n.month - 1]}';
  }

  void _openForm(BuildContext context, [Habit? habit]) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => HabitFormScreen(habit: habit)));
  }

  @override
  Widget build(BuildContext context) {
    final habitProvider = context.watch<HabitProvider>();
    final settings = context.watch<SettingsProvider>();
    final habits = habitProvider.habits;
    final sub = AppTheme.subText(context);

    // Everything above the habit rows scrolls together with the list.
    final headers = <Widget>[];
    if (settings.showQuote) headers.add(const QuoteCard());
    if (!habitProvider.isLoading) {
      if (habits.isEmpty) {
        headers.add(EmptyState(onAdd: () => _openForm(context)));
      } else {
        headers.add(ProgressCard(done: habitProvider.doneCount, total: habits.length));
        headers.add(Padding(
          padding: const EdgeInsets.fromLTRB(2, 6, 2, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Your habits', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              Text('${habits.length} ${habits.length == 1 ? 'habit' : 'habits'}',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: sub)),
            ],
          ),
        ));
      }
    }

    final greeting = settings.displayName.isEmpty
        ? _dateLabel()
        : 'Hi ${settings.displayName} · ${_dateLabel()}';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(greeting,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: sub)),
                        const SizedBox(height: 2),
                        const Text("Today's Habits",
                            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.card(context),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.border(context)),
                    ),
                    child: IconButton(
                      tooltip: 'Settings',
                      icon: const Icon(Icons.tune_rounded),
                      onPressed: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
                itemCount: headers.length + habits.length,
                itemBuilder: (context, i) {
                  if (i < headers.length) {
                    return Padding(padding: const EdgeInsets.only(bottom: 12), child: headers[i]);
                  }
                  final habit = habits[i - headers.length];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Dismissible(
                      key: ValueKey('habit_${habit.id}'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 22),
                        decoration: BoxDecoration(
                          color: AppTheme.red,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                      ),
                      confirmDismiss: (_) => confirmDeleteHabit(context, habit),
                      onDismissed: (_) => context.read<HabitProvider>().delete(habit.id!),
                      child: HabitTile(
                        habit: habit,
                        onToggle: () => context.read<HabitProvider>().toggleDone(habit),
                        onEdit: () => _openForm(context, habit),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: habits.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openForm(context),
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add habit', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
    );
  }
}
