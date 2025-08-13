import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:path/path.dart' as path;
import 'dart:io';

class ModuleWebUi extends StatefulWidget {
  final String modulePath; // Путь к папке модуля
  final String moduleId;

  const ModuleWebUi({
    super.key,
    required this.modulePath,
    required this.moduleId,
  });

  @override
  State<ModuleWebUi> createState() => _ModuleWebUiState();
}

class _ModuleWebUiState extends State<ModuleWebUi> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  Future<void> _initWebView() async {
    try {
      final indexPath = path.join(widget.modulePath, 'ui', 'web', 'index.html');
      final file = File(indexPath);

      if (!await file.exists()) {
        throw Exception('index.html not found in module');
      }

      final htmlContent = await file.readAsString();
      final baseUrl = Uri.file(path.dirname(indexPath)).toString();

      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onProgress: (int progress) {
              if (progress == 100) {
                setState(() => _isLoading = false);
              }
            },
            onPageStarted: (String url) {},
            onPageFinished: (String url) {},
            onWebResourceError: (WebResourceError error) {
              setState(() {
                _error = 'Failed to load page: ${error.description}';
                _isLoading = false;
              });
            },
          ),
        )
        ..loadHtmlString(htmlContent, baseUrl: baseUrl);

    } catch (e) {
      setState(() {
        _error = 'Failed to initialize module: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Center(child: Text(_error!));
    }

    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        if (_isLoading)
          const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}