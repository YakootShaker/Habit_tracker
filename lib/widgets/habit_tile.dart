import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';

/// One row of the habit ListView. Tap the row to toggle Done / Not done.
class HabitTile extends StatelessWidget {
  final Habit habit;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  const HabitTile({super.key, required this.habit, required this.onToggle, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final done = habit.isDoneToday;
    final sub = AppTheme.subText(context);
    final accent = AppTheme.habitColors[habit.color.clamp(0, AppTheme.habitColors.length - 1)];
    final t = habit.timeOfDay;
    final subtitle = '${habit.frequency}${t == null ? '' : ' · ${t.format(context)}'}';

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border(context)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? accent : Colors.transparent,
                    border: Border.all(color: done ? accent : sub.withAlpha(120), width: 2),
                  ),
                  child: done
                      ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: done ? sub : null,
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: sub)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: done ? AppTheme.green.withAlpha(36) : AppTheme.mutedFill(context),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    done ? 'Done' : 'Not done',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: done ? AppTheme.green : sub,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  tooltip: 'Edit habit',
                  icon: Icon(Icons.edit_outlined, size: 18, color: sub),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
