import 'dart:async';

import 'package:flutter/services.dart';

class ScreenCaptureService {
  ScreenCaptureService._();

  static final ScreenCaptureService instance = ScreenCaptureService._();

  static const MethodChannel _methodChannel = MethodChannel(
    'rook/screen_capture/methods',
  );
  static const EventChannel _eventChannel = EventChannel(
    'rook/screen_capture/events',
  );

  Stream<bool>? _stream;

  Future<bool> isCaptured() async {
    try {
      final result = await _methodChannel.invokeMethod<bool>('isCaptured');
      return result ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Stream<bool> captureStream() {
    return _stream ??= _eventChannel
        .receiveBroadcastStream()
        .map((event) => event == true)
        .handleError((_) => false);
  }
}
