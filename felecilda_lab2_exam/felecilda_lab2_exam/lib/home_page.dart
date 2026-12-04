import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:felecilda_lab3_exam/crud.dart';
import 'package:flutter/material.dart';

const _pageColor = Color(0xFFF7F8FA);
const _cardColor = Color(0xFFF2F7FA);
const _accentColor = Color(0xFF11738B);
const _textColor = Color(0xFF252B30);
const _mutedColor = Color(0xFF7C878E);
const _deleteColor = Color(0xFFD94B4B);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final CrudService _service = CrudService();
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _tasksStream = _service
      .getTasks();
  final TextEditingController _taskController = TextEditingController();

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  Future<void> _addTask() async {
    final task = _taskController.text.trim();
    if (task.isEmpty) return;

    try {
      await _service.addTask(task);
      _taskController.clear();
    } on FirebaseException catch (error) {
      _showError('Could not add task', error);
    }
  }

  Future<void> _editTask(String id, String currentTask) async {
    var editedTask = currentTask;
    final updatedTask = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit task'),
        content: TextFormField(
          initialValue: currentTask,
          textInputAction: TextInputAction.done,
          onChanged: (value) => editedTask = value,
          onFieldSubmitted: (value) => Navigator.pop(context, value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, editedTask.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (updatedTask == null || updatedTask.trim().isEmpty) return;

    try {
      await _service.updateTask(id, updatedTask.trim());
    } on FirebaseException catch (error) {
      _showError('Could not update task', error);
    }
  }

  Future<void> _deleteTask(String id) async {
    try {
      await _service.deleteTask(id);
    } on FirebaseException catch (error) {
      _showError('Could not delete task', error);
    }
  }

  void _showError(String action, FirebaseException error) {
    if (!mounted) return;
    final details = error.message ?? error.code;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$action: $details')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageColor,
      appBar: AppBar(
        backgroundColor: _pageColor,
        foregroundColor: _textColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 72,
        titleSpacing: 16,
        title: const Text(
          'LabExam2_Felecilda',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: TextField(
                          controller: _taskController,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _addTask(),
                          style: const TextStyle(
                            color: _textColor,
                            fontSize: 14,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Add a new task...',
                            hintStyle: const TextStyle(
                              color: _mutedColor,
                              fontSize: 14,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFEEF1F3),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: _accentColor,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 52,
                      height: 52,
                      child: IconButton.filled(
                        tooltip: 'Add task',
                        onPressed: _addTask,
                        style: IconButton.styleFrom(
                          backgroundColor: _accentColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.add, size: 26),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: _tasksStream,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'Could not load tasks: ${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: _mutedColor),
                          ),
                        );
                      }
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: _accentColor),
                        );
                      }

                      final documents = snapshot.data?.docs ?? [];
                      if (documents.isEmpty) {
                        return const Center(
                          child: Text(
                            'No tasks yet.',
                            style: TextStyle(color: _mutedColor),
                          ),
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: documents.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final document = documents[index];
                          final value = document.data()['task'];
                          final task = value is String ? value : '';

                          return Card(
                            color: _cardColor,
                            elevation: 0,
                            margin: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.only(
                                left: 16,
                                right: 8,
                              ),
                              minVerticalPadding: 8,
                              title: Text(
                                task,
                                style: const TextStyle(
                                  color: _textColor,
                                  fontSize: 14,
                                ),
                              ),
                              trailing: Wrap(
                                children: [
                                  IconButton(
                                    tooltip: 'Edit task',
                                    onPressed: () =>
                                        _editTask(document.id, task),
                                    visualDensity: VisualDensity.compact,
                                    color: _mutedColor,
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete task',
                                    onPressed: () => _deleteTask(document.id),
                                    visualDensity: VisualDensity.compact,
                                    color: _deleteColor,
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
