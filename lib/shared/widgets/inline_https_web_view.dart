import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/models/external_link.dart';

/// WebView embed HTTPS di dalam scroll (mis. statistik `output_kind` url).
/// JS off; navigasi same-host in-app; host lain ke browser eksternal.
class InlineHttpsWebView extends StatefulWidget {
  const InlineHttpsWebView({
    super.key,
    required this.uri,
    this.height,
  }) : assert(height == null || height > 0);

  final Uri uri;

  /// Tetap: tinggi embed di scroll luar. Null: isi parent (mis. [Expanded]).
  final double? height;

  static final Set<Factory<OneSequenceGestureRecognizer>> _gestureRecognizers =
      {
        Factory<VerticalDragGestureRecognizer>(
          VerticalDragGestureRecognizer.new,
        ),
        Factory<HorizontalDragGestureRecognizer>(
          HorizontalDragGestureRecognizer.new,
        ),
      };

  @override
  State<InlineHttpsWebView> createState() => _InlineHttpsWebViewState();
}

class _InlineHttpsWebViewState extends State<InlineHttpsWebView> {
  late final WebViewController _controller;
  late final Uri _initialUri;
  var _loading = true;

  static bool _sameHost(Uri a, Uri b) {
    final ah = a.host.toLowerCase();
    final bh = b.host.toLowerCase();
    return ah.isNotEmpty && ah == bh;
  }

  static bool _allowInApp(Uri initial, Uri target) {
    final scheme = target.scheme.toLowerCase();
    if (scheme != 'https' && scheme != 'http') return false;
    return _sameHost(initial, target);
  }

  @override
  void initState() {
    super.initState();
    _initialUri = widget.uri;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.disabled)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            if (request.url == 'about:blank') {
              return NavigationDecision.navigate;
            }
            final target = Uri.tryParse(request.url);
            if (target == null) return NavigationDecision.prevent;
            if (_allowInApp(_initialUri, target)) {
              return NavigationDecision.navigate;
            }
            if (target.isScheme('https')) {
              unawaited(launchExternalUrl(target));
            }
            return NavigationDecision.prevent;
          },
          onPageStarted: (_) {
            if (mounted) setState(() => _loading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
        ),
      )
      ..loadRequest(_initialUri);
  }

  @override
  Widget build(BuildContext context) {
    final content = Stack(
      children: [
        WebViewWidget(
          controller: _controller,
          gestureRecognizers: InlineHttpsWebView._gestureRecognizers,
        ),
        if (_loading) const Center(child: FCircularProgress(size: .md)),
      ],
    );
    final framed = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: context.theme.colors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: widget.height != null
            ? SizedBox(height: widget.height, child: content)
            : SizedBox.expand(child: content),
      ),
    );
    return framed;
  }
}