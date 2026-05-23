import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'screens/home_screen.dart';
import 'theme/tactical_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for local message cache
  await Hive.initFlutter();

  // Lock orientation to portrait for stability
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Set status bar to match tactical theme
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: TacticalTheme.background,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(const SanjeevaniMeshApp());
}

class SanjeevaniMeshApp extends StatelessWidget {
  const SanjeevaniMeshApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sanjeevani Mesh',
      debugShowCheckedModeBanner: false,
      theme: TacticalTheme.themeData,
      home: const HomeScreen(),
    );
  }
}
