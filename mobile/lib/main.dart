import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const TransitTrackApp());
}

class TransitTrackApp extends StatelessWidget {
  const TransitTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TransitTrack',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0C2340),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
