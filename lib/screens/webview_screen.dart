import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class WebViewScreen extends StatefulWidget {
  final String url;
  const WebViewScreen({super.key, required this.url});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;
  int _loadingPercentage = 0;
  // DITAMBAHKAN: State untuk melacak pesan error
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            setState(() {
              _loadingPercentage = progress;
            });
          },
          onPageStarted: (String url) {
            // DITAMBAHKAN: Bersihkan error saat halaman baru mulai dimuat
            setState(() {
              _errorMessage = null;
              _loadingPercentage = 0;
            });
          },
          onPageFinished: (String url) {
             setState(() {
              _loadingPercentage = 100;
            });
          },
          onNavigationRequest: (NavigationRequest request) {
            final uri = Uri.parse(request.url);
            if (uri.scheme == 'http' || uri.scheme == 'https') {
              return NavigationDecision.navigate;
            }
            _launchURL(uri);
            return NavigationDecision.prevent;
          },
          // DITAMBAHKAN: Logika untuk menangani error saat memuat halaman
          onWebResourceError: (WebResourceError error) {
            setState(() {
              _errorMessage = 'Gagal memuat halaman.\nPastikan Anda terhubung ke internet.\n(${error.description})';
            });
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  Future<void> _launchURL(Uri url) async {
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tidak dapat membuka link: $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Artikel Kopi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.open_in_browser),
            onPressed: () => _launchURL(Uri.parse(widget.url)),
          )
        ],
      ),
      body: Stack(
        children: [
          // Tampilkan WebView hanya jika tidak ada error
          if (_errorMessage == null)
            WebViewWidget(controller: _controller),
          
          // Tampilkan indikator loading jika sedang memuat dan tidak ada error
          if (_loadingPercentage < 100 && _errorMessage == null)
            LinearProgressIndicator(
              value: _loadingPercentage / 100.0,
            ),
            
          // DITAMBAHKAN: Tampilkan pesan error jika terjadi masalah
          if (_errorMessage != null)
            _buildErrorWidget(_errorMessage!),
        ],
      ),
    );
  }

  // DITAMBAHKAN: Widget untuk menampilkan pesan error dan tombol coba lagi
  Widget _buildErrorWidget(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _controller.reload(),
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

