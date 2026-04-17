import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => TaskViewModel(),
      child: const MyApp(),
    ),
  );
}

/// ─────────────────────────────
/// MODEL
/// ─────────────────────────────
class Task {
  String title;
  bool isDone;

  Task({required this.title, this.isDone = false});
}

/// ─────────────────────────────
/// VIEWMODEL (Provider)
/// ─────────────────────────────
class TaskViewModel extends ChangeNotifier {
  final List<Task> _tasks = [];

  List<Task> get tasks => _tasks;

  void addTask(String title) {
    _tasks.add(Task(title: title));
    notifyListeners();
  }

  void deleteTask(int index) {
    _tasks.removeAt(index);
    notifyListeners();
  }

  void toggleTask(int index) {
    _tasks[index].isDone = !_tasks[index].isDone;
    notifyListeners();
  }

  void updateTask(int index, String newTitle) {
    _tasks[index].title = newTitle;
    notifyListeners();
  }
}

/// ─────────────────────────────
/// VIEW
/// ─────────────────────────────
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const TodoScreen(),
    );
  }
}

class TodoScreen extends StatelessWidget {
  const TodoScreen({super.key});

  void _showTaskDialog(BuildContext context, {int? index}) {
    final controller = TextEditingController();

    if (index != null) {
      controller.text =
          context.read<TaskViewModel>().tasks[index].title;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(index == null ? "Add Task" : "Edit Task"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: "Enter task...",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isEmpty) return;

              if (index == null) {
                context.read<TaskViewModel>().addTask(controller.text);
              } else {
                context
                    .read<TaskViewModel>()
                    .updateTask(index, controller.text);
              }

              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Provider To-Do App"),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTaskDialog(context),
        child: const Icon(Icons.add),
      ),

      /// 🔥 Consumer for real-time updates
      body: Consumer<TaskViewModel>(
        builder: (context, vm, child) {
          return ListView.builder(
            itemCount: vm.tasks.length,
            itemBuilder: (context, index) {
              final task = vm.tasks[index];

              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: task.isDone
                      ? Colors.green.shade100
                      : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 5,
                      color: Colors.black12,
                    )
                  ],
                ),
                child: ListTile(
                  leading: Checkbox(
                    value: task.isDone,
                    onChanged: (_) {
                      vm.toggleTask(index);
                    },
                  ),
                  title: Text(
                    task.title,
                    style: TextStyle(
                      decoration: task.isDone
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      /// ✏️ Edit
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () =>
                            _showTaskDialog(context, index: index),
                      ),

                      /// 🗑 Delete
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => vm.deleteTask(index),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}