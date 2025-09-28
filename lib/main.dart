import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:package_tracker/providers/package_provider.dart';
import 'package:package_tracker/screens/home_screen.dart';
import 'package:package_tracker/theme/app_theme.dart';

void main() {
  runApp(const PackageTrackerApp());
}

class PackageTrackerApp extends StatelessWidget {
  const PackageTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PackageProvider()),
      ],
      child: MaterialApp(
        title: 'Package Tracker',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}