import 'dart:async';
import 'package:flutter/widgets.dart';

/// Non-IO stub for Windows WebView2 when `package:webview_windows` is unavailable.
class WindowsWebViewHelper {
  bool get isInitialized => false;

  Stream<String> get urlStream => const Stream<String>.empty();

  Stream<void> get onNavigationCompleted => const Stream<void>.empty();

  Future<void> initialize() async {
    throw UnsupportedError('Windows WebView is not supported on this platform.');
  }

  Future<void> clearCookiesAndCache() async {}

  Future<String?> executeScript(String script) async => null;

  Future<void> loadUrl(String url) async {}

  Widget buildWebView() {
    return const SizedBox.shrink();
  }

  void dispose() {}
}
