import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Box<Task> taskBox = Hive.box<Task>('tasksBox');
  final TextEditingController _controller = TextEditingController();

  void _addTask(String title) {
    final task = Task(title: title);
    taskBox.add(task);
    _controller.clear();
  }

  void _toggleTask(Task task) {
    task.isCompleted = !task.isCompleted;
    task.save();
  }

  void _deleteTask(int index) {
    taskBox.deleteAt(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4B0082), // Deep purple
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(20),
          constraints: const BoxConstraints(maxWidth: 500),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Input row
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'Create your task here...',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 167, 160, 172), // Purple
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                    ),
                    onPressed: () {
                      if (_controller.text.trim().isNotEmpty) {
                        _addTask(_controller.text.trim());
                      }
                    },
                    child: const Text('add'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Task list
              ValueListenableBuilder(
                valueListenable: taskBox.listenable(),
                builder: (context, Box<Task> box, _) {
                  if (box.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 20),
                      child: Text("No tasks yet."),
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    itemCount: box.length,
                    separatorBuilder: (_, __) => const Divider(height: 16),
                    itemBuilder: (context, index) {
                      final task = box.getAt(index)!;
                      return Row(
                        children: [
                          // Icon
                          IconButton(
                            onPressed: () => _toggleTask(task),
                            icon: Icon(
                              task.isCompleted
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: task.isCompleted ? Colors.green : Colors.grey,
                            ),
                          ),
                          // Task text
                          Expanded(
                            child: Text(
                              task.title,
                              style: TextStyle(
                                fontSize: 16,
                                decoration: task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: task.isCompleted ? Colors.green : Colors.black,
                              ),
                            ),
                          ),
                          // Delete icon
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.grey),
                            onPressed: () => _deleteTask(index),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
