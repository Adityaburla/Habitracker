import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../italic_text_theme.dart';

const cream = Color(0xFFEAECD9);
const mint = Color(0xFF89CBA8);
const green = Color(0xFF3D7456);
const ink = Color(0xFF111827);
const grey = Color(0xFF6B7280);
const track = Color(0xFF9CA3AF);

class Habit {
  Habit(this.name, this.time, {Set<String>? completed})
    : completed = completed ?? {};

  String name;
  String time;
  final Set<String> completed;
  bool get isDone => completed.contains(dayKey(DateTime.now()));

  Map<String, Object?> toJson() => {
    'name': name,
    'time': time,
    'completed': completed.toList(),
  };

  factory Habit.fromJson(Map<String, dynamic> data) => Habit(
    data['name'] as String? ?? 'Habit',
    data['time'] as String? ?? '09:00',
    completed: (data['completed'] as List<dynamic>? ?? const [])
        .cast<String>()
        .toSet(),
  );
}

class Goal {
  Goal(this.name, this.progress);
  String name;
  double progress;

  Map<String, Object?> toJson() => {'name': name, 'progress': progress};
}

String dayKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, this.initialName = 'Adi'});

  final String initialName;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  static const storageKey = 'simple_habit_dashboard_v1';
  final scaffoldKey = GlobalKey<ScaffoldState>();
  List<Habit> habits = [];
  List<Goal> goals = [];
  late String name = widget.initialName;
  int tab = 0;
  bool loading = true;

  int get doneToday => habits.where((habit) => habit.isDone).length;
  int get totalHabits => habits.length < 6 ? 6 : habits.length;

  int get streak {
    var count = 0;
    final start = habits.any((habit) => habit.isDone) ? 0 : 1;
    for (var i = start; i < start + 3650; i++) {
      final key = dayKey(DateTime.now().subtract(Duration(days: i)));
      if (!habits.any((habit) => habit.completed.contains(key))) break;
      count++;
    }
    return count;
  }

  int get weeklyPercent {
    var count = 0;
    for (var i = 0; i < 7; i++) {
      final key = dayKey(DateTime.now().subtract(Duration(days: i)));
      count += habits.where((habit) => habit.completed.contains(key)).length;
    }
    return habits.isEmpty ? 0 : (count * 100 / (totalHabits * 7)).round();
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  List<Habit> sampleHabits() {
    final now = DateTime.now();
    const samples = [
      ('Morning Workout', '06:00'),
      ('Read 10 Pages', '08:00'),
      ('Practice Coding', '09:15'),
      ('Sleep Before 11 PM', '08:00'),
      ('Drink 8 Glasses of Water', '12:00'),
      ('Meditate', '18:00'),
    ];
    return samples.indexed.map((item) {
      final (index, sample) = item;
      final completed = <String>{};
      if (index < 3) completed.add(dayKey(now));
      for (var day = 1; day <= 6; day++) {
        if (day <= 3 || index < 5) {
          completed.add(dayKey(now.subtract(Duration(days: day))));
        }
      }
      if (index == 0) {
        for (var day = 7; day <= 11; day++) {
          completed.add(dayKey(now.subtract(Duration(days: day))));
        }
      }
      return Habit(sample.$1, sample.$2, completed: completed);
    }).toList();
  }

  Future<void> loadData() async {
    final prefs = SharedPreferencesAsync();
    final saved = await prefs.getString(storageKey);
    var loadedHabits = sampleHabits();
    var loadedGoals = [
      Goal('Finish semester syllabus', .72),
      Goal('30-day study streak', .40),
      Goal('Complete daily habits', .58),
    ];
    if (saved != null) {
      try {
        final data = jsonDecode(saved) as Map<String, dynamic>;
        name = data['name'] as String? ?? name;
        loadedHabits = (data['habits'] as List<dynamic>? ?? const [])
            .map((item) => Habit.fromJson(item as Map<String, dynamic>))
            .toList();
        loadedGoals = (data['goals'] as List<dynamic>? ?? const [])
            .map(
              (item) => Goal(
                (item as Map<String, dynamic>)['name'] as String,
                ((item['progress'] as num).toDouble()).clamp(0, 1).toDouble(),
              ),
            )
            .toList();
        // A fresh or partially saved profile should still open with a useful
        // dashboard instead of empty cards and charts.
        if (loadedHabits.isEmpty) loadedHabits = sampleHabits();
        if (loadedGoals.isEmpty) {
          loadedGoals = [
            Goal('Finish semester syllabus', .72),
            Goal('30-day study streak', .40),
            Goal('Complete daily habits', .58),
          ];
        }
      } on Object {
        // Use the starter data if saved data is unreadable.
      }
    }
    if (!mounted) return;
    setState(() {
      habits = loadedHabits;
      goals = loadedGoals;
      loading = false;
    });
    saveData();
  }

  Future<void> saveData() async {
    final prefs = SharedPreferencesAsync();
    await prefs.setString(
      storageKey,
      jsonEncode({
        'name': name,
        'habits': habits.map((habit) => habit.toJson()).toList(),
        'goals': goals.map((goal) => goal.toJson()).toList(),
      }),
    );
  }

  void toggleHabit(Habit habit) {
    setState(() {
      if (habit.isDone) {
        habit.completed.remove(dayKey(DateTime.now()));
      } else {
        habit.completed.add(dayKey(DateTime.now()));
      }
    });
    saveData();
  }

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';
    final theme = Theme.of(context);

    return Theme(
      data: theme.copyWith(
        textTheme: italicTextTheme(theme.textTheme),
      ),
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: cream,
        appBar: tab == 0
            ? AppBar(
                toolbarHeight: 62,
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.white,
                elevation: 0,
                leading: IconButton(
                  onPressed: () => scaffoldKey.currentState?.openDrawer(),
                  icon: const Icon(Icons.menu, color: Color(0xFF4B5563)),
                ),
                actions: [
                  IconButton(
                    onPressed: showNotifications,
                    icon: const Icon(
                      Icons.notifications_none,
                      color: Color(0xFF4B5563),
                    ),
                  ),
                ],
              )
            : null,
        drawer: tab == 0 ? drawer() : null,
        body: loading
            ? const Center(child: CircularProgressIndicator(color: green))
            : LayoutBuilder(
                builder: (context, size) => Center(
                  child: SizedBox(
                    width: size.maxWidth > 520 ? 520 : size.maxWidth,
                    child: tab == 0 ? home(greeting) : const SizedBox.expand(),
                  ),
                ),
              ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: tab,
          onTap: (index) => setState(() => tab = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: green,
          unselectedItemColor: const Color(0xFF98A0AD),
          selectedFontSize: 11,
          unselectedFontSize: 11,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_outlined),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.check_box_outlined),
              label: 'Habit',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.timer_outlined),
              label: 'Progress',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_outlined),
              label: 'Calendar',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget home(String greeting) => ListView(
    padding: const EdgeInsets.fromLTRB(18, 17, 18, 18),
    children: [
      Text(
        '$greeting, $name',
        style: const TextStyle(
          color: ink,
          fontSize: 23,
          height: 1.15,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 3),
      Text(
        '$doneToday of $totalHabits habits done today',
        style: const TextStyle(color: grey, fontSize: 13),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: stat(
              '$doneToday/$totalHabits',
              'Habits',
              Icons.checklist,
              () => setState(() => tab = 1),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: stat(
              '$streak d',
              'Streak',
              Icons.local_fire_department_outlined,
              () => setState(() => tab = 2),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      Row(
        children: [
          Expanded(
            child: stat(
              '$weeklyPercent%',
              'Weekly',
              Icons.bar_chart,
              () => setState(() => tab = 2),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: stat(
              '${goals.where((goal) => goal.progress < 1).length}',
              'Goals',
              Icons.track_changes,
              showGoals,
            ),
          ),
        ],
      ),
      const SizedBox(height: 18),
      panel(
        "Today's Habits",
        Column(
          children: [
            for (final habit in habits.take(4)) ...[
              habitCard(habit),
              if (habit != habits.take(4).last) const SizedBox(height: 14),
            ],
          ],
        ),
      ),
      const SizedBox(height: 17),
      panel('Weekly Progress', chart()),
      const SizedBox(height: 17),
      panel('Study Program', goalList()),
    ],
  );

  Widget stat(String value, String label, IconData icon, VoidCallback onTap) =>
      Material(
        color: mint,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: SizedBox(
            height: 78,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(15, 7, 10, 5),
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: Text(
                            value,
                            key: ValueKey(value),
                            style: const TextStyle(
                              color: ink,
                              fontSize: 23,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          label,
                          style: const TextStyle(color: grey, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 1,
                    right: 1,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .55),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 18, color: green),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Widget panel(String title, Widget child) => Container(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: ink,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 13),
        child,
      ],
    ),
  );

  Widget habitCard(Habit habit) => Material(
    color: mint,
    borderRadius: BorderRadius.circular(15),
    child: InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () => toggleHabit(habit),
      child: SizedBox(
        height: 67,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(17, 7, 4, 7),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .55),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(habitIcon(habit), size: 20, color: green),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      habit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        decoration: habit.isDone
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${habit.time} · Daily',
                      style: const TextStyle(color: grey, fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (habit.isDone)
                const Icon(Icons.check_circle, color: green, size: 18),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_horiz,
                  color: Color(0xFF537060),
                  size: 21,
                ),
                onSelected: (value) => habitAction(habit, value),
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'skip', child: Text('Skip today')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );

  IconData habitIcon(Habit habit) => switch (habit.name) {
    'Morning Workout' => Icons.fitness_center,
    'Read 10 Pages' => Icons.menu_book_outlined,
    'Practice Coding' => Icons.code,
    'Sleep Before 11 PM' => Icons.dark_mode_outlined,
    _ => Icons.checklist,
  };

  Widget chart() {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final today = DateTime.now();
    final monday = DateTime(
      today.year,
      today.month,
      today.day - today.weekday + 1,
    );
    return SizedBox(
      height: 125,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(7, (index) {
          final date = monday.add(Duration(days: index));
          final key = dayKey(date);
          final value = habits.isEmpty
              ? 0.0
              : habits.where((habit) => habit.completed.contains(key)).length /
                    totalHabits;
          return InkWell(
            onTap: () => showChartDay(date, value),
            child: SizedBox(
              width: 31,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: value),
                    duration: const Duration(milliseconds: 300),
                    builder: (context, height, child) => Container(
                      width: 30,
                      height: 85 * height,
                      decoration: BoxDecoration(
                        color: value >= .8 ? green : mint,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    days[index],
                    style: const TextStyle(
                      color: grey,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget goalList() => Column(
    children: goals
        .take(2)
        .map(
          (goal) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () => editGoal(goal),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          goal.name,
                          style: const TextStyle(
                            color: ink,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${(goal.progress * 100).round()}%',
                        style: const TextStyle(
                          color: green,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: goal.progress,
                    color: green,
                    backgroundColor: track,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ],
              ),
            ),
          ),
        )
        .toList(),
  );

  Future<void> habitAction(Habit habit, String action) async {
    if (action == 'edit') return editHabit(habit);
    if (action == 'skip') {
      setState(() => habit.completed.remove(dayKey(DateTime.now())));
      saveData();
    } else if (action == 'delete') {
      final remove = await showDialog<bool>(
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
      );
      if (remove == true && mounted) {
        final index = habits.indexOf(habit);
        setState(() => habits.remove(habit));
        saveData();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Habit deleted'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                setState(
                  () => habits.insert(
                    index.clamp(0, habits.length).toInt(),
                    habit,
                  ),
                );
                saveData();
              },
            ),
          ),
        );
      }
    }
  }

  Future<void> editHabit([Habit? habit]) async {
    final title = TextEditingController(text: habit?.name ?? '');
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
                controller: title,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Habit name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a name'
                    : null,
              ),
              TextFormField(
                controller: time,
                decoration: const InputDecoration(labelText: 'Time (HH:MM)'),
                validator: (value) =>
                    value == null ||
                        !RegExp(r'^([01]\d|2[0-3]):[0-5]\d$')
                            .hasMatch(value.trim())
                    ? 'Use 24-hour time, such as 06:00'
                    : null,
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
                Navigator.pop(context, [title.text.trim(), time.text.trim()]);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    title.dispose();
    time.dispose();
    if (result == null) return;
    setState(() {
      if (habit == null) {
        habits.add(Habit(result[0], result[1]));
      } else {
        habit.name = result[0];
        habit.time = result[1];
      }
    });
    saveData();
  }

  Future<void> editGoal(Goal goal) async {
    var progress = goal.progress;
    final value = await showDialog<double>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text(goal.name),
          content: Slider(
            value: progress,
            activeColor: green,
            onChanged: (next) => update(() => progress = next),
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
    if (value == null) return;
    setState(() => goal.progress = value);
    saveData();
  }

  void showGoals() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Study goals',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          ...goals.map(
            (goal) => ListTile(
              title: Text(goal.name),
              trailing: Text('${(goal.progress * 100).round()}%'),
              onTap: () {
                Navigator.pop(context);
                editGoal(goal);
              },
            ),
          ),
        ],
      ),
    ),
  );

  void showChartDay(DateTime date, double value) {
    final done = habits
        .where((habit) => habit.completed.contains(dayKey(date)))
        .map((habit) => habit.name)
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
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(done.isEmpty ? 'No completed habits.' : done),
          ],
        ),
      ),
    );
  }

  void showNotifications() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Reminders',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          ...habits
              .where((habit) => !habit.isDone)
              .take(4)
              .map(
                (habit) => ListTile(
                  leading: const Icon(Icons.notifications_none, color: green),
                  title: Text(habit.name),
                  subtitle: Text('Scheduled at ${habit.time}'),
                ),
              ),
        ],
      ),
    ),
  );

  Widget drawer() => Drawer(
    child: SafeArea(
      child: Column(
        children: [
          DrawerHeader(
            margin: EdgeInsets.zero,
            decoration: BoxDecoration(
              color: cream,
              border: Border(
                bottom: BorderSide(color: green.withValues(alpha: .25)),
              ),
            ),
            child: Center(
              child: Image.asset(
                'assets/images/logo.png',
                width: 120,
                height: 120,
                fit: BoxFit.contain,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.add_task),
            title: const Text('Add habit'),
            onTap: () {
              Navigator.pop(context);
              editHabit();
            },
          ),
          ListTile(
            leading: const Icon(Icons.list_alt),
            title: const Text('View all habits'),
            onTap: () {
              Navigator.pop(context);
              showAllHabits();
            },
          ),
          ListTile(
            leading: const Icon(Icons.flag_outlined),
            title: const Text('Study goals'),
            onTap: () {
              Navigator.pop(context);
              showGoals();
            },
          ),
        ],
      ),
    ),
  );

  void showAllHabits() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        shrinkWrap: true,
        children: habits.map(habitCard).toList(),
      ),
    ),
  );
}
