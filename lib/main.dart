import 'package:flutter/material.dart';
import 'package:taskmanagementapp/onboarding_screen.dart';
import 'package:taskmanagementapp/page/home_page.dart';
import 'package:taskmanagementapp/services/auth_service.dart';
import 'package:taskmanagementapp/utils.dart';
import 'package:taskmanagementapp/view_models/app_view_model.dart';
import 'package:taskmanagementapp/views/splash.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authService = AuthService();
  await authService.init(); // restore persisted session
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authService),
        ChangeNotifierProvider(create: (_) => AppViewModel()),
      ],
      child: MyApp(),
    ),
  );
}

final navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MaterialApp(
        scaffoldMessengerKey: Utils.messengerKey,
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'Tasky',
        theme: ThemeData(
          primarySwatch: Colors.amber,
          scaffoldBackgroundColor: Colors.grey.shade100,
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          primarySwatch: Colors.amber,
          scaffoldBackgroundColor: const Color(0xFF121212),
          useMaterial3: true,
        ),
        themeMode: ThemeMode.system,
        home: const Splash(),
      );
}

class MainPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    if (auth.isLoggedIn) {
      return const HomePage();
    } else {
      return Onboarding();
    }
  }
}
