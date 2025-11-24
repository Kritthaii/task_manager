import 'task.dart';
import 'exceptions.dart';
import 'result.dart';

// Manages collection of tasks
class TaskManager {
  // Private list of tasks - only accessible within class
  final List<Task> _tasks = [];

  // Private map for quick task lookup by ID
  final Map<String, Task> _taskMap = {};

  // Set of task IDs for uniqueness checking
  final Set<String> _taskIds = {};

  // Getter for all tasks - returns unmodifiable list
  List<Task> get allTasks => List.unmodifiable(_tasks);

  // Getter for pending tasks only
  List<Task> get pendingTasks =>
      _tasks.where((task) => !task.isCompleted).toList();

  // Getter for completed tasks only
  List<Task> get completedTasks =>
      _tasks.where((task) => task.isCompleted).toList();

  // Add a new task
  bool addTask(Task task) {
    // Check if task ID already exists
    if (_taskIds.contains(task.id)) {
      return false; // Task ID must be unique
    }

    _tasks.add(task);
    _taskMap[task.id] = task;
    _taskIds.add(task.id);
    return true;
  }

  // Find task by ID - returns null if not found
  Task? findTaskById(String id) {
    return _taskMap[id];
  }

  // Remove task by ID
  bool removeTask(String id) {
    final task = _taskMap[id];
    if (task == null) {
      return false;
    }

    _tasks.remove(task);
    _taskMap.remove(id);
    _taskIds.remove(id);
    return true;
  }

  // Get tasks due within specified days
  List<Task> getTasksDueWithin(int days) {
    final deadline = DateTime.now().add(Duration(days: days));
    return _tasks.where((task) {
      final due = task.dueDate;
      return due != null && due.isBefore(deadline) && !task.isCompleted;
    }).toList();
  }

  // Count tasks by status
  Map<String, int> getTaskStats() {
    return {
      'total': _tasks.length,
      'pending': pendingTasks.length,
      'completed': completedTasks.length,
      'overdue': _tasks.where((t) => t.isOverdue()).length,
    };
  }

  // Add task with exception on duplicate
  void addTaskOrThrow(Task task) {
    if (_taskIds.contains(task.id)) {
      throw DuplicateTaskException(task.id);
    }

    // Validate task data
    if (task.title.trim().isEmpty) {
      throw InvalidTaskDataException('title', 'Title cannot be empty');
    }

    _tasks.add(task);
    _taskMap[task.id] = task;
    _taskIds.add(task.id);
  }

  // Remove task with exception if not found
  void removeTaskOrThrow(String id) {
    if (!_taskIds.contains(id)) {
      throw TaskNotFoundException(id);
    }

    final task = _taskMap[id]!;
    _tasks.remove(task);
    _taskMap.remove(id);
    _taskIds.remove(id);
  }

  // Get task with exception if not found
  Task getTaskOrThrow(String id) {
    final task = _taskMap[id];
    if (task == null) {
      throw TaskNotFoundException(id);
    }
    return task;
  }

  // Add task returning Result
  Result<Task> addTaskSafe(Task task) {
    try {
      if (_taskIds.contains(task.id)) {
        return Failure('Task with ID "${task.id}" already exists');
      }

      if (task.title.trim().isEmpty) {
        return Failure('Task title cannot be empty');
      }

      _tasks.add(task);
      _taskMap[task.id] = task;
      _taskIds.add(task.id);
      return Success(task);
    } catch (e) {
      return Failure('Failed to add task: $e');
    }
  }

  // Remove task returning Result
  Result<String> removeTaskSafe(String id) {
    try {
      if (!_taskIds.contains(id)) {
        return Failure('Task with ID "$id" not found');
      }

      final task = _taskMap[id]!;
      _tasks.remove(task);
      _taskMap.remove(id);
      _taskIds.remove(id);
      return Success('Task removed successfully');
    } catch (e) {
      return Failure('Failed to remove task: $e');
    }
  }

  // Find task returning Result
  Result<Task> findTaskSafe(String id) {
    final task = _taskMap[id];
    if (task == null) {
      return Failure('Task with ID "$id" not found');
    }
    return Success(task);
  }
}
