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

String dayKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
