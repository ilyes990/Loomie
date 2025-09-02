import 'package:flutter/material.dart';

enum GoalCategory {
  career('Career/Work', 'assets/icons/career_icon.png', Color(0xFF4F46E5)),
  creative(
      'Creative Projects', 'assets/icons/creative_icon.png', Color(0xFFEC4899));

  const GoalCategory(this.displayName, this.iconPath, this.color);
  final String displayName;
  final String iconPath;
  final Color color;
}

enum Priority {
  high('High', Color(0xFFEF4444)),
  medium('Medium', Color(0xFFF59E0B)),
  low('Low', Color(0xFF10B981));

  const Priority(this.displayName, this.color);
  final String displayName;
  final Color color;
}

enum EnergyLevel {
  high('High Energy', 'assets/icons/energy_high_icon.png'),
  medium('Medium Energy', 'assets/icons/energy_medium_icon.png'),
  low('Low Energy', 'assets/icons/energy_low_icon.png');

  const EnergyLevel(this.displayName, this.iconPath);
  final String displayName;
  final String iconPath;
}

enum TimeEstimate {
  quick('15 min', 15),
  short('30 min', 30),
  medium('1 hour', 60),
  long('2+ hours', 120);

  const TimeEstimate(this.displayName, this.minutes);
  final String displayName;
  final int minutes;
}

enum GoalStatus {
  notStarted('Not Started', Color(0xFF6B7280)),
  inProgress('In Progress', Color(0xFF3B82F6)),
  completed('Completed', Color(0xFF10B981)),
  onHold('On Hold', Color(0xFFF59E0B));

  const GoalStatus(this.displayName, this.color);
  final String displayName;
  final Color color;
}

class Goal {
  final String id;
  final String title;
  final String description;
  final GoalCategory category;
  final Priority priority;
  final EnergyLevel energyRequirement;
  final TimeEstimate timeEstimate;
  final DateTime? deadline;
  final GoalStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> taskIds; // Related tasks
  final bool isRecurring;
  final int? recurringDays; // For habits (every X days)

  Goal({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.energyRequirement,
    required this.timeEstimate,
    this.deadline,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.taskIds = const [],
    this.isRecurring = false,
    this.recurringDays,
  });

  Goal copyWith({
    String? id,
    String? title,
    String? description,
    GoalCategory? category,
    Priority? priority,
    EnergyLevel? energyRequirement,
    TimeEstimate? timeEstimate,
    DateTime? deadline,
    GoalStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? taskIds,
    bool? isRecurring,
    int? recurringDays,
  }) {
    return Goal(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      energyRequirement: energyRequirement ?? this.energyRequirement,
      timeEstimate: timeEstimate ?? this.timeEstimate,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      taskIds: taskIds ?? this.taskIds,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringDays: recurringDays ?? this.recurringDays,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category.name,
      'priority': priority.name,
      'energyRequirement': energyRequirement.name,
      'timeEstimate': timeEstimate.name,
      'deadline': deadline?.millisecondsSinceEpoch,
      'status': status.name,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
      'taskIds': taskIds,
      'isRecurring': isRecurring,
      'recurringDays': recurringDays,
    };
  }

  factory Goal.fromMap(Map<String, dynamic> map) {
    return Goal(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: GoalCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => GoalCategory.career,
      ),
      priority: Priority.values.firstWhere(
        (e) => e.name == map['priority'],
        orElse: () => Priority.medium,
      ),
      energyRequirement: EnergyLevel.values.firstWhere(
        (e) => e.name == map['energyRequirement'],
        orElse: () => EnergyLevel.medium,
      ),
      timeEstimate: TimeEstimate.values.firstWhere(
        (e) => e.name == map['timeEstimate'],
        orElse: () => TimeEstimate.medium,
      ),
      deadline: map['deadline'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['deadline'])
          : null,
      status: GoalStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => GoalStatus.notStarted,
      ),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt']),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt']),
      taskIds: List<String>.from(map['taskIds'] ?? []),
      isRecurring: map['isRecurring'] ?? false,
      recurringDays: map['recurringDays'],
    );
  }
}
