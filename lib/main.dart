import 'package:flutter/material.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppController.instance.load();
  runApp(const FlowApp());
}

class FlowApp extends StatelessWidget {
  const FlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = AppController.instance;
    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) {
        return MaterialApp(
          title: 'Flow — SSC & HSC Study Planner',
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(),
          darkTheme: buildDarkTheme(),
          themeMode: ctrl.themeMode,
          home: const SplashScreen(),
        );
      },
    );
  }
}
