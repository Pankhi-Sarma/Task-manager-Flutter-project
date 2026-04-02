import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taskmanagementapp/models/task_model.dart';
import 'package:taskmanagementapp/view_models/app_view_model.dart';

class TaskSearchView extends StatelessWidget {
  const TaskSearchView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppViewModel>(
      builder: (context, viewModel, child) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            children: [
              // Search Bar
              TextField(
                onChanged: (value) => viewModel.updateSearchQuery(value),
                decoration: InputDecoration(
                  hintText: "Search tasks...",
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip(
                      context,
                      "All",
                      viewModel.filterPriority == null,
                      () => viewModel.setPriorityFilter(null),
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      context,
                      "🔥 High",
                      viewModel.filterPriority == TaskPriority.high,
                      () => viewModel.setPriorityFilter(TaskPriority.high),
                      activeColor: Colors.red.shade400,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      context,
                      "⚡ Medium",
                      viewModel.filterPriority == TaskPriority.medium,
                      () => viewModel.setPriorityFilter(TaskPriority.medium),
                      activeColor: Colors.orange.shade400,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      context,
                      "🌱 Low",
                      viewModel.filterPriority == TaskPriority.low,
                      () => viewModel.setPriorityFilter(TaskPriority.low),
                      activeColor: Colors.green.shade400,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(BuildContext context, String label, bool isSelected, VoidCallback onTap, {Color? activeColor}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? (activeColor ?? Colors.black87) : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            if (!isSelected)
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                offset: const Offset(0, 2),
                blurRadius: 4,
              )
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
