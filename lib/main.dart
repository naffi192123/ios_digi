import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Set status bar styles
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  ));
  runApp(const LungSenseApp());
}

class LungSenseApp extends StatelessWidget {
  const LungSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LungSense',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A), // Premium Slate/Dark Blue
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF06B6D4), // Premium Cyan
          secondary: Color(0xFF3B82F6), // Deep Blue
          surface: Color(0xFF1E293B), // Soft Slate
          onPrimary: Colors.white,
        ),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

/// A Premium Animated Splash Screen that also requests necessary permissions.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _animationController.forward();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Wait for splash animation to display
    await Future.delayed(const Duration(milliseconds: 2500));

    // Proactively request permissions needed for LungSense AI analysis
    await _requestPermissions();

    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const WebViewScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    }
  }

  Future<void> _requestPermissions() async {
    // Request Microphone, Camera, and Storage Permissions
    // These are required for cough acoustics and clinical imaging upload
    Map<Permission, PermissionStatus> statuses = await [
      Permission.microphone,
      Permission.camera,
      Permission.photos,
    ].request();

    // Log the permission statuses for debugging
    debugPrint('Microphone Permission: ${statuses[Permission.microphone]}');
    debugPrint('Camera Permission: ${statuses[Permission.camera]}');
    debugPrint('Photos Permission: ${statuses[Permission.photos]}');
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0F172A), // Deep Slate
              Color(0xFF020617), // Deepest Indigo/Black
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Premium Animated Logo Icon
              AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Opacity(
                      opacity: _fadeAnimation.value,
                      child: child,
                    ),
                  );
                },
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [
                        Color(0xFF06B6D4), // Cyan
                        Color(0xFF3B82F6), // Blue
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF06B6D4).withValues(alpha: 0.3),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.settings_voice_rounded, // Symbolizing Voice/Cough diagnostics
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 35),
              // App Title
              AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return Opacity(
                    opacity: _fadeAnimation.value,
                    child: child,
                  );
                },
                child: Column(
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFF06B6D4), Color(0xFF3B82F6)],
                      ).createShader(bounds),
                      child: const Text(
                        'LUNGSENSE',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3.0,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'AI-Powered Respiratory Health Platform',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white54,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 60),
              // Premium Wave Loading Spinner
              const SpinKitWave(
                color: Color(0xFF06B6D4),
                size: 35.0,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The main application screen that embeds the WebView.
class WebViewScreen extends StatefulWidget {
  const WebViewScreen({super.key});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  InAppWebViewController? _webViewController;
  late final PullToRefreshController _pullToRefreshController;
  int _loadingProgress = 0;
  bool _isLoading = true;
  bool _isOffline = false;
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  final String _targetUrl = 'https://lungsense.ai';

  // Base WebView Options including Custom User Agent and Popups support
  late final InAppWebViewSettings _webViewSettings;

  @override
  void initState() {
    super.initState();
    _initSettings();
    _initPullToRefresh();
    _checkConnectivity();
    _monitorConnectivity();
  }

  void _initSettings() {
    _webViewSettings = InAppWebViewSettings(
      javaScriptEnabled: true,
      useShouldOverrideUrlLoading: true,
      mediaPlaybackRequiresUserGesture: false,
      allowsInlineMediaPlayback: true,
      
      // CRITICAL FOR GOOGLE SIGN-IN POPUPS & PERSISTENT AUTH STATE:
      supportMultipleWindows: true, 
      javaScriptCanOpenWindowsAutomatically: true,
      thirdPartyCookiesEnabled: true,
      domStorageEnabled: true,
      databaseEnabled: true,
      
      // Bypasses disallowed_useragent checks on Google Sign-In
      userAgent: Platform.isAndroid
          ? 'Mozilla/5.0 (Linux; Android 13; SM-S901B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36'
          : 'Mozilla/5.0 (iPhone; CPU iPhone OS 16_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.6 Mobile/15E148 Safari/604.1',
    );
  }

  void _initPullToRefresh() {
    _pullToRefreshController = PullToRefreshController(
      settings: PullToRefreshSettings(
        color: const Color(0xFF06B6D4),
        backgroundColor: const Color(0xFF1E293B),
      ),
      onRefresh: () async {
        if (Platform.isAndroid) {
          _webViewController?.reload();
        } else if (Platform.isIOS) {
          _webViewController?.loadUrl(urlRequest: URLRequest(url: await _webViewController?.getUrl()));
        }
      },
    );
  }

  // Initial connection check
  Future<void> _checkConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    _updateConnectionStatus(results);
  }

  // Subscribe to connectivity changes
  void _monitorConnectivity() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((results) {
      _updateConnectionStatus(results);
    });
  }

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    bool hasConnection = results.any((result) => result != ConnectivityResult.none);
    setState(() {
      _isOffline = !hasConnection;
    });

    if (hasConnection && _isOffline) {
      _reloadWebView();
    }
  }

  void _reloadWebView() {
    setState(() {
      _isOffline = false;
      _isLoading = true;
    });
    _webViewController?.loadUrl(urlRequest: URLRequest(url: WebUri(_targetUrl)));
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;
        if (_webViewController != null && await _webViewController!.canGoBack()) {
          await _webViewController!.goBack();
        } else {
          if (context.mounted) {
            SystemNavigator.pop();
          }
        }
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              // Pull to Refresh InAppWebview container
              InAppWebView(
                initialUrlRequest: URLRequest(url: WebUri(_targetUrl)),
                initialSettings: _webViewSettings,
                pullToRefreshController: _pullToRefreshController,
                onWebViewCreated: (controller) {
                  _webViewController = controller;
                },
                onLoadStart: (controller, url) {
                  setState(() {
                    _isLoading = true;
                  });
                },
                onLoadStop: (controller, url) async {
                  _pullToRefreshController.endRefreshing();
                  setState(() {
                    _isLoading = false;
                    _loadingProgress = 0;
                  });
                },
                onProgressChanged: (controller, progress) {
                  setState(() {
                    _loadingProgress = progress;
                    if (progress == 100) {
                      _isLoading = false;
                    }
                  });
                },
                onReceivedError: (controller, request, error) {
                  debugPrint("WebView Load Error: ${error.description} (URL: ${request.url})");
                  // Exclude cancel errors or subresource failures from triggering the offline screen
                  final isMainFrame = request.isForMainFrame ?? true;
                  if (isMainFrame && error.type != WebResourceErrorType.CANCELLED) {
                    setState(() {
                      _isOffline = true;
                      _isLoading = false;
                    });
                  }
                },
                onPermissionRequest: (controller, request) async {
                  // Grants microphone, camera, and device permission requests dynamically
                  return PermissionResponse(
                    resources: request.resources,
                    action: PermissionResponseAction.GRANT,
                  );
                },
                onConsoleMessage: (controller, consoleMessage) {
                  debugPrint("Main WebView Console [${consoleMessage.messageLevel}]: ${consoleMessage.message}");
                },
                
                // POPUP / MULTIPLE WINDOWS HANDLER
                // This is what intercepts window.open() or target="_blank" and displays it in a Dialog
                onCreateWindow: (controller, createWindowAction) async {
                  debugPrint("Interception window.open() popup request");
                  showDialog(
                    context: context,
                    barrierDismissible: true,
                    builder: (context) {
                      return Dialog(
                        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 30),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        backgroundColor: const Color(0xFF0F172A),
                        child: SizedBox(
                          width: double.maxFinite,
                          height: MediaQuery.of(context).size.height * 0.8,
                          child: Column(
                            children: [
                              // Top Bar with Close Button
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(left: 8.0),
                                      child: Text(
                                        'Google Authentication',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.close_rounded, color: Colors.white70),
                                      onPressed: () => Navigator.pop(context),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 1, color: Colors.white12),
                              // Popup InAppWebView Instance
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    bottomLeft: Radius.circular(16),
                                    bottomRight: Radius.circular(16),
                                  ),
                                  child: InAppWebView(
                                    windowId: createWindowAction.windowId, // Load from system window
                                    initialSettings: InAppWebViewSettings(
                                      javaScriptEnabled: true,
                                      supportMultipleWindows: true,
                                      thirdPartyCookiesEnabled: true,
                                      domStorageEnabled: true,
                                      databaseEnabled: true,
                                      javaScriptCanOpenWindowsAutomatically: true,
                                      userAgent: Platform.isAndroid
                                          ? 'Mozilla/5.0 (Linux; Android 13; SM-S901B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36'
                                          : 'Mozilla/5.0 (iPhone; CPU iPhone OS 16_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.6 Mobile/15E148 Safari/604.1',
                                    ),
                                    onConsoleMessage: (popupController, consoleMessage) {
                                      debugPrint("Popup WebView Console [${consoleMessage.messageLevel}]: ${consoleMessage.message}");
                                    },
                                    onLoadStart: (popupController, url) {
                                      debugPrint("Popup WebView Loading Start: $url");
                                    },
                                    onLoadStop: (popupController, url) async {
                                      debugPrint("Popup WebView Loading Stop: $url");
                                      if (url != null) {
                                        String urlString = url.toString();
                                        // DUAL SAFETY FALLBACK: If we land on the Firebase Auth completion handler,
                                        // or return back to lungsense.ai dashboard, and the window close hasn't fired yet,
                                        // we close the dialog manually after 1.5 seconds so the user is not stuck on a blank screen.
                                        if (urlString.contains('__/auth/handler') || 
                                            urlString.contains('firebaseapp.com/__/auth') ||
                                            (urlString.contains('lungsense.ai') && !urlString.contains('google'))) {
                                          debugPrint("Auth completion landing page detected, setting safety timer to close popup dialog...");
                                          Future.delayed(const Duration(milliseconds: 10000), () {
                                            if (context.mounted) {
                                              if (Navigator.canPop(context)) {
                                                debugPrint("Closing popup dialog via safety timer.");
                                                Navigator.pop(context);
                                              }
                                            }
                                          });
                                        }
                                      }
                                    },
                                    onCloseWindow: (popupController) {
                                      debugPrint("Closing Google Authentication Dialog via onCloseWindow");
                                      if (Navigator.canPop(context)) {
                                        Navigator.pop(context);
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                  return true; // We handled window creation
                },
              ),

              // Premium Top Progress Bar (Gradient Cyan/Blue)
              if (_isLoading && _loadingProgress > 0 && _loadingProgress < 100)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 3.5,
                  child: LinearProgressIndicator(
                    value: _loadingProgress / 100.0,
                    backgroundColor: Colors.transparent,
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF06B6D4)),
                  ),
                ),

              // Full Screen Spinner when first loading
              if (_isLoading && _loadingProgress == 0)
                Container(
                  color: const Color(0xFF0F172A),
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SpinKitDoubleBounce(
                          color: Color(0xFF06B6D4),
                          size: 50.0,
                        ),
                        SizedBox(height: 15),
                        Text(
                          'Connecting to LungSense...',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white54,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Beautiful Custom Offline Screen
              if (_isOffline)
                Container(
                  color: const Color(0xFF0F172A),
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Dynamic soft pulsing connection error icon
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.redAccent.withValues(alpha: 0.1),
                          ),
                          child: const Icon(
                            Icons.wifi_off_rounded,
                            size: 50,
                            color: Colors.redAccent,
                          ),
                        ),
                        const SizedBox(height: 30),
                        const Text(
                          'Connection Lost',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'LungSense requires an active internet connection to perform real-time respiratory analyses.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white54,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 40),
                        // Premium gradient try again button
                        GestureDetector(
                          onTap: _reloadWebView,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 15),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF06B6D4), Color(0xFF3B82F6)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF06B6D4).withValues(alpha: 0.3),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.refresh_rounded, color: Colors.white),
                                SizedBox(width: 10),
                                Text(
                                  'TRY AGAIN',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
