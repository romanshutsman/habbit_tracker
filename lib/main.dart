import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:habbit_tracker/core/core.dart';
import 'package:habbit_tracker/services/services.dart';
import 'package:habbit_tracker/presentation/screens/shell_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveService().init();
  if (!kIsWeb) {
    await NotificationService().init();
    await NotificationService().requestPermissions();
    await NotificationService().rescheduleAll(HabbitService().getHabbitsSync());
  }

  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appTitle,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: ShellApp(title: AppConstants.appTitle),
    );
  }
}
