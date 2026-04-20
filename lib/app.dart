import 'package:flutter/material.dart';

import 'screens/animated_intro_screen.dart';

class MaizePestApp extends StatelessWidget {
  const MaizePestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MaizeGuard AI',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5FAF3A)),
        useMaterial3: true,
      ),
      home: const AnimatedIntroScreen(),
    );
  }
}