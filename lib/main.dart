import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/database_service.dart';
import 'app_theme.dart';
import 'screens/lock_screen.dart';
import 'screens/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await DatabaseService.init();
  await DatabaseService.addSampleData();
  await DatabaseService.loadServerUrl();
  final prefs = await SharedPreferences.getInstance();
  final onboardingDone = prefs.getBool('onboarding_done') ?? false;
  runApp(FreundschaftsManagerApp(showOnboarding: !onboardingDone));
}

class FreundschaftsManagerApp extends StatelessWidget {
  final bool showOnboarding;
  const FreundschaftsManagerApp({super.key, required this.showOnboarding});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Freundschafts-Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: showOnboarding ? const OnboardingScreen() : const LockScreen(),
    );
  }
}
