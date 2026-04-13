import 'package:flutter/material.dart';
import 'views/splash_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // build main app widget with dark theme and splash screen entry point
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '42 Companion',
      theme: ThemeData.dark(useMaterial3: true),
      home: const SplashScreen(),
    );
  }
}
