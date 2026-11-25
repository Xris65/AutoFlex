import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../storage_service.dart';
import '../utils/error_sanitizer.dart';
import '../utils/windows_webview_helper.dart';
import 'home_screen.dart';
import 'setup_screen.dart';

/// Shows the official booking login page (`my.roomz.io` / `login.roomz.io`)
/// inside a native WebView:
/// - Android / iOS: `webview_flutter`
/// - Windows: `webview_windows` (Edge WebView2)
class LoginScreen extends StatefulWidget {
  final StorageService? storageService;

  @visibleForTesting
  final WindowsWebViewHelper Function()? windowsWebViewFactory;

  const LoginScreen({
    super.key,
    this.storageService,
    this.windowsWebViewFactory,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final StorageService _storage;
  bool _extracting = false;
  bool _windowsReady = false;
  String? _initError;

  static const String _startUrl = 'https://my.roomz.io';

  // Searches localStorage then sessionStorage for any OIDC user object
  static const String _extractJs = r"""
    (function() {
      var stores = [localStorage, sessionStorage];
      for (var s = 0; s < stores.length; s++) {
        var store = stores[s];
        for (var i = 0; i < store.length; i++) {
          var key = store.key(i);
          if (key && key.startsWith('oidc.user')) {
            return store.getItem(key);
          }
        }
      }
      return null;
    })()
  """;

  // Android / iOS controller
  WebViewController? _androidController;

  // Windows controller wrapper
  WindowsWebViewHelper? _windowsHelper;
  StreamSubscription<String>? _windowsUrlSub;
  StreamSubscription<void>? _windowsLoadingSub;
  String _currentWindowsUrl = '';

  bool get _isMobileWebViewPlatform =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  bool get _isWindowsPlatform =>
      defaultTargetPlatform == TargetPlatform.windows;

  static bool _isOfficialAuthHost(String url) {
    final Uri? uri = Uri.tryParse(url);
    return uri != null &&
        uri.scheme == 'https' &&
        (uri.host == 'my.roomz.io' || uri.host.endsWith('.roomz.io'));
  }

  @override
  void initState() {
    super.initState();
    _storage = widget.storageService ?? StorageService();
    _initPlatformWebView();
  }

  void _initPlatformWebView() {
    if (_isMobileWebViewPlatform) {
      unawaited(_initAndroid());
    } else if (_isWindowsPlatform) {
      unawaited(_initWindows());
    }
  }

  Future<void> _retryInit() async {
    await _windowsUrlSub?.cancel();
    await _windowsLoadingSub?.cancel();
    _windowsUrlSub = null;
    _windowsLoadingSub = null;
    _windowsHelper?.dispose();
    _windowsHelper = null;
    _androidController = null;

    if (!mounted) return;
    setState(() {
      _initError = null;
      _windowsReady = false;
      _extracting = false;
    });
    _initPlatformWebView();
  }

  Future<void> _initAndroid() async {
    try {
      // Clear cookies before instantiating controller to prevent auto-login
      await WebViewCookieManager().clearCookies();

      final WebViewController controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageFinished: _onPageFinishedAndroid,
          ),
        );

      _androidController = controller;
      await controller.clearCache();
      await controller.clearLocalStorage();
      await controller.loadRequest(Uri.parse(_startUrl));

      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        setState(() {
          _androidController = null;
          _initError = ErrorSanitizer.sanitize(
            e,
            fallback:
                "Impossible d'initialiser la vue de connexion.",
          );
        });
      }
    }
  }

  Future<void> _initWindows() async {
    final WindowsWebViewHelper helper =
        widget.windowsWebViewFactory?.call() ?? WindowsWebViewHelper();
    _windowsHelper = helper;
    try {
      await helper.initialize();

      // Clear cookies and cache for Windows to prevent auto-login
      try {
        await helper.clearCookiesAndCache();
      } catch (_) {}

      // Track current URL locally so we don't subscribe to the stream multiple times
      await _windowsUrlSub?.cancel();
      _windowsUrlSub = helper.urlStream.listen((String url) {
        _currentWindowsUrl = url;
      });

      // Trigger extraction when a page finishes loading on a verified auth host
      await _windowsLoadingSub?.cancel();
      _windowsLoadingSub = helper.onNavigationCompleted.listen((void _) {
        if (_isOfficialAuthHost(_currentWindowsUrl)) {
          _tryExtract(() => helper.executeScript(_extractJs));
        }
      });

      await helper.loadUrl(_startUrl);
      if (mounted) {
        setState(() => _windowsReady = true);
      }
    } catch (e) {
      await _windowsUrlSub?.cancel();
      await _windowsLoadingSub?.cancel();
      _windowsUrlSub = null;
      _windowsLoadingSub = null;
      helper.dispose();
      _windowsHelper = null;
      if (!mounted) return;
      setState(() {
        _windowsReady = false;
        _initError = ErrorSanitizer.sanitize(
          e,
          fallback:
              'Edge WebView2 est indisponible. Vérifiez que Microsoft Edge WebView2 Runtime est installé puis réessayez.',
        );
      });
    }
  }

  // ── Token extraction ──────────────────────────────────────────────────────

  Future<void> _onPageFinishedAndroid(String url) async {
    final WebViewController? controller = _androidController;
    if (!_isOfficialAuthHost(url) || controller == null) return;
    await _tryExtract(() async {
      final Object result =
          await controller.runJavaScriptReturningResult(_extractJs);
      return result.toString();
    });
  }

  /// Shared extraction logic with retry: waits up to 5 × 1s for the OIDC
  /// library to write the token into localStorage after the redirect.
  Future<void> _tryExtract(Future<String?> Function() readFn) async {
    if (_extracting) return;
    if (mounted) setState(() => _extracting = true);

    for (int attempt = 0; attempt < 5; attempt++) {
      // Give the OIDC library a moment to write to localStorage
      await Future<void>.delayed(const Duration(seconds: 1));

      final String? raw = await readFn();
      if (raw == null ||
          raw == 'null' ||
          raw.trim().isEmpty ||
          raw == 'undefined') {
        continue; // not ready yet, retry
      }

      try {
        final String trimmed = raw.trim();
        // Result may arrive as a JS-quoted string — unwrap one level if needed
        final Object? outerDecoded =
            trimmed.startsWith('"') ? jsonDecode(trimmed) : trimmed;
        final String cleaned =
            outerDecoded is String ? outerDecoded : trimmed;
        final Object? decodedObj = jsonDecode(cleaned);
        if (decodedObj is! Map<dynamic, dynamic>) continue;
        final Map<String, dynamic> oidcUser =
            Map<String, dynamic>.from(decodedObj);

        final String? refreshToken = oidcUser['refresh_token']?.toString();
        final String? accessToken = oidcUser['access_token']?.toString();

        if (refreshToken == null ||
            refreshToken.isEmpty ||
            accessToken == null ||
            accessToken.isEmpty) {
          continue;
        }

        await _storage.saveRefreshToken(refreshToken);

        if (!mounted) return;
        final String? currentWsId = await _storage.getWorkspaceId();
        if (!mounted) return;
        if (currentWsId != null && currentWsId.isNotEmpty) {
          Navigator.of(context).pushReplacement<void, void>(
            MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
          );
        } else {
          Navigator.of(context).pushReplacement<void, void>(
            MaterialPageRoute<void>(
              builder: (_) => SetupScreen(accessToken: accessToken),
            ),
          );
        }
        return; // success
      } catch (_) {
        continue;
      }
    }

    // All retries exhausted — let user keep browsing
    if (mounted) setState(() => _extracting = false);
  }

  @override
  void dispose() {
    _windowsUrlSub?.cancel();
    _windowsLoadingSub?.cancel();
    _windowsHelper?.dispose();
    super.dispose();
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connexion à votre compte'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_initError != null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 56,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Connexion impossible',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _initError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.75),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'La connexion s\'effectue uniquement via la page officielle login.roomz.io dans la WebView intégrée.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      key: const ValueKey<String>('login_retry_button'),
                      onPressed: _retryInit,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (_isMobileWebViewPlatform) {
      if (_androidController == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return WebViewWidget(controller: _androidController!);
    }

    if (_isWindowsPlatform) {
      return _windowsReady && _windowsHelper != null
          ? _windowsHelper!.buildWebView()
          : const Center(child: CircularProgressIndicator());
    }

    // Unsupported platform fallback
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.warning_amber_rounded, size: 64, color: Colors.orange),
            SizedBox(height: 16),
            Text('Plateforme non supportée.', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text(
              'Utilisez Android ou Windows.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
