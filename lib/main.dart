import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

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
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (request) {
          final uri = Uri.parse(request.url);
          if (!request.isMainFrame || uri.host == _home.host) {
            return NavigationDecision.navigate;
          }
          // Other sites (GitHub, WhatsApp, etc.) open outside the app.
          launchUrl(uri, mode: LaunchMode.externalApplication);
          return NavigationDecision.prevent;
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame ?? false) setState(() => _failed = true);
        },
      ))
      ..loadRequest(_home);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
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
        body: SafeArea(
          child: _failed
              ? Center(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() => _failed = false);
                      _web.loadRequest(_home);
                    },
                    child: const Text('No connection. Try again'),
                  ),
                )
              : WebViewWidget(controller: _web),
        ),
      ),
    );
  }
}
