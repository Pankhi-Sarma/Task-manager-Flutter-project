import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';

class AppViewModel extends ChangeNotifier {
  List<Task> tasks = <Task>[];
  User user = User("User name");
  bool _isLoading = true;

  bool get isLoading => _isLoading;

  Color clrLvl1 = Colors.grey.shade50;
  Color clrLvl2 = Colors.grey.shade200;
  Color clrLvl3 = Colors.grey.shade800;
  Color clrLvl4 = Colors.grey.shade900;

  AppViewModel() {
    loadTasks();
  }

  int get numTasks => tasks.length;

  int get numTasksRemaining => tasks.where((task) => !task.complete).length;

  String get username => user.username;

  // --- Search & Filter Logic ---
  String _searchQuery = '';
  TaskPriority? _filterPriority;

  String get searchQuery => _searchQuery;
  TaskPriority? get filterPriority => _filterPriority;

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setPriorityFilter(TaskPriority? priority) {
    _filterPriority = priority;
    notifyListeners();
  }

  List<Task> get filteredTasks {
    return tasks.where((task) {
      bool matchesSearch = task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          task.description.toLowerCase().contains(_searchQuery.toLowerCase());
      bool matchesPriority = _filterPriority == null || task.priority == _filterPriority;
      return matchesSearch && matchesPriority;
    }).toList();
  }

  // --- Persistence Logic ---

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? tasksJson = prefs.getString('user_tasks');
      if (tasksJson != null) {
        final List<dynamic> decoded = jsonDecode(tasksJson);
        tasks = decoded.map((item) => Task.fromJson(item)).toList();
        _sortTasks();
      }
    } catch (e) {
      debugPrint("Error loading tasks: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshTasks() async {
    await loadTasks();
  }

  Future<void> saveTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String encoded = jsonEncode(tasks.map((t) => t.toJson()).toList());
      await prefs.setString('user_tasks', encoded);
    } catch (e) {
      debugPrint("Error saving tasks: $e");
    }
  }

  void _sortTasks() {
    tasks.sort((a, b) {
      if (a.complete != b.complete) return a.complete ? 1 : -1;
      int priorityCompare = a.priority.index.compareTo(b.priority.index);
      if (priorityCompare != 0) return priorityCompare;
      return b.createdAt.compareTo(a.createdAt);
    });
  }

  // --- Task Actions ---

  void addTask(Task newTask) {
    tasks.add(newTask);
    _sortTasks();
    saveTasks();
    notifyListeners();
  }

  bool getTaskValue(int taskIndex) {
    return tasks[taskIndex].complete;
  }

  String getTaskTitle(int taskIndex) {
    return tasks[taskIndex].title;
  }

  void deleteTask(int taskIndex) {
    tasks.removeAt(taskIndex);
    saveTasks();
    notifyListeners();
  }

  void setTaskValue(int taskIndex, bool taskValue) {
    tasks[taskIndex].complete = taskValue;
    _sortTasks();
    saveTasks();
    notifyListeners();
  }

  void updateUsername(String newUsername) {
    user.username = newUsername;
    notifyListeners();
  }

  void deleteAllTasks() {
    tasks.clear();
    saveTasks();
    notifyListeners();
  }

  void deleteCompletedTasks() {
    tasks = tasks.where((task) => !task.complete).toList();
    saveTasks();
    notifyListeners();
  }

  void bottomSheetBuilder(Widget bottomSheetView, BuildContext context) {
    showModalBottomSheet(
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(40))),
        clipBehavior: Clip.antiAliasWithSaveLayer,
        context: context,
        builder: ((context) {
          return bottomSheetView;
        }));
  }
}
