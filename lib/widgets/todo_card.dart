import 'package:flutter/material.dart';

import '../models/todo_model.dart';
import '../utils/app_colors.dart';

class TodoCard extends StatelessWidget {
  final TodoModel todo;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TodoCard({
    super.key,
    required this.todo,
    required this.onTap,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Checkbox(
                  value: todo.completed,
                  activeColor: AppColors.green,
                  onChanged: (_) => onToggle(),
                ),

                Expanded(
                  child: Text(
                    todo.todo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      decoration: todo.completed
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      color: todo.completed ? AppColors.grey : AppColors.dark,
                    ),
                  ),
                ),

                // Details Button
                IconButton(
                  tooltip: 'View Details',
                  onPressed: onTap,
                  icon: const Icon(
                    Icons.visibility_outlined,
                    color: Colors.teal,
                    size: 20,
                  ),
                ),

                // Edit Button
                IconButton(
                  tooltip: 'Edit Task',
                  onPressed: onEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),

                // Delete Button
                IconButton(
                  tooltip: 'Delete Task',
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.red,
                    size: 20,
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
