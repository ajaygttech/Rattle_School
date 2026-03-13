import 'package:flutter/material.dart';
import 'package:rook_academy_ui/src/theme/app_theme.dart';
import 'package:rook_academy_ui/src/ui/screens/root_screen.dart';

void main() {
  runApp(const RookAcademyApp());
}

class RookAcademyApp extends StatelessWidget {
  const RookAcademyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ROOK Academy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const RootScreen(),
    );
  }
}
