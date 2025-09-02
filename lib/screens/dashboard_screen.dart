import 'package:flutter/material.dart';

import '../widgets/mascot_widget.dart';
import '../widgets/task_row_widget.dart';
import 'task_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Task> _tasks = [
    Task(
      id: '1',
      title: 'Morning workout',
      category: 'Health',
      categoryColor: Colors.green,
      isCompleted: false,
    ),
    Task(
      id: '2',
      title: 'Review project proposal',
      category: 'Work',
      categoryColor: Colors.blue,
      isCompleted: true,
    ),
    Task(
      id: '3',
      title: 'Call mom',
      category: 'Personal',
      categoryColor: Colors.purple,
      isCompleted: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final hour = now.hour;
    String greeting;
    MascotMood mascotMood;

    if (hour < 12) {
      greeting = 'Good morning';
      mascotMood = MascotMood.happy;
    } else if (hour < 17) {
      greeting = 'Good afternoon';
      mascotMood = MascotMood.motivator;
    } else {
      greeting = 'Good evening';
      mascotMood = MascotMood.night;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Loomie',
          style: TextStyle(
            fontFamily: 'SF Pro Display',
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Image.asset(
              'assets/icons/goals_icon.png',
              width: 20,
              height: 20,
            ),
            onPressed: () => Navigator.pushNamed(context, '/goals'),
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => Navigator.pushNamed(context, '/calendar'),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Greeting Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  children: [
                    MascotWidget(mood: mascotMood, size: 60),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$greeting, User! 🌅',
                            style: const TextStyle(
                              fontFamily: 'SF Pro Display',
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'You have ${_tasks.where((t) => !t.isCompleted).length} tasks for today',
                            style: TextStyle(
                              fontFamily: 'SF Pro Text',
                              fontSize: 14,
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.color
                                  ?.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Tasks Section
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Text(
                    'Today\'s Tasks',
                    style: const TextStyle(
                      fontFamily: 'SF Pro Display',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: _tasks.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.task_alt,
                                size: 64,
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withOpacity(0.5),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No tasks yet',
                                style: TextStyle(
                                  fontFamily: 'SF Pro Display',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.color
                                      ?.withOpacity(0.7),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Add your first task to get started!',
                                style: TextStyle(
                                  fontFamily: 'SF Pro Text',
                                  fontSize: 14,
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.color
                                      ?.withOpacity(0.5),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _tasks.length,
                          itemBuilder: (context, index) {
                            final task = _tasks[index];

                            return TaskRowWidget(
                              title: task.title,
                              category: task.category,
                              isCompleted: task.isCompleted,
                              categoryColor: task.categoryColor,
                              onTap: () => _toggleTask(task.id),
                              onEdit: () => _editTask(task.id),
                              onDelete: () => _deleteTask(task.id),
                              onHeroTap: () => _viewTaskDetail(task),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_task_fab',
        onPressed: () => Navigator.pushNamed(context, '/add_task'),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _toggleTask(String taskId) {
    setState(() {
      final taskIndex = _tasks.indexWhere((task) => task.id == taskId);
      if (taskIndex != -1) {
        _tasks[taskIndex] = _tasks[taskIndex].copyWith(
          isCompleted: !_tasks[taskIndex].isCompleted,
        );
      }
    });
  }

  void _editTask(String taskId) {
    // Navigate to edit task screen
    Navigator.pushNamed(context, '/add_task', arguments: taskId);
  }

  void _deleteTask(String taskId) {
    setState(() {
      _tasks.removeWhere((task) => task.id == taskId);
    });
  }

  void _viewTaskDetail(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailScreen(
          taskId: task.id,
          title: task.title,
          category: task.category,
          categoryColor: task.categoryColor,
          isCompleted: task.isCompleted,
        ),
      ),
    );
  }
}

class Task {
  final String id;
  final String title;
  final String category;
  final Color categoryColor;
  final bool isCompleted;

  Task({
    required this.id,
    required this.title,
    required this.category,
    required this.categoryColor,
    required this.isCompleted,
  });

  Task copyWith({
    String? id,
    String? title,
    String? category,
    Color? categoryColor,
    bool? isCompleted,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      categoryColor: categoryColor ?? this.categoryColor,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
