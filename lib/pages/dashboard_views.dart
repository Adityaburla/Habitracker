import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../models/goal.dart';

const _ink = Color(0xFF111827), _grey = Color(0xFF6B7280);
const _green = Color(0xFF3D7456), _mint = Color(0xFF89CBA8);

class HomeView extends StatelessWidget {
  const HomeView({
    super.key,
    required this.name,
    required this.greeting,
    required this.habits,
    required this.goals,
    required this.streak,
    required this.doneToday,
    required this.totalHabits,
    required this.weeklyPercent,
    required this.onHabits,
    required this.onProgress,
    required this.onGoals,
    required this.onToggle,
    required this.onHabitAction,
    required this.onEditGoal,
    required this.onChartDay,
  });

  final String name, greeting;
  final List<Habit> habits;
  final List<Goal> goals;
  final int streak, doneToday, totalHabits, weeklyPercent;
  final VoidCallback onHabits, onProgress, onGoals;
  final ValueChanged<Habit> onToggle;
  final void Function(Habit, String) onHabitAction;
  final ValueChanged<Goal> onEditGoal;
  final void Function(DateTime, double) onChartDay;

  @override
  Widget build(BuildContext context) => ListView(
    primary: false,
    padding: const EdgeInsets.all(18),
    children: [
      Text(
        '$greeting, $name',
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: _ink,
        ),
      ),
      Text(
        '$doneToday of $totalHabits habits done today',
        style: const TextStyle(color: _grey),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(child: _stat('$doneToday/$totalHabits', 'Habits', onHabits)),
          const SizedBox(width: 12),
          Expanded(child: _stat('$streak d', 'Streak', onProgress)),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(child: _stat('$weeklyPercent%', 'Weekly', onProgress)),
          const SizedBox(width: 12),
          Expanded(child: _stat('${goals.length}', 'Goals', onGoals)),
        ],
      ),
      const SizedBox(height: 18),
      _panel(
        "Today's Habits",
        Column(children: [for (final h in habits.take(4)) _habit(h)]),
        action: habits.length > 4
            ? TextButton(onPressed: onHabits, child: const Text('View all'))
            : null,
      ),
      const SizedBox(height: 16),
      _panel('Weekly Progress', _chart(habits, onChartDay)),
      const SizedBox(height: 16),
      _panel('Study Program', _goals(goals, onEditGoal)),
    ],
  );

  Widget _stat(String value, String label, VoidCallback onTap) => Card(
    color: _mint,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(label),
          ],
        ),
      ),
    ),
  );

  Widget _habit(Habit h) => ListTile(
    dense: true,
    contentPadding: EdgeInsets.zero,
    leading: Icon(
      h.isDone ? Icons.check_circle : Icons.circle_outlined,
      color: _green,
    ),
    title: Text(h.name),
    subtitle: Text('${h.time} · Daily'),
    onTap: () => onToggle(h),
    trailing: PopupMenuButton<String>(
      onSelected: (v) => onHabitAction(h, v),
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'edit', child: Text('Edit')),
        PopupMenuItem(value: 'skip', child: Text('Skip today')),
        PopupMenuItem(value: 'delete', child: Text('Delete')),
      ],
    ),
  );
}

class ProgressView extends StatelessWidget {
  const ProgressView({
    super.key,
    required this.habits,
    required this.goals,
    required this.streak,
    required this.doneToday,
    required this.onChartDay,
    required this.onEditGoal,
  });
  final List<Habit> habits;
  final List<Goal> goals;
  final int streak, doneToday;
  final void Function(DateTime, double) onChartDay;
  final ValueChanged<Goal> onEditGoal;

  @override
  Widget build(BuildContext context) => ListView(
    primary: false,
    padding: const EdgeInsets.all(18),
    children: [
      const Text(
        'Progress',
        style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
      ),
      Text('$doneToday habits completed today · $streak day streak'),
      const SizedBox(height: 16),
      _panel('Weekly Progress', _chart(habits, onChartDay)),
      const SizedBox(height: 16),
      _panel('Study Goals', _goals(goals, onEditGoal)),
    ],
  );
}

class CalendarView extends StatelessWidget {
  const CalendarView({
    super.key,
    required this.date,
    required this.habits,
    required this.onDate,
    required this.onToggle,
  });
  final DateTime date;
  final List<Habit> habits;
  final ValueChanged<DateTime> onDate;
  final void Function(Habit, bool) onToggle;

  @override
  Widget build(BuildContext context) => ListView(
    primary: false,
    padding: const EdgeInsets.all(14),
    children: [
      const Text(
        'Calendar',
        style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
      ),
      CalendarDatePicker(
        initialDate: date,
        firstDate: DateTime(2020),
        lastDate: DateTime(2100),
        onDateChanged: onDate,
      ),
      _panel(
        '${date.month}/${date.day} Habits',
        Column(
          children: [
            for (final h in habits)
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(h.name),
                value: h.completed.contains(dayKey(date)),
                onChanged: (v) => onToggle(h, v ?? false),
              ),
          ],
        ),
      ),
    ],
  );
}

class ProfileView extends StatelessWidget {
  const ProfileView({
    super.key,
    required this.name,
    required this.habits,
    required this.doneToday,
    required this.onEdit,
  });
  final String name;
  final List<Habit> habits;
  final int doneToday;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => ListView(
    primary: false,
    padding: const EdgeInsets.all(18),
    children: [
      const Text(
        'Profile',
        style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
      ),
      _panel(
        'Account',
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Signed in as $name'),
            TextButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit),
              label: const Text('Edit name'),
            ),
          ],
        ),
      ),
      _panel(
        'Your habits',
        Text('${habits.length} habits · $doneToday completed today'),
      ),
    ],
  );
}

Widget _panel(String title, Widget child, {Widget? action}) => Material(
  color: Colors.white,
  borderRadius: BorderRadius.circular(18),
  child: Padding(
    padding: const EdgeInsets.all(18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (action != null) action,
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    ),
  ),
);

Widget _goals(List<Goal> goals, ValueChanged<Goal> onEdit) => Column(
  children: [
    for (final g in goals.take(3))
      ListTile(
        dense: true,
        title: Text(g.name),
        trailing: Text('${(g.progress * 100).round()}%'),
        onTap: () => onEdit(g),
      ),
  ],
);

Widget _chart(List<Habit> habits, void Function(DateTime, double) onTap) {
  final today = DateTime.now();
  final monday = DateTime(
    today.year,
    today.month,
    today.day - today.weekday + 1,
  );
  final total = habits.length < 6 ? 6 : habits.length;
  return SizedBox(
    height: 120,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(7, (i) {
        final date = monday.add(Duration(days: i));
        final count = habits
            .where((h) => h.completed.contains(dayKey(date)))
            .length;
        final value = count / total;
        return InkWell(
          onTap: () => onTap(date, value),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                width: 28,
                height: 85 * value,
                decoration: BoxDecoration(
                  color: _mint,
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              Text(['M', 'T', 'W', 'T', 'F', 'S', 'S'][i]),
            ],
          ),
        );
      }),
    ),
  );
}
