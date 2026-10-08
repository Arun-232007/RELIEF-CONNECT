import 'package:flutter/foundation.dart';

class VolunteerProvider extends ChangeNotifier {
  bool _isAvailable = true;

  final List<Map<String, String>> _acceptedTasks = [];

  bool get isAvailable => _isAvailable;

  List<Map<String, String>> get acceptedTasks =>
      List.unmodifiable(_acceptedTasks);

  int get activeTasks {
    return _acceptedTasks.where((task) => task['status'] != 'Completed').length;
  }

  int get completedTasks {
    return _acceptedTasks.where((task) => task['status'] == 'Completed').length;
  }

  int get peopleHelped {
    return completedTasks;
  }

  void toggleAvailability() {
    _isAvailable = !_isAvailable;
    notifyListeners();
  }

  void acceptTask(Map<String, String> task) {
    final taskId = task['id'];

    if (taskId == null) return;

    final alreadyAccepted = _acceptedTasks.any(
      (existingTask) => existingTask['id'] == taskId,
    );

    if (alreadyAccepted) return;

    final newTask = Map<String, String>.from(task);

    newTask['status'] = 'Accepted';

    _acceptedTasks.add(newTask);

    notifyListeners();
  }

  bool isTaskAccepted(String taskId) {
    return _acceptedTasks.any((task) => task['id'] == taskId);
  }

  void completeTask(String taskId) {
    final index = _acceptedTasks.indexWhere((task) => task['id'] == taskId);

    if (index == -1) return;

    _acceptedTasks[index] = {..._acceptedTasks[index], 'status': 'Completed'};

    notifyListeners();
  }

  void removeTask(String taskId) {
    _acceptedTasks.removeWhere((task) => task['id'] == taskId);

    notifyListeners();
  }
}
