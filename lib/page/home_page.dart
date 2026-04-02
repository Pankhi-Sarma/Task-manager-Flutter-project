import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taskmanagementapp/services/auth_service.dart';
import 'package:taskmanagementapp/views/add_task_view.dart';
import 'package:taskmanagementapp/views/header_view.dart';
import 'package:taskmanagementapp/views/task_info_view.dart';
import 'package:taskmanagementapp/views/task_list_view.dart';
import 'package:taskmanagementapp/views/task_search_view.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Center(
          child: Text(
            'TASKY',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
        ),
        backgroundColor: Color.fromARGB(255, 245, 232, 58),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(flex: 2, child: HeaderView()),
            Expanded(flex: 3, child: TaskInfoView()),
            const TaskSearchView(),
            const SizedBox(height: 15),
            Expanded(flex: 12, child: TaskListView()),
          ],
        ),
      ),
      floatingActionButton: const AddTaskView(),
    );
  }
}
