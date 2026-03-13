import 'package:flutter/material.dart';
import 'package:rook_academy_ui/src/ui/screens/course_detail_screen.dart';
import 'package:rook_academy_ui/src/ui/screens/home_screen.dart';
import 'package:rook_academy_ui/src/ui/screens/notification_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _index = 1;

  void _goHome() {
    if (_index != 1) {
      setState(() => _index = 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == 1,
      onPopInvoked: (didPop) {
        if (didPop) return;
        _goHome();
      },
      child: IndexedStack(
        index: _index,
        children: [
          CourseDetailScreen(
            onBack: _goHome,
          ),
          HomeScreen(
            onOpenCourse: () => setState(() => _index = 0),
            onOpenNotifications: () => setState(() => _index = 2),
          ),
          NotificationScreen(
            onBack: _goHome,
          ),
        ],
      ),
    );
  }
}
