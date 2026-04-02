import 'dart:convert';

enum TaskPriority { high, medium, low }

class Task {
  String id;
  String title;
  String description;
  bool complete;
  TaskPriority priority;
  DateTime? dueDate;
  DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.complete = false,
    this.priority = TaskPriority.medium,
    this.dueDate,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'complete': complete,
        'priority': priority.index,
        'dueDate': dueDate?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: json['title'] ?? '',
        description: json['description'] ?? '',
        complete: json['complete'] ?? false,
        priority: TaskPriority.values[json['priority'] ?? 1],
        dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'])
            : DateTime.now(),
      );
}
