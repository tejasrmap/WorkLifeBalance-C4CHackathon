import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MindBalance());
}

class MindBalance extends StatelessWidget {
  const MindBalance({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'sans',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4CB5AE),
          brightness: Brightness.light,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}