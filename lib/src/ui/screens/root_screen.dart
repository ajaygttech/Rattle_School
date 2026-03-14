import 'package:flutter/material.dart';
import 'package:rook_academy_ui/src/ui/screens/course_detail_screen.dart';
import 'package:rook_academy_ui/src/ui/screens/home_screen.dart';
import 'package:rook_academy_ui/src/ui/screens/my_learning_screen.dart';
import 'package:rook_academy_ui/src/ui/screens/notification_screen.dart';
import 'package:rook_academy_ui/src/ui/screens/resource_screen.dart';
import 'package:rook_academy_ui/src/ui/screens/webinar_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _index = 0;

  void _goHome() {
    if (_index != 0) {
      setState(() => _index = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _goHome();
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            HomeScreen(
              onOpenCourse: (courseId) {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (routeContext) => CourseDetailScreen(
                      courseId: courseId,
                      onBack: () => Navigator.of(routeContext).pop(),
                    ),
                  ),
                );
              },
              onOpenNotifications: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (routeContext) => NotificationScreen(
                      onBack: () => Navigator.of(routeContext).pop(),
                    ),
                  ),
                );
              },
              onOpenMyCourses: () => setState(() => _index = 1),
            ),
            const MyLearningScreen(),
            const WebinarScreen(),
            const ResourceScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          height: 72,
          backgroundColor: const Color(0xFF071110),
          indicatorColor: const Color(0xFF123C39),
          selectedIndex: _index,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) => setState(() => _index = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'My Courses',
            ),
            NavigationDestination(
              icon: Icon(Icons.videocam_outlined),
              selectedIcon: Icon(Icons.videocam_rounded),
              label: 'Webinar',
            ),
            NavigationDestination(
              icon: Icon(Icons.folder_open_outlined),
              selectedIcon: Icon(Icons.folder_rounded),
              label: 'Resource',
            ),
          ],
        ),
      ),
    );
  }
}
