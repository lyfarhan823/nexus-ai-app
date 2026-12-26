import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../theme/app_theme.dart';

/// Built-in WebView Browser inspired by AntiGem for previews & in-app sign-ins.
class BrowserScreen extends StatefulWidget {
  const BrowserScreen({
    super.key,
    this.initialUrl = 'https://antigravity.google',
    this.pageTitle = 'Nexus Browser',
    this.onLinkAccount,
  });

  final String initialUrl;
  final String pageTitle;
  final ValueChanged<String>? onLinkAccount;

  @override
  State<BrowserScreen> createState() => _BrowserScreenState();
}

class _BrowserScreenState extends State<BrowserScreen> {
  late final WebViewController _controller;
  late final TextEditingController _urlCtrl;
  int _progress = 0;
  String _currentUrl = '';

  static const List<({String label, String url})> _bookmarks = [
    (label: 'Antigravity', url: 'https://antigravity.google'),
    (label: 'GitHub', url: 'https://github.com/lyfarhan823/nexus-ai-app'),
    (label: 'Vercel', url: 'https://vercel.com'),
    (label: 'Render', url: 'https://dashboard.render.com'),
    (label: 'Heroku', url: 'https://dashboard.heroku.com'),
    (label: 'Flutter', url: 'https://flutter.dev'),
  ];

  @override
  void initState() {
    super.initState();
    _currentUrl = widget.initialUrl;
    _urlCtrl = TextEditingController(text: widget.initialUrl);

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.background)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (p) {
            if (mounted) setState(() => _progress = p);
          },
          onPageStarted: (url) {
            if (mounted) {
              setState(() {
                _currentUrl = url;
                _urlCtrl.text = url;
              });
            }
          },
          onPageFinished: (url) {
            if (mounted) {
              setState(() {
                _progress = 100;
                _currentUrl = url;
                _urlCtrl.text = url;
              });
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.initialUrl));
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  void _navigate(String raw) {
    var target = raw.trim();
    if (target.isEmpty) return;
    if (!target.startsWith('http://') && !target.startsWith('https://')) {
      target = 'https://$target';
    }
    _controller.loadRequest(Uri.parse(target));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(
          widget.pageTitle,
          style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            onPressed: () async {
              if (await _controller.canGoBack()) {
                await _controller.goBack();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 20),
            onPressed: () => _controller.reload(),
          ),
          if (widget.onLinkAccount != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(
                onPressed: () {
                  widget.onLinkAccount!(_currentUrl);
                  Navigator.of(context).pop();
                },
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.successTint,
                  foregroundColor: AppColors.success,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: const Text(
                  'Link & Done',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // URL Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: TextField(
              controller: _urlCtrl,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.go,
              onSubmitted: _navigate,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Enter URL...',
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 17),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  onPressed: () => _navigate(_urlCtrl.text),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),

          // Quick Bookmarks Strip
          SizedBox(
            height: 36,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: _bookmarks.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final b = _bookmarks[i];
                return ActionChip(
                  label: Text(b.label, style: const TextStyle(fontSize: 12)),
                  backgroundColor: AppColors.surface,
                  side: const BorderSide(color: AppColors.borderSoft),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  onPressed: () => _navigate(b.url),
                );
              },
            ),
          ),

          const SizedBox(height: 6),
          if (_progress > 0 && _progress < 100)
            LinearProgressIndicator(
              value: _progress / 100.0,
              minHeight: 2.5,
              color: AppColors.primary,
              backgroundColor: AppColors.surfaceSubtle,
            ),

          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              child: WebViewWidget(controller: _controller),
            ),
          ),
        ],
      ),
    );
  }
}
