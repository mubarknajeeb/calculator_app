import 'package:flutter/material.dart';
import '../design_system/design_system.dart';
import '../features/calculator/screens/calculator_screen.dart';

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'حاسبة الخولاني برو',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppIdentityTheme.auroraGlow.backgroundColor,
        extensions: const [
          AppIdentityTheme.auroraGlow,
        ],
      ),
      home: const CalculatorScreen(),
    );
  }
}
