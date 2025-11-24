import 'dart:io';

import '../lib/task_manager.dart';
import '../lib/task.dart';
import '../lib/storage.dart';
import '../lib/exceptions.dart';

Future<void> runApp() async {
  final manager = TaskManager();
  final storage = TaskStorage('tasks.json');

  // Load existing tasks if available
  try {
    final loaded = await storage.loadTasksOrThrow();
    for (var t in loaded) {
      manager.addTask(t);
    }
    if (loaded.isNotEmpty) print('Loaded ${loaded.length} tasks.');
  } catch (e) {
    print('Could not load tasks: $e');
  }

  String prompt(String message) {
    stdout.write(message);
    return stdin.readLineSync() ?? '';
  }

  void listTasks() {
    final tasks = manager.allTasks;
    if (tasks.isEmpty) {
      print('No tasks found.');
      return;
    }
    for (var t in tasks) {
      print(
        '- ID: ${t.id} | ${t.title} | ${t.isCompleted ? 'Done' : 'Todo'} | ${t.dueDate?.toLocal().toString().split(' ')[0] ?? 'No due'}',
      );
    }
  }

  Future<void> createTask() async {
    final id = prompt('Enter ID: ').trim();
    final title = prompt('Enter title: ').trim();
    final description = prompt('Enter description (optional): ').trim();
    final dueInput = prompt(
      'Enter due date (YYYY-MM-DD) or leave empty: ',
    ).trim();
    DateTime? due;
    if (dueInput.isNotEmpty) {
      try {
        due = DateTime.parse(dueInput);
      } catch (_) {
        print('Invalid date format; skipping due date.');
      }
    }

    final task = Task(
      id: id,
      title: title,
      description: description,
      dueDate: due,
    );
    try {
      manager.addTaskOrThrow(task);
      print('Task created.');
    } on DuplicateTaskException catch (e) {
      print('Cannot create task: ${e.message}');
    } on InvalidTaskDataException catch (e) {
      print('Invalid data: ${e.message}');
    }
  }

  Future<void> updateTask() async {
    final id = prompt('Enter ID of task to update: ').trim();
    final task = manager.findTaskById(id);
    if (task == null) {
      print('Task not found.');
      return;
    }
    final newTitle = prompt(
      'New title (leave empty to keep "${task.title}"): ',
    ).trim();
    final newDesc = prompt('New description (leave empty to keep): ').trim();
    final dueInput = prompt(
      'New due date (YYYY-MM-DD) or empty to keep/clear: ',
    ).trim();
    final completedInput = prompt(
      'Mark completed? (y/N): ',
    ).trim().toLowerCase();

    if (newTitle.isNotEmpty) task.title = newTitle;
    if (newDesc.isNotEmpty) task.description = newDesc;
    if (dueInput.isNotEmpty) {
      try {
        task.dueDate = DateTime.parse(dueInput);
      } catch (_) {
        print('Invalid date format; keeping previous due date.');
      }
    }
    if (completedInput == 'y' || completedInput == 'yes') {
      task.isCompleted = true;
    }

    print('Task updated.');
  }

  Future<void> deleteTask() async {
    final id = prompt('Enter ID of task to delete: ').trim();
    try {
      manager.removeTaskOrThrow(id);
      print('Task deleted.');
    } on TaskNotFoundException catch (e) {
      print('Not found: ${e.message}');
    }
  }

  void viewTask() {
    final id = prompt('Enter ID of task to view: ').trim();
    final task = manager.findTaskById(id);
    if (task == null) {
      print('Task not found.');
      return;
    }
    print('ID: ${task.id}');
    print('Title: ${task.title}');
    print('Description: ${task.description}');
    print('Due: ${task.dueDate?.toLocal().toString().split(' ')[0] ?? 'None'}');
    print('Completed: ${task.isCompleted}');
  }

  Future<void> saveTasks() async {
    try {
      await storage.saveTasksOrThrow(manager.allTasks);
      print('Tasks saved.');
    } on StorageException catch (e) {
      print('Failed to save tasks: ${e.message}');
    }
  }

  // Main loop
  while (true) {
    print('\n=== Task Manager ===');
    print('1) List tasks');
    print('2) Create task');
    print('3) Update task');
    print('4) Delete task');
    print('5) View task');
    print('6) Save tasks');
    print('q) Quit');

    final choice = prompt('Choose an option: ').trim().toLowerCase();
    switch (choice) {
      case '1':
        listTasks();
        break;
      case '2':
        await createTask();
        break;
      case '3':
        await updateTask();
        break;
      case '4':
        await deleteTask();
        break;
      case '5':
        viewTask();
        break;
      case '6':
        await saveTasks();
        break;
      case 'q':
        // Save on exit
        await saveTasks();
        print('Goodbye.');
        return;
      default:
        print('Unknown option');
    }
  }
}

// Add main entry so `dart run` works
Future<void> main(List<String> arguments) async {
  print('Welcome to Task Manager CLI!');
  await runApp();
}
