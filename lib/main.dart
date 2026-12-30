import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

void main() => runApp(const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Njabulo Jb',
      home: Dashboard(),
    ));

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  static final Uri _home = Uri.parse('https://njabulo-ai.vercel.app');
  late final WebViewController _web;
  bool _loading = true;
  bool _failed = false;

  void _ready() {
    if (mounted && _loading) setState(() => _loading = false);
  }

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (value) {
          if (value >= 85) _ready();
        },
        onPageFinished: (url) => _ready(),
        onNavigationRequest: (request) {
          final uri = Uri.parse(request.url);
          final isWeb = uri.scheme == 'http' || uri.scheme == 'https';
          const outside = ['wa.me', 'api.whatsapp.com', 't.me'];
          if (!request.isMainFrame || (isWeb && !outside.contains(uri.host))) {
            return NavigationDecision.navigate;
          }
          launchUrl(uri, mode: LaunchMode.externalApplication);
          return NavigationDecision.prevent;
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame ?? false) setState(() => _failed = true);
        },
      ))
      ..loadRequest(_home);
  }

  void _retry() {
    setState(() {
      _failed = false;
      _loading = true;
    });
    _web.loadRequest(_home);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.white),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          if (await _web.canGoBack()) {
            await _web.goBack();
          } else {
            await SystemNavigator.pop();
          }
        },
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Stack(
              children: [
                WebViewWidget.fromPlatformCreationParams(
                  params: AndroidWebViewWidgetCreationParams(
                    controller: _web.platform,
                    displayWithHybridComposition: true,
                  ),
                ),
                if (_loading || _failed)
                  Positioned.fill(
                    child: ColoredBox(
                      color: Colors.white,
                      child: Stack(
                        children: [
                          Center(
                            child: Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.black38),
                              ),
                              child: ClipOval(
                                child: Image.asset('icon.png', fit: BoxFit.cover),
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 60),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_failed)
                                    ElevatedButton(
                                      onPressed: _retry,
                                      child: const Text('No connection. Try again'),
                                    )
                                  else
                                    const LoadingDots(),
                                  const SizedBox(height: 30),
                                  const Text('from',
                                      style: TextStyle(
                                          color: Colors.blueGrey, fontSize: 14)),
                                  const SizedBox(height: 4),
                                  const Text('Njabulo Jb AI',
                                      style: TextStyle(
                                          color: Colors.blue,
                                          fontSize: 19,
                                          fontWeight: FontWeight.bold)),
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
      ),
    );
  }
}

class LoadingDots extends StatefulWidget {
  const LoadingDots({super.key});

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        final active = (_anim.value * 5).floor() % 5;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            5,
            (i) => Container(
              width: 9,
              height: 9,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i == active ? Colors.blue : Colors.blue.shade100,
              ),
            ),
          ),
        );
      },
    );
  }
}
