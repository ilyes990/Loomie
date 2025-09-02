import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/goal.dart';

class GoalService {
  static const String _goalsKey = 'user_goals';
  static GoalService? _instance;

  static GoalService get instance {
    _instance ??= GoalService._internal();
    return _instance!;
  }

  GoalService._internal();

  // Get all goals
  Future<List<Goal>> getAllGoals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final goalsJson = prefs.getString(_goalsKey);

      if (goalsJson == null || goalsJson.isEmpty) {
        return [];
      }

      final List<dynamic> goalsList = json.decode(goalsJson);
      return goalsList.map((goalMap) => Goal.fromMap(goalMap)).toList();
    } catch (e) {
      print('Error loading goals: $e');
      return [];
    }
  }

  // Save a goal (create or update)
  Future<bool> saveGoal(Goal goal) async {
    try {
      final goals = await getAllGoals();
      final existingIndex = goals.indexWhere((g) => g.id == goal.id);

      if (existingIndex >= 0) {
        // Update existing goal
        goals[existingIndex] = goal.copyWith(updatedAt: DateTime.now());
      } else {
        // Add new goal
        goals.add(goal);
      }

      return await _saveAllGoals(goals);
    } catch (e) {
      print('Error saving goal: $e');
      return false;
    }
  }

  // Delete a goal
  Future<bool> deleteGoal(String goalId) async {
    try {
      final goals = await getAllGoals();
      goals.removeWhere((goal) => goal.id == goalId);
      return await _saveAllGoals(goals);
    } catch (e) {
      print('Error deleting goal: $e');
      return false;
    }
  }

  // Get goals by category
  Future<List<Goal>> getGoalsByCategory(GoalCategory category) async {
    final allGoals = await getAllGoals();
    return allGoals.where((goal) => goal.category == category).toList();
  }

  // Get goals by status
  Future<List<Goal>> getGoalsByStatus(GoalStatus status) async {
    final allGoals = await getAllGoals();
    return allGoals.where((goal) => goal.status == status).toList();
  }

  // Get goals by priority
  Future<List<Goal>> getGoalsByPriority(Priority priority) async {
    final allGoals = await getAllGoals();
    return allGoals.where((goal) => goal.priority == priority).toList();
  }

  // Get goals due soon (within next 7 days)
  Future<List<Goal>> getGoalsDueSoon() async {
    final allGoals = await getAllGoals();
    final now = DateTime.now();
    final weekFromNow = now.add(const Duration(days: 7));

    return allGoals.where((goal) {
      if (goal.deadline == null) return false;
      return goal.deadline!.isAfter(now) &&
          goal.deadline!.isBefore(weekFromNow);
    }).toList();
  }

  // Get overdue goals
  Future<List<Goal>> getOverdueGoals() async {
    final allGoals = await getAllGoals();
    final now = DateTime.now();

    return allGoals.where((goal) {
      if (goal.deadline == null) return false;
      return goal.deadline!.isBefore(now) &&
          goal.status != GoalStatus.completed;
    }).toList();
  }

  // Update goal status
  Future<bool> updateGoalStatus(String goalId, GoalStatus newStatus) async {
    try {
      final goals = await getAllGoals();
      final goalIndex = goals.indexWhere((g) => g.id == goalId);

      if (goalIndex >= 0) {
        goals[goalIndex] = goals[goalIndex].copyWith(
          status: newStatus,
          updatedAt: DateTime.now(),
        );
        return await _saveAllGoals(goals);
      }
      return false;
    } catch (e) {
      print('Error updating goal status: $e');
      return false;
    }
  }

  // Get goal by ID
  Future<Goal?> getGoalById(String goalId) async {
    final goals = await getAllGoals();
    try {
      return goals.firstWhere((goal) => goal.id == goalId);
    } catch (e) {
      return null;
    }
  }

  // Private method to save all goals
  Future<bool> _saveAllGoals(List<Goal> goals) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final goalsJson = json.encode(goals.map((goal) => goal.toMap()).toList());
      return await prefs.setString(_goalsKey, goalsJson);
    } catch (e) {
      print('Error saving all goals: $e');
      return false;
    }
  }

  // Clear all goals (for debugging/reset)
  Future<bool> clearAllGoals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_goalsKey);
    } catch (e) {
      print('Error clearing goals: $e');
      return false;
    }
  }

  // Get statistics
  Future<Map<String, int>> getGoalStatistics() async {
    final goals = await getAllGoals();

    return {
      'total': goals.length,
      'completed': goals.where((g) => g.status == GoalStatus.completed).length,
      'inProgress':
          goals.where((g) => g.status == GoalStatus.inProgress).length,
      'notStarted':
          goals.where((g) => g.status == GoalStatus.notStarted).length,
      'onHold': goals.where((g) => g.status == GoalStatus.onHold).length,
      'career': goals.where((g) => g.category == GoalCategory.career).length,
      'creative':
          goals.where((g) => g.category == GoalCategory.creative).length,
      'highPriority': goals.where((g) => g.priority == Priority.high).length,
    };
  }
}

