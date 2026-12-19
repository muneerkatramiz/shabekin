import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../api.dart';
import '../config.dart';
import '../l10n.dart';
import '../state.dart';
import '../widgets.dart';

/// Shows a real page of shabekin.net inside the app.
/// Signed-in users open it already logged in (one-time link from the plugin's /auth/web-link).
class WebPage extends StatefulWidget {
  final String page; // plugin page slug, e.g. 'shabek-home', 'services', 'vehicle-rental'
  final String titleKey;
  const WebPage({super.key, required this.page, required this.titleKey});

  @override
  State<WebPage> createState() => _WebPageState();
}

class _WebPageState extends State<WebPage> {
  late final WebViewController _c;
  bool _loading = true;
  bool _error = false;
  bool _canBack = false;
  String? _errorMsg;
  String? _sessionKey;

  @override
  void initState() {
    super.initState();
    _c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: _onNav,
        onPageStarted: (_) {
          if (mounted) setState(() => _loading = true);
        },
        onPageFinished: (_) async {
          final b = await _c.canGoBack();
          if (mounted) setState(() {
            _loading = false;
            _canBack = b;
          });
        },
        onWebResourceError: (e) {
          if (e.isForMainFrame == true && mounted) {
            setState(() {
              _error = true;
              _loading = false;
            });
          }
        },
      ));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload when the user signs in/out or changes language so the page matches the account.
    final s = Provider.of<AppState>(context);
    final key = '${s.loggedIn}|${s.user?['email'] ?? ''}|${s.lang}';
    if (_sessionKey != key) {
      _sessionKey = key;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _load();
      });
    }
  }

  FutureOr<NavigationDecision> _onNav(NavigationRequest r) async {
    final u = Uri.tryParse(r.url);
    if (u == null) return NavigationDecision.prevent;
    if (u.scheme == 'about' || u.scheme == 'data' || u.scheme == 'blob') return NavigationDecision.navigate;
    final site = Uri.parse(AppConfig.siteUrl).host;
    final sameSite = (u.scheme == 'http' || u.scheme == 'https') && (u.host == site || u.host.endsWith('.$site'));
    if (sameSite) return NavigationDecision.navigate;
    // tel:, mailto:, WhatsApp, maps and other websites open outside the app.
    try {
      await launchUrl(u, mode: LaunchMode.externalApplication);
    } catch (_) {}
    return NavigationDecision.prevent;
  }

  Future<void> _load() async {
    final s = Provider.of<AppState>(context, listen: false);
    setState(() {
      _loading = true;
      _error = false;
      _errorMsg = null;
    });
    try {
      final url = await s.api.webLink(widget.page);
      if (url.isEmpty) throw ApiException('', 0);
      await _c.loadRequest(Uri.parse(url));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = true;
        _loading = false;
        _errorMsg = e is ApiException && e.message.isNotEmpty ? e.message : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: _canBack ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => _c.goBack()) : null,
        title: Text(context.tr(widget.titleKey)),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _load)],
      ),
      body: Stack(children: [
        if (!_error) WebViewWidget(controller: _c),
        if (_error) ErrorView(message: _errorMsg ?? context.tr('load_failed'), onRetry: _load),
        if (_loading && !_error) const Align(alignment: Alignment.topCenter, child: LinearProgressIndicator(minHeight: 3)),
      ]),
    );
  }
}
