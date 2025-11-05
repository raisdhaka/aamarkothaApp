import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aamarkotha App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const WebViewScreen(),
    );
  }
}

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({super.key});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController controller;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // You can add a progress bar here if needed
          },
          onPageStarted: (String url) {
            setState(() {
              isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              isLoading = false;
            });
            // Inject CSS to hide menus and unnecessary elements
            _hideWebViewElements();
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint('''
Page resource error:
  code: ${error.errorCode}
  description: ${error.description}
  errorType: ${error.errorType}
  isForMainFrame: ${error.isForMainFrame}
          ''');
          },
        ),
      )
      ..loadRequest(Uri.parse('https://aamarkatha.com'));
  }

  // Function to hide menus and other elements using JavaScript
  void _hideWebViewElements() {
    controller.runJavaScript('''
      // Hide header, navbar, menus, etc.
      var elementsToHide = [
        'header',
        'nav',
        '.navbar',
        '.menu',
        '.main-menu',
        '#header',
        '#navbar',
        '#menu',
        '.site-header',
        '.main-header',
        '.header-main',
        '.top-bar',
        '.topbar',
        '.site-navigation',
        '.main-navigation',
        '.navbar-toggler'
      ];
      
      elementsToHide.forEach(function(selector) {
        var elements = document.querySelectorAll(selector);
        elements.forEach(function(element) {
          element.style.display = 'none';
        });
      });
      
      // Additional hiding for common menu classes
      var menuSelectors = [
        '[class*="menu"]',
        '[class*="nav"]',
        '[id*="menu"]',
        '[id*="nav"]'
      ];
      
      menuSelectors.forEach(function(selector) {
        var elements = document.querySelectorAll(selector);
        elements.forEach(function(element) {
          if (element.tagName === 'NAV' || 
              element.className.includes('menu') || 
              element.className.includes('nav')) {
            element.style.display = 'none';
          }
        });
      });
      
      // Adjust body margin to account for removed header
      document.body.style.marginTop = '0';
      document.body.style.paddingTop = '0';
    ''');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aamarkotha'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.home), // Changed from refresh to home
            onPressed: () {
              controller.loadRequest(Uri.parse('https://aamarkatha.com'));
            },
          ),
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              if (await controller.canGoBack()) {
                controller.goBack();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed: () async {
              if (await controller.canGoForward()) {
                controller.goForward();
              }
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: controller),
          if (isLoading)
            const LinearProgressIndicator(
              backgroundColor: Colors.grey,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          controller.reload();
          // Re-hide elements after reload
          Future.delayed(const Duration(seconds: 2), () {
            _hideWebViewElements();
          });
        },
        child: const Icon(Icons.refresh), // Keep refresh in FAB
      ),
    );
  }
}