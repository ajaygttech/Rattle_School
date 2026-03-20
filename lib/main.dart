import 'package:flutter/material.dart';
import 'package:rook_academy_ui/src/auth/controllers/auth_controller.dart';
import 'package:rook_academy_ui/src/auth/services/auth_backend.dart';
import 'package:rook_academy_ui/src/theme/app_theme.dart';
import 'package:rook_academy_ui/src/ui/screens/auth_screen.dart';
import 'package:rook_academy_ui/src/ui/screens/root_screen.dart';
import 'package:rook_academy_ui/src/ui/screens/startup_splash_screen.dart';

void main() {
  runApp(const RookAcademyApp());
}

class RookAcademyApp extends StatefulWidget {
  const RookAcademyApp({super.key});

  @override
  State<RookAcademyApp> createState() => _RookAcademyAppState();
}

class _RookAcademyAppState extends State<RookAcademyApp> {
  late final AuthController _authController;
  bool _isSplashComplete = false;

  @override
  void initState() {
    super.initState();
    _authController = AuthController(AuthBackend());
    _authController.restoreSession();
  }

  @override
  void dispose() {
    _authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ROOK Academy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: ListenableBuilder(
        listenable: _authController,
        builder: (context, _) {
          if (!_isSplashComplete) {
            return StartupSplashScreen(
              onFinished: () {
                if (!mounted) {
                  return;
                }
                setState(() {
                  _isSplashComplete = true;
                });
              },
            );
          }

          if (_authController.isRestoring) {
            return const Scaffold(
              backgroundColor: Color(0xFFF4EFE7),
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }
          return _authController.isAuthenticated
              ? RootScreen(
                  currentUser: _authController.user!,
                  authController: _authController,
                )
              : AuthScreen(controller: _authController);
        },
      ),
    );
  }
}
