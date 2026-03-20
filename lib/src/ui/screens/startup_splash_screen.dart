import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class StartupSplashScreen extends StatefulWidget {
  const StartupSplashScreen({
    super.key,
    required this.onFinished,
  });

  final VoidCallback onFinished;

  @override
  State<StartupSplashScreen> createState() => _StartupSplashScreenState();
}

class _StartupSplashScreenState extends State<StartupSplashScreen> {
  late final VideoPlayerController _controller;
  bool _hasCompleted = false;
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset('assets/videos/rattle_mobile.mp4')
      ..setLooping(false);
    unawaited(_initializeVideo());
  }

  Future<void> _initializeVideo() async {
    try {
      await _controller.initialize();
      await _controller.play();
      _controller.addListener(_handlePlaybackUpdate);
      if (mounted) {
        setState(() {
          _isReady = true;
        });
      }
    } catch (_) {
      _finish();
    }
  }

  void _handlePlaybackUpdate() {
    if (!_controller.value.isInitialized) {
      return;
    }

    final position = _controller.value.position;
    final duration = _controller.value.duration;
    if (duration > Duration.zero && position >= duration) {
      _finish();
    }
  }

  void _finish() {
    if (_hasCompleted) {
      return;
    }
    _hasCompleted = true;
    widget.onFinished();
  }

  @override
  void dispose() {
    _controller.removeListener(_handlePlaybackUpdate);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: _isReady
            ? SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller.value.size.width,
                    height: _controller.value.size.height,
                    child: VideoPlayer(_controller),
                  ),
                ),
              )
            : const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
      ),
    );
  }
}
