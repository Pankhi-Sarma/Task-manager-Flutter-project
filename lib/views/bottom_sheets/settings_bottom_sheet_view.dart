import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taskmanagementapp/services/auth_service.dart';
import 'package:taskmanagementapp/view_models/app_view_model.dart';

class SettingsBottomSheetView extends StatelessWidget {
  const SettingsBottomSheetView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();

    return Consumer<AppViewModel>(builder: (context, viewModel, child) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Color.fromARGB(255, 233, 215, 57),
          title: Text('Settings'),
        ),
        body: Padding(
          padding: EdgeInsets.all(32),
          child: Column(children: [
            Text(
              'Signed In as',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 8),
            Text(
              auth.userEmail ?? 'Guest',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                minimumSize: Size.fromHeight(40),
                shape: StadiumBorder(),
              ),
              icon: Icon(Icons.logout, size: 32),
              label: Text(
                'Sign Out',
                style: TextStyle(fontSize: 24),
              ),
              onPressed: () async {
                await auth.signOut();
                Navigator.of(context).pop();
              },
            ),
          ]),
        ),
      );
    });
  }
}