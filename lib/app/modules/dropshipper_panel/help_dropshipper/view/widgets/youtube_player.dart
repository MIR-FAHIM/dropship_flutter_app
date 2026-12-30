import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../../../../common/site_links.dart';

/// YouTube's own player, in the page.
class YouTubePlayer extends StatelessWidget {
  const YouTubePlayer(this.id, {super.key});

  final String id;

  static final _site = Uri.parse(SiteLinks.site);

  String get _html =>
      '''
<!DOCTYPE html>
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="referrer" content="strict-origin-when-cross-origin">
<style>html,body{margin:0;height:100%;background:#000}iframe{width:100%;height:100%;border:0;display:block}</style>
<iframe src="https://www.youtube-nocookie.com/embed/$id?autoplay=1&playsinline=1&rel=0"
  referrerpolicy="strict-origin-when-cross-origin"
  allow="autoplay; encrypted-media; picture-in-picture; fullscreen" allowfullscreen></iframe>
''';

  @override
  Widget build(BuildContext context) => InAppWebView(
    // YouTube refuses a player that does not say which website it is on.
    initialData: InAppWebViewInitialData(
      data: _html,
      baseUrl: WebUri(SiteLinks.site),
    ),
    initialSettings: InAppWebViewSettings(
      useShouldOverrideUrlLoading: true,
      mediaPlaybackRequiresUserGesture: false,
      allowsInlineMediaPlayback: true,
      disableHorizontalScroll: true,
      disableVerticalScroll: true,
      transparentBackground: true,
    ),
    // The player's title and logo lead to YouTube: outside, not in this box.
    shouldOverrideUrlLoading: (_, action) async {
      final url = action.request.url;
      if (!action.isForMainFrame ||
          url == null ||
          url.host == _site.host ||
          !url.isScheme('https')) {
        return NavigationActionPolicy.ALLOW;
      }
      await SiteLinks.open(url.uriValue);
      return NavigationActionPolicy.CANCEL;
    },
  );
}
