import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taskmanagementapp/view_models/app_view_model.dart';
import '../../models/task_model.dart';

class AddTaskBottomSheetView extends StatefulWidget {
  const AddTaskBottomSheetView({super.key});

  @override
  State<AddTaskBottomSheetView> createState() => _AddTaskBottomSheetViewState();
}

class _AddTaskBottomSheetViewState extends State<AddTaskBottomSheetView> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  TaskPriority selectedPriority = TaskPriority.medium;
  DateTime? selectedDate;

  @override
  void dispose() {
    titleController.dispose();
    descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppViewModel>(builder: (context, viewModel, child) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Create New Task",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: viewModel.clrLvl4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              // Title Field
              TextField(
                controller: titleController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: "What needs to be done?",
                  filled: true,
                  fillColor: viewModel.clrLvl2,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: TextStyle(color: viewModel.clrLvl4),
              ),
              const SizedBox(height: 12),
              // Description Field
              TextField(
                controller: descController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: "Add details...",
                  filled: true,
                  fillColor: viewModel.clrLvl2,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: TextStyle(color: viewModel.clrLvl4, fontSize: 14),
              ),
              const SizedBox(height: 20),
              // Priority Selection
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Priority:", style: TextStyle(color: viewModel.clrLvl4, fontWeight: FontWeight.bold)),
                  ToggleButtons(
                    isSelected: [
                      selectedPriority == TaskPriority.high,
                      selectedPriority == TaskPriority.medium,
                      selectedPriority == TaskPriority.low,
                    ],
                    onPressed: (index) {
                      setState(() {
                        selectedPriority = TaskPriority.values[index];
                      });
                    },
                    borderRadius: BorderRadius.circular(10),
                    selectedColor: Colors.white,
                    fillColor: selectedPriority == TaskPriority.high 
                        ? Colors.red.shade400 
                        : selectedPriority == TaskPriority.medium 
                            ? Colors.orange.shade400 
                            : Colors.green.shade400,
                    constraints: const BoxConstraints(minHeight: 35, minWidth: 70),
                    children: const [
                      Text("High"),
                      Text("Med"),
                      Text("Low"),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Date Picker
              InkWell(
                onTap: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2101),
                  );
                  if (picked != null) setState(() => selectedDate = picked);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
                  decoration: BoxDecoration(
                    color: viewModel.clrLvl2,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today, size: 18, color: viewModel.clrLvl4),
                      const SizedBox(width: 10),
                      Text(
                        selectedDate == null 
                            ? "Set Due Date" 
                            : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                        style: TextStyle(color: viewModel.clrLvl4),
                      ),
                      const Spacer(),
                      if (selectedDate != null)
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => setState(() => selectedDate = null),
                        )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              // Create Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromARGB(255, 233, 215, 57),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () {
                  if (titleController.text.isNotEmpty) {
                    Task newTask = Task(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      title: titleController.text,
                      description: descController.text,
                      priority: selectedPriority,
                      dueDate: selectedDate,
                      createdAt: DateTime.now(),
                    );
                    viewModel.addTask(newTask);
                    Navigator.of(context).pop();
                  }
                },
                child: const Text("Create Task", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      );
    });
  }
}
