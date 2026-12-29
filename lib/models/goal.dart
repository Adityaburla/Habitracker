class Goal {
  Goal(this.name, this.progress);

  String name;
  double progress;

  Map<String, Object?> toJson() => {'name': name, 'progress': progress};
}
