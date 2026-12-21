import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ArenaVideoScreen extends StatefulWidget {
  const ArenaVideoScreen({super.key, required this.title, required this.video});

  final String title;
  final Uri video;

  @override
  State<ArenaVideoScreen> createState() => _ArenaVideoScreenState();
}

class _ArenaVideoScreenState extends State<ArenaVideoScreen> {
  WebViewController? _controller;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (WebViewPlatform.instance == null) {
      _error = 'Video playback is unavailable on this device.';
      return;
    }
    _controller = WebViewController();
    _loadVideo();
  }

  Future<void> _loadVideo() async {
    final controller = _controller;
    if (controller == null) return;
    setState(() {
      _error = null;
      _loading = true;
    });

    final video = widget.video;
    final youtube = _youtubeEmbed(video);
    final direct = const [
      '.mp4',
      '.webm',
      '.m4v',
      '.mov',
      '.m3u8',
    ].any(video.path.toLowerCase().endsWith);

    try {
      await controller.setBackgroundColor(Colors.black);
      await controller.setJavaScriptMode(
        direct ? JavaScriptMode.disabled : JavaScriptMode.unrestricted,
      );
      await controller.setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true) _showLoadError();
          },
          onNavigationRequest: (request) {
            final url = Uri.tryParse(request.url);
            if (request.url == 'about:blank' ||
                url?.scheme == 'https' ||
                url?.scheme == 'http') {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
        ),
      );
      if (youtube != null) {
        final appId = defaultTargetPlatform == TargetPlatform.iOS
            ? 'com.cdlp.autobizApp'
            : 'com.cdlp.autobiz';
        await controller.loadHtmlString(
          _playerPage(
            '<iframe src="${const HtmlEscape().convert(youtube.toString())}" '
            'title="Video" allow="encrypted-media; picture-in-picture" '
            'allowfullscreen></iframe>',
          ),
          baseUrl: 'https://$appId/',
        );
      } else if (direct) {
        await controller.loadHtmlString(
          _playerPage(
            '<video controls playsinline preload="metadata" '
            'src="${const HtmlEscape().convert(video.toString())}"></video>',
          ),
          baseUrl: video.origin,
        );
      } else {
        await controller.loadRequest(video);
      }
    } catch (_) {
      _showLoadError();
    }
  }

  void _showLoadError() {
    if (!mounted) return;
    setState(() {
      _error = 'Could not load this video.';
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    final controller = _controller;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: error != null || controller == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error ?? 'Could not load this video.'),
                  if (controller != null)
                    TextButton(
                      onPressed: _loadVideo,
                      child: const Text('Retry'),
                    ),
                ],
              ),
            )
          : Stack(
              fit: StackFit.expand,
              children: [
                WebViewWidget(controller: controller),
                if (_loading)
                  const Align(
                    alignment: Alignment.topCenter,
                    child: LinearProgressIndicator(),
                  ),
              ],
            ),
    );
  }
}

Uri? _youtubeEmbed(Uri url) {
  final host = url.host.toLowerCase();
  final path = url.pathSegments;
  final String? id;
  if (host == 'youtu.be') {
    id = path.firstOrNull;
  } else if (const {
    'youtube.com',
    'www.youtube.com',
    'm.youtube.com',
    'youtube-nocookie.com',
    'www.youtube-nocookie.com',
  }.contains(host)) {
    id = switch (path) {
      ['watch'] => url.queryParameters['v'],
      ['embed' || 'shorts' || 'live', final id] => id,
      _ => null,
    };
  } else {
    return null;
  }
  if (id == null || !RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(id)) return null;
  return Uri.https('www.youtube.com', '/embed/$id', {'playsinline': '1'});
}

String _playerPage(String player) =>
    '''
<!doctype html>
<html lang="en">
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
  html, body { width: 100%; height: 100%; margin: 0; background: #000; }
  body { display: grid; place-items: center; }
  iframe, video { width: 100%; max-height: 100%; border: 0; }
  iframe { aspect-ratio: 16 / 9; min-height: 200px; }
</style>
$player
</html>
''';
