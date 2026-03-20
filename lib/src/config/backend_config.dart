import 'package:flutter/foundation.dart';

class BackendConfig {
  const BackendConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static String get baseUrl {
    final urls = candidateBaseUrls;
    return urls.first;
  }

  static List<String> get candidateBaseUrls {
    final defaults = _defaultBaseUrls;
    if (apiBaseUrl.isEmpty) {
      return defaults;
    }

    final preferred = _splitConfiguredUrls(apiBaseUrl)
        .expand(_expandPreferredUrl)
        .toList();
    return _dedupe([...preferred, ...defaults]);
  }

  static List<String> get _defaultBaseUrls {
    if (kIsWeb) {
      return const ['http://localhost:5000'];
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return const [
          'http://127.0.0.1:5000',
          'http://10.0.2.2:5000',
          'http://localhost:5000',
        ];
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
      case TargetPlatform.fuchsia:
        return const ['http://127.0.0.1:5000', 'http://localhost:5000'];
    }
  }

  static List<String> _splitConfiguredUrls(String raw) {
    return raw
        .split(RegExp(r'[\s,;]+'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  static List<String> _expandPreferredUrl(String rawUrl) {
    final normalized = rawUrl.trim();
    if (normalized.isEmpty) {
      return const [];
    }

    final uri = Uri.tryParse(normalized);
    if (uri == null || uri.host.isEmpty) {
      return [normalized];
    }

    if (kIsWeb) {
      return [normalized];
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final urls = <String>[normalized];
        if (_isLoopbackHost(uri.host)) {
          urls.add(_replaceHost(uri, '10.0.2.2'));
          urls.add(_replaceHost(uri, 'localhost'));
        }
        return _dedupe(urls);
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
      case TargetPlatform.fuchsia:
        return [normalized];
    }
  }

  static bool _isLoopbackHost(String host) {
    return host == '127.0.0.1' || host == 'localhost';
  }

  static String _replaceHost(Uri uri, String host) {
    return uri.replace(host: host).toString();
  }

  static List<String> _dedupe(List<String> urls) {
    final seen = <String>{};
    final unique = <String>[];
    for (final url in urls) {
      if (seen.add(url)) {
        unique.add(url);
      }
    }
    return unique;
  }

  static String get connectionHelp {
    if (kIsWeb) {
      return 'Make sure the backend is running on the same host as the web app.';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'Android emulator uses 10.0.2.2. For a real phone, keep the phone and computer on the same Wi-Fi, keep the backend running on 0.0.0.0:5000, and start Flutter with '
            '--dart-define=API_BASE_URL=http://<your-computer-lan-ip>:5000. '
            'If the phone is USB-connected with adb, you can also use adb reverse tcp:5000 tcp:5000.';
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
      case TargetPlatform.fuchsia:
        return 'Make sure the backend is running on port 5000.';
    }
  }
}
