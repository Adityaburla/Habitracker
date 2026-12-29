import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_session.dart';
import '../models/goal.dart';
import '../models/habit.dart';
import 'dashboard_actions.dart';
import 'dashboard_views.dart';
import 'habit_page.dart';

const cream = Color(0xFFEAECD9);
const mint = Color(0xFF89CBA8);
const green = Color(0xFF3D7456);
const ink = Color(0xFF111827);
const grey = Color(0xFF6B7280);
const track = Color(0xFF9CA3AF);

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
  int tab = 1;
  DateTime calendarDate = DateTime.now();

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
    // Render useful content immediately while saved preferences load. This
    // keeps the dashboard visible even if the platform storage channel stalls.
    habits = sampleHabits();
    goals = [
      Goal('Finish semester syllabus', .72),
      Goal('30-day study streak', .40),
      Goal('Complete daily habits', .58),
    ];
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
    String? saved;
    try {
      saved = await SharedPreferencesAsync().getString(storageKey);
    } on Object {
      // Preferences can be unavailable briefly during startup. The starter
      // dashboard is still usable, so continue without saved data.
    }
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
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: cream,
      appBar: AppBar(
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
      ),
      drawer: drawer(),
      body: LayoutBuilder(
        builder: (context, size) => SizedBox(
          width: size.maxWidth,
          height: size.maxHeight,
          child: Center(
            child: SizedBox(
              width: size.maxWidth > 520 ? 520 : size.maxWidth,
              height: size.maxHeight,
              child: switch (tab) {
                0 => HomeView(
                  name: name,
                  greeting: greeting,
                  habits: habits,
                  goals: goals,
                  streak: streak,
                  doneToday: doneToday,
                  totalHabits: totalHabits,
                  weeklyPercent: weeklyPercent,
                  onHabits: () => setState(() => tab = 1),
                  onProgress: () => setState(() => tab = 2),
                  onGoals: showGoals,
                  onToggle: toggleHabit,
                  onHabitAction: habitAction,
                  onEditGoal: editGoal,
                  onChartDay: showChartDay,
                ),
                1 => HabitPage(
                  habits: habits,
                  goals: goals,
                  streak: streak,
                  onAddHabit: () => editHabit(),
                  onAddGoal: addGoal,
                  onEditGoal: editGoal,
                  onToggleHabit: toggleHabit,
                  onShowGoals: showGoals,
                  onShowAllHabits: showAllHabits,
                ),
                2 => ProgressView(
                  habits: habits,
                  goals: goals,
                  streak: streak,
                  doneToday: doneToday,
                  onChartDay: showChartDay,
                  onEditGoal: editGoal,
                ),
                3 => CalendarView(
                  date: calendarDate,
                  habits: habits,
                  onDate: (date) => setState(() => calendarDate = date),
                  onToggle: (habit, done) {
                    setState(() {
                      if (done) {
                        habit.completed.add(dayKey(calendarDate));
                      } else {
                        habit.completed.remove(dayKey(calendarDate));
                      }
                    });
                    saveData();
                  },
                ),
                _ => ProfileView(
                  name: name,
                  habits: habits,
                  doneToday: doneToday,
                  onEdit: editName,
                ),
              },
            ),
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
    );
  }

  Future<void> habitAction(Habit habit, String action) async {
    if (action == 'edit') return editHabit(habit);
    if (action == 'skip') {
      setState(() => habit.completed.remove(dayKey(DateTime.now())));
      saveData();
      return;
    }
    if (action != 'delete' ||
        !await DashboardActions.confirmDelete(context, habit)) {
      return;
    }
    if (!mounted) return;
    final index = habits.indexOf(habit);
    setState(() => habits.remove(habit));
    saveData();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Habit deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() => habits.insert(index.clamp(0, habits.length), habit));
            saveData();
          },
        ),
      ),
    );
  }

  Future<void> editHabit([Habit? habit]) async {
    final result = await DashboardActions.editHabit(context, habit);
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
    final progress = await DashboardActions.editGoal(context, goal);
    if (progress == null) return;
    setState(() => goal.progress = progress);
    saveData();
  }

  Future<void> addGoal() async {
    final title = await DashboardActions.addGoal(context);
    if (title == null) return;
    setState(() => goals.add(Goal(title, 0)));
    saveData();
  }

  Future<void> editName() async {
    final value = await DashboardActions.editName(context, name);
    if (value == null) return;
    setState(() => name = value);
    await AuthSession.save(value);
    saveData();
  }

  void showGoals() => DashboardActions.goals(context, goals, editGoal);
  void showChartDay(DateTime date, double value) =>
      DashboardActions.chartDay(context, date, value, habits);
  void showNotifications() => DashboardActions.notifications(context, habits);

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

  void showAllHabits() =>
      DashboardActions.allHabits(context, habits, toggleHabit);
}
