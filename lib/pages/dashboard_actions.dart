import 'package:flutter/material.dart';

import '../models/goal.dart';
import '../models/habit.dart';

class DashboardActions {
  static Future<bool> confirmDelete(BuildContext context, Habit habit) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete habit?'),
          content: Text('Delete ${habit.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      ) ??
      false;

  static Future<List<String>?> editHabit(
    BuildContext context, [
    Habit? habit,
  ]) async {
    final name = TextEditingController(text: habit?.name ?? '');
    final time = TextEditingController(text: habit?.time ?? '09:00');
    final form = GlobalKey<FormState>();
    final result = await showDialog<List<String>>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(habit == null ? 'Add habit' : 'Edit habit'),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Habit name'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter a name' : null,
              ),
              TextFormField(
                controller: time,
                decoration: const InputDecoration(labelText: 'Time (HH:MM)'),
                validator: (v) =>
                    v != null &&
                        RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(v.trim())
                    ? null
                    : 'Use 24-hour time, such as 06:00',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(context, [name.text.trim(), time.text.trim()]);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    name.dispose();
    time.dispose();
    return result;
  }

  static Future<double?> editGoal(BuildContext context, Goal goal) async {
    var progress = goal.progress;
    return showDialog<double>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text(goal.name),
          content: Slider(
            value: progress,
            onChanged: (v) => update(() => progress = v),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, progress),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<String?> addGoal(BuildContext context) async {
    final controller = TextEditingController();
    final form = GlobalKey<FormState>();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add a goal'),
        content: Form(
          key: form,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Goal name'),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Enter a goal name' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(context, controller.text.trim());
              }
            },
            child: const Text('Add goal'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  static Future<String?> editName(BuildContext context, String current) async {
    final controller = TextEditingController(text: current);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit your name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(context, controller.text.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    return value;
  }

  static void goals(
    BuildContext context,
    List<Goal> goals,
    ValueChanged<Goal> edit,
  ) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('Study goals'),
          ),
          for (final goal in goals)
            ListTile(
              title: Text(goal.name),
              trailing: Text('${(goal.progress * 100).round()}%'),
              onTap: () {
                Navigator.pop(context);
                edit(goal);
              },
            ),
        ],
      ),
    ),
  );

  static void chartDay(
    BuildContext context,
    DateTime date,
    double value,
    List<Habit> habits,
  ) {
    final names = habits
        .where((h) => h.completed.contains(dayKey(date)))
        .map((h) => h.name)
        .join('\n');
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${date.month}/${date.day} · ${(value * 100).round()}%',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(names.isEmpty ? 'No completed habits.' : names),
          ],
        ),
      ),
    );
  }

  static void notifications(BuildContext context, List<Habit> habits) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Reminders'),
              ),
              for (final h in habits.where((h) => !h.isDone).take(4))
                ListTile(
                  leading: const Icon(Icons.notifications_none),
                  title: Text(h.name),
                  subtitle: Text('Scheduled at ${h.time}'),
                ),
            ],
          ),
        ),
      );

  static void allHabits(
    BuildContext context,
    List<Habit> habits,
    ValueChanged<Habit> toggle,
  ) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        shrinkWrap: true,
        children: [
          for (final h in habits)
            CheckboxListTile(
              title: Text(h.name),
              subtitle: Text(h.time),
              value: h.isDone,
              onChanged: (_) => toggle(h),
            ),
        ],
      ),
    ),
  );
}
