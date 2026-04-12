import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/database_service.dart';
import 'app_theme.dart';
import 'screens/lock_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await DatabaseService.init();
  await DatabaseService.addSampleData();
  await DatabaseService.loadServerUrl();
  runApp(const FreundschaftsManagerApp());
}

class FreundschaftsManagerApp extends StatelessWidget {
  const FreundschaftsManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Freundschafts-Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const LockScreen(),
    );
  }
}
