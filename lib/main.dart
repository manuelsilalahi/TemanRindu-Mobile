import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import '../config/api.dart';
void main() {
  runApp(const TemanRinduApp());
}

class TemanRinduApp extends StatelessWidget {
  const TemanRinduApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Teman Rindu',
      theme: ThemeData(
        primarySwatch: Colors.pink,
      ),
      home: const SplashScreen(),
    );
  }
}