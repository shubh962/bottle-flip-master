import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

bool _registered = false;

/// Fake native bridge for Chrome testing: no ads, no purchases.
/// It only answers, so the game never hangs waiting for a reply.
const _fakeBridge = r'''
window.BFBridge = { postMessage: function (raw) {
  var m; try { m = JSON.parse(raw); } catch (e) { return; }
  function send(o) { setTimeout(function () {
    window.bfNative && window.bfNative.onMessage(JSON.stringify(o)); }, 50); }
  if (m.type === 'rewarded') send({ type: 'reward', reason: m.reason, ok: true });
  else if (m.type === 'interstitial') send({ type: 'interstitial' });
  else if (m.type === 'buy') send({ type: 'error', id: m.id, msg: 'unavailable' });
  else if (m.type === 'restore') send({ type: 'vip', active: false });
  else if (m.type === 'products') send({ type: 'products', items: [] });
}};
''';

Future<void> _loadGame(web.HTMLIFrameElement frame) async {
  final url = ui_web.assetManager.getAssetUrl('assets/www/index.html');
  final res = await web.window.fetch(url.toJS).toDart;
  var html = (await res.text().toDart).toDart;

  final inject = '<base href="$url"><script>$_fakeBridge</script>';
  final i = html.toLowerCase().indexOf('<head>');
  html = i >= 0 ? html.replaceRange(i + 6, i + 6, inject) : '$inject$html';

    frame.srcdoc = html.toJS;
}

class GamePage extends StatelessWidget {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context) {
    if (!_registered) {
      ui_web.platformViewRegistry.registerViewFactory('bf-game', (int id) {
        final frame = web.HTMLIFrameElement()
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%';
        _loadGame(frame);
        return frame;
      });
      _registered = true;
    }
    return Scaffold(
      backgroundColor: const Color(0xFF0B1B34),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480), // phone-like width in Chrome
          child: const HtmlElementView(viewType: 'bf-game'),
        ),
      ),
    );
  }
}