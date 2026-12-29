import 'dart:async';

import 'package:flutter/material.dart';

import '../models/goal.dart';
import '../models/habit.dart';

const _mint = Color(0xFF89CBA8), _green = Color(0xFF3D7456);

class HabitPage extends StatefulWidget {
  const HabitPage({
    super.key,
    required this.habits,
    required this.goals,
    required this.streak,
    required this.onAddHabit,
    required this.onAddGoal,
    required this.onEditGoal,
    required this.onToggleHabit,
    required this.onShowGoals,
    required this.onShowAllHabits,
  });

  final List<Habit> habits;
  final List<Goal> goals;
  final int streak;
  final VoidCallback onAddHabit, onAddGoal, onShowGoals, onShowAllHabits;
  final ValueChanged<Goal> onEditGoal;
  final ValueChanged<Habit> onToggleHabit;

  @override
  State<HabitPage> createState() => _HabitPageState();
}

class _HabitPageState extends State<HabitPage> {
  String mode = 'Tasks';
  Timer? timer;
  int seconds = 1500;
  bool running = false;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    primary: false,
    padding: const EdgeInsets.all(18),
    children: [
      Row(
        children: [
          const Expanded(
            child: Text(
              'My Habits',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
          ),
          FilledButton.icon(
            onPressed: widget.onAddHabit,
            icon: const Icon(Icons.add),
            label: const Text('Add Habits'),
          ),
        ],
      ),
      const Text('Build routines that stick'),
      Wrap(
        spacing: 8,
        children: ['Tasks', 'Goal', 'Focus']
            .map(
              (m) => ChoiceChip(
                label: Text(m),
                selected: mode == m,
                showCheckmark: false,
                onSelected: (_) => setState(() => mode = m),
              ),
            )
            .toList(),
      ),
      if (mode == 'Tasks') _tasks(),
      if (mode == 'Goal') _goals(),
      if (mode == 'Focus') _focus(),
    ],
  );

  Widget _tasks() {
    final groups = [
      (
        "Today's Habits",
        'Due Today',
        widget.habits.where((h) => !h.isDone).toList(),
      ),
      ('Active Habits', 'Active', widget.habits),
      (
        'Completed Habits',
        'Completed',
        widget.habits.where((h) => h.isDone).toList(),
      ),
      ('Habit Streaks', 'Best Streak', widget.habits),
    ];
    return Column(
      children: [for (var i = 0; i < groups.length; i++) _group(groups[i], i)],
    );
  }

  Widget _group((String, String, List<Habit>) data, int index) {
    final (title, badge, items) = data;
    final rate = items.isEmpty
        ? 0
        : (items.where((h) => h.isDone).length * 100 / items.length).round();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Material(
        color: _mint,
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
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  PopupMenuButton(
                    onSelected: (v) {
                      if (v == 'add') widget.onAddHabit();
                      if (v == 'view') widget.onShowAllHabits();
                      if (v == 'goals') widget.onShowGoals();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'add', child: Text('Add habit')),
                      PopupMenuItem(value: 'view', child: Text('All habits')),
                      PopupMenuItem(value: 'goals', child: Text('Goals')),
                    ],
                  ),
                ],
              ),
              Text(
                index == 0
                    ? 'Complete your daily routines.'
                    : 'Keep building your daily routine.',
              ),
              Row(
                children: [
                  Chip(label: Text(badge)),
                  const Spacer(),
                  _metric(
                    index == 3 ? '${widget.streak} d' : '${items.length}',
                    index == 3 ? 'Streak' : 'Habits',
                  ),
                  const SizedBox(width: 14),
                  _metric('$rate%', 'Rate'),
                ],
              ),
              for (final h in items.take(2))
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    h.isDone ? Icons.check_circle : Icons.circle_outlined,
                  ),
                  title: Text(
                    h.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(h.time),
                  onTap: () => widget.onToggleHabit(h),
                ),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: widget.onAddHabit,
                  icon: const Icon(Icons.check),
                  label: const Text('Add Task'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _green,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metric(String value, String label) => Column(
    children: [
      Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      Text(label, style: const TextStyle(fontSize: 10)),
    ],
  );

  Widget _goals() => Column(
    children: [
      Row(
        children: [
          const Expanded(child: Text('Your Goals')),
          TextButton(
            onPressed: widget.onAddGoal,
            child: const Text('+ Add goal'),
          ),
        ],
      ),
      for (final g in widget.goals)
        ListTile(
          title: Text(g.name),
          subtitle: LinearProgressIndicator(value: g.progress, color: _green),
          trailing: Text('${(g.progress * 100).round()}%'),
          onTap: () => widget.onEditGoal(g),
        ),
    ],
  );

  Widget _focus() => Column(
    children: [
      Text(
        '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}',
        style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
      ),
      FilledButton(
        onPressed: _toggle,
        child: Text(running ? 'Pause' : 'Start focus'),
      ),
      TextButton(onPressed: _reset, child: const Text('Reset timer')),
    ],
  );

  void _toggle() {
    if (running) {
      timer?.cancel();
      setState(() => running = false);
      return;
    }
    if (seconds == 0) seconds = 1500;
    setState(() => running = true);
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        if (seconds <= 1) {
          seconds = 0;
          running = false;
          t.cancel();
        } else {
          seconds--;
        }
      });
    });
  }

  void _reset() {
    timer?.cancel();
    setState(() {
      seconds = 1500;
      running = false;
    });
  }
}
