import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

//it just points runApp at your existing HomeScreen, which already has the four required jobs 
//(full open, open with no salary, closed, remote).
void main() {
  runApp(const CareerHubApp());
}

class CareerHubApp extends StatelessWidget {
  const CareerHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CareerHub',
      theme: ThemeData(
        useMaterial3: true,
        // Deliberate seed colour
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00695C)),
      ),
      home: const HomeScreen(),
    );
  }
}