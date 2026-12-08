import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/todo_model.dart';
import '../providers/todo_provider.dart';
import '../utils/app_colors.dart';
import '../widgets/stat_card.dart';
import '../widgets/todo_card.dart';

import 'add_edit_todo_screen.dart';
import 'todo_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void openAddScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddEditTodoScreen()),
    );
  }

  void openDetailScreen(BuildContext context, TodoModel todo) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TodoDetailScreen(todo: todo)),
    );
  }

  void openEditScreen(BuildContext context, TodoModel todo) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEditTodoScreen(todo: todo)),
    );
  }

  Future<void> confirmDelete(BuildContext context, TodoModel todo) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Task?'),
        content: Text('Delete "${todo.todo}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    try {
      await context.read<TodoProvider>().deleteTodo(todo.id);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task deleted successfully')),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Tasks',
          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.dark),
        ),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: () {
              context.read<TodoProvider>().fetchTodos();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openAddScreen(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),

      body: Consumer<TodoProvider>(
        builder: (context, provider, child) {
          // Loading state
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // Error state
          if (provider.errorMessage != null && provider.todos.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, size: 50, color: AppColors.grey),
                    const SizedBox(height: 12),
                    Text(provider.errorMessage!, textAlign: TextAlign.center),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: provider.fetchTodos,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          // Empty state
          if (provider.todos.isEmpty) {
            return const Center(
              child: Text(
                'No tasks available.\nAdd your first task!',
                textAlign: TextAlign.center,
              ),
            );
          }

          // Main dashboard
          return RefreshIndicator(
            onRefresh: provider.fetchTodos,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
              children: [
                // Dashboard header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Stay productive!',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${provider.completedTodos} of '
                        '${provider.totalTodos} tasks completed',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: provider.totalTodos == 0
                              ? 0
                              : provider.completedTodos / provider.totalTodos,
                          minHeight: 9,
                          backgroundColor: Colors.white30,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Statistics
                Row(
                  children: [
                    StatCard(
                      title: 'Total',
                      count: provider.totalTodos,
                      icon: Icons.checklist,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    StatCard(
                      title: 'Completed',
                      count: provider.completedTodos,
                      icon: Icons.check_circle_outline,
                      color: AppColors.green,
                    ),
                    const SizedBox(width: 8),
                    StatCard(
                      title: 'Pending',
                      count: provider.pendingTodos,
                      icon: Icons.pending_actions,
                      color: AppColors.orange,
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                const Text(
                  'Your Tasks',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),

                const SizedBox(height: 15),

                // Todo list
                ...provider.todos.map(
                  (todo) => TodoCard(
                    todo: todo,

                    // Open Detail Screen
                    onTap: () {
                      openDetailScreen(context, todo);
                    },

                    // Toggle status
                    onToggle: () async {
                      try {
                        await context.read<TodoProvider>().toggleTodo(todo);
                      } catch (e) {
                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Update failed: $e')),
                        );
                      }
                    },

                    // Edit Todo
                    onEdit: () {
                      openEditScreen(context, todo);
                    },

                    // Delete Todo
                    onDelete: () {
                      confirmDelete(context, todo);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
