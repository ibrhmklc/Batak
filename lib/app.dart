import 'package:batak/ui/screens/home_screen.dart';
import 'package:batak/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';

class BatakApp extends StatelessWidget {
  const BatakApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Batak',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomeScreen(),
    );
  }
}
