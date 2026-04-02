import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:taskmanagementapp/models/task_model.dart';
import 'package:taskmanagementapp/view_models/app_view_model.dart';
import 'package:intl/intl.dart';

class TaskListView extends StatelessWidget {
  const TaskListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppViewModel>(builder: (context, viewModel, child) {
      // Container UI that stays consistent
      Widget listContent;

      if (viewModel.isLoading && viewModel.tasks.isEmpty) {
        listContent = const Center(
          child: CircularProgressIndicator(
            color: Colors.black54,
          ),
        );
      } else if (viewModel.numTasks == 0) {
        listContent = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.task_alt, size: 80, color: Colors.black.withOpacity(0.2)),
            const SizedBox(height: 15),
            const Text("Your task list is empty!", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              _getMotivationQuote(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 20),
            const Text("Tap '+' to start being productive", style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
          ],
        );
      } else {
        listContent = ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemCount: viewModel.filteredTasks.length,
          itemBuilder: (context, index) {
            final task = viewModel.filteredTasks[index];
            // Find the original index in the main tasks list for state updates
            final originalIndex = viewModel.tasks.indexOf(task);
            
            Color priorityColor;
            switch (task.priority) {
              case TaskPriority.high: priorityColor = Colors.red.shade400; break;
              case TaskPriority.medium: priorityColor = Colors.orange.shade400; break;
              case TaskPriority.low: priorityColor = Colors.green.shade400; break;
            }

            return Dismissible(
              key: Key(task.id),
              direction: DismissDirection.horizontal,
              confirmDismiss: (direction) async {
                if (direction == DismissDirection.startToEnd) {
                  // Swipe Right = Toggle Complete
                  HapticFeedback.lightImpact();
                  viewModel.setTaskValue(originalIndex, !task.complete);
                  return false; // Don't actually dismiss the widget
                }
                return true; // Swipe Left = Delete
              },
              onDismissed: (direction) {
                if (direction == DismissDirection.endToStart) {
                  HapticFeedback.mediumImpact();
                  viewModel.deleteTask(originalIndex);
                }
              },
              background: Container(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 20),
                decoration: BoxDecoration(
                  color: task.complete ? Colors.orange.shade400 : Colors.green.shade400,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(task.complete ? Icons.undo : Icons.check, color: Colors.white),
              ),
              secondaryBackground: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: Colors.red.shade400,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              child: InkWell(
                onTap: () => _showTaskDetails(context, task, viewModel, originalIndex),
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor.withOpacity(task.complete ? 0.6 : 1.0),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        offset: const Offset(0, 4),
                        blurRadius: 10,
                      )
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        // Priority Indicator Strip
                        Positioned(
                          left: 0, top: 0, bottom: 0,
                          child: Container(width: 6, color: task.complete ? Colors.grey : priorityColor),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              const SizedBox(width: 8),
                              Checkbox(
                                value: task.complete,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                onChanged: (value) => viewModel.setTaskValue(originalIndex, value!),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      task.title,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        decoration: task.complete ? TextDecoration.lineThrough : null,
                                        color: task.complete ? Colors.grey : Colors.black87,
                                      ),
                                    ),
                                    if (task.description.isNotEmpty)
                                      Text(
                                        task.description.replaceAll('\n', ' '),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                      ),
                                    if (task.dueDate != null)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Row(
                                          children: [
                                            Icon(Icons.access_time, size: 12, color: task.complete ? Colors.grey : Colors.red.shade300),
                                            const SizedBox(width: 4),
                                            Text(
                                              DateFormat('MMM d, yyyy').format(task.dueDate!),
                                              style: TextStyle(fontSize: 11, color: task.complete ? Colors.grey : Colors.red.shade400, fontWeight: FontWeight.w500),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (!task.complete)
                                Icon(Icons.chevron_right, color: Colors.grey.shade400),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }

      return Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Color.fromARGB(255, 245, 232, 58),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: listContent,
      );
    });
  }

  void _showTaskDetails(BuildContext context, Task task, AppViewModel viewModel, int index) {
     showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(task.priority).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _getPriorityColor(task.priority)),
                  ),
                  child: Text(
                    task.priority.name.toUpperCase(),
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _getPriorityColor(task.priority)),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () {
                    viewModel.deleteTask(index);
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(task.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            if (task.description.isNotEmpty) ...[
              const Text("DESCRIPTION", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 5),
              Text(task.description, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 20),
            ],
            if (task.dueDate != null) ...[
              const Text("DUE DATE", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 5),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text(DateFormat('EEEE, MMMM d, yyyy').format(task.dueDate!)),
                ],
              ),
              const SizedBox(height: 25),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: task.complete ? Colors.grey : Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () {
                  viewModel.setTaskValue(index, !task.complete);
                  Navigator.pop(context);
                },
                child: Text(task.complete ? "Mark as Pending" : "Mark as Completed"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high: return Colors.red;
      case TaskPriority.medium: return Colors.orange;
      case TaskPriority.low: return Colors.green;
    }
  }

  String _getMotivationQuote() {
    final quotes = [
      "The way to get started is to quit talking and begin doing.",
      "Your future is created by what you do today, not tomorrow.",
      "Don't count the days, make the days count.",
      "Productivity is being able to do things that you were never able to do before.",
      "Focus on being productive instead of busy.",
      "Small steps lead to big results.",
      "Success is the sum of small efforts, repeated day in and day out."
    ];
    return quotes[DateTime.now().day % quotes.length];
  }
}
