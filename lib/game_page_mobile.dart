import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import 'ads_service.dart';
import 'config.dart';
import 'iap_service.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> with WidgetsBindingObserver {
  late final WebViewController _web;
  late final IapService _iap;
  late final AdsService _ads;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF0B1B34))
      ..addJavaScriptChannel('BFBridge', onMessageReceived: (m) => _onJs(m.message))
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onNavigationRequest: _onNavigate,
      ))
      ..loadFlutterAsset('assets/www/index.html');

    final platform = _web.platform;
    if (platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(kDebugMode);
      platform.setMediaPlaybackRequiresUserGesture(false);
    }

    _iap = IapService(_toJs)..init();
    _ads = AdsService(_toJs);
    WidgetsBinding.instance.addPostFrameCallback((_) => _ads.init());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _iap.dispose();
    _ads.dispose();
    super.dispose();
  }

  // ---------- Flutter -> game ----------
  void _toJs(Map<String, dynamic> msg) {
    _web.runJavaScript('window.bfNative&&window.bfNative.onMessage(${jsonEncode(jsonEncode(msg))})');
  }

  void _call(String fn) =>
      _web.runJavaScript('window.bfNative&&window.bfNative.$fn&&window.bfNative.$fn()');

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _call('pause');
    if (state == AppLifecycleState.resumed) _call('resume');
  }

  // ---------- game -> Flutter ----------
  void _onJs(String raw) {
    final Map<String, dynamic> m;
    try {
      m = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    switch (m['type']) {
      case 'products':
        _iap.loadProducts();
        break;
      case 'buy':
        _iap.buy('${m['id']}');
        break;
      case 'restore':
        _iap.restore(manual: true);
        break;
      case 'ads':
        _ads.setBannerWanted(m['on'] == true);
        break;
      case 'rewarded':
        _ads.showRewarded('${m['reason']}');
        break;
      case 'interstitial':
        _ads.showInterstitial();
        break;
      case 'privacy_options':
        _ads.privacyOptions();
        break;
      case 'analytics':
        if (kDebugMode) debugPrint('analytics ${m['e']} ${m['p']}');
        break;
      case 'haptic':
        final ms = (m['ms'] as num?)?.toInt() ?? 10;
        ms >= 40 ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact();
        break;
      case 'link':
        _openLink('${m['what']}');
        break;
    }
  }

  Future<void> _openLink(String what) async {
    final legal = <String, String>{
      'privacy': BfConfig.privacyUrl,
      'terms': BfConfig.termsUrl,
      'subs': BfConfig.subscriptionUrl,
      'delete': BfConfig.deletionUrl,
    };
    if (legal.containsKey(what)) {
      await launchUrl(Uri.parse(legal[what]!), mode: LaunchMode.externalApplication);
    } else if (what == 'rate') {
      final market = Uri.parse('market://details?id=${BfConfig.packageId}');
      if (!await launchUrl(market, mode: LaunchMode.externalApplication)) {
        await launchUrl(
          Uri.parse('https://play.google.com/store/apps/details?id=${BfConfig.packageId}'),
          mode: LaunchMode.externalApplication,
        );
      }
    }
  }

  FutureOr<NavigationDecision> _onNavigate(NavigationRequest r) {
    final u = r.url;
    if (u.startsWith('file:') || u.startsWith('about:') || u.startsWith('data:') || u.startsWith('blob:')) {
      return NavigationDecision.navigate;
    }
    launchUrl(Uri.parse(u), mode: LaunchMode.externalApplication);
    return NavigationDecision.prevent;
  }

  // ---------- Android back button ----------
  Future<void> _onBack(bool didPop, Object? result) async {
    if (didPop) return;
    var handled = false;
    try {
      final r = await _web.runJavaScriptReturningResult(
          '(window.bfNative&&window.bfNative.back)?window.bfNative.back():false');
      handled = r.toString() == 'true';
    } catch (_) {}
    if (!handled && mounted) _confirmExit();
  }

  void _confirmExit() {
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Exit game?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Stay')),
          TextButton(onPressed: SystemNavigator.pop, child: const Text('Exit')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1B34),
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: _onBack,
        child: SafeArea(
          child: LayoutBuilder(builder: (context, c) {
            _ads.setWidth(c.maxWidth);
            return Column(children: [
              Expanded(
                child: Stack(children: [
                  WebViewWidget(controller: _web),
                  if (!_loaded) const _Splash(),
                ]),
              ),
              ValueListenableBuilder<BannerAd?>(
                valueListenable: _ads.banner,
                builder: (context, b, _) => b == null
                    ? const SizedBox.shrink()
                    : SizedBox(
                        width: b.size.width.toDouble(),
                        height: b.size.height.toDouble(),
                        child: AdWidget(ad: b),
                      ),
              ),
            ]);
          }),
        ),
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => const ColoredBox(
        color: Color(0xFF0B1B34),
        child: Center(child: CircularProgressIndicator(color: Color(0xFFFF3D9A))),
      );
}