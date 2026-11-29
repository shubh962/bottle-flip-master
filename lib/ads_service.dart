import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'config.dart';
import 'iap_service.dart' show Emit;

/// AdMob: adaptive banner (shown by the Flutter layout), interstitial and rewarded.
/// Messages sent to the game:  {type:'reward', reason, ok}   {type:'interstitial'}  (= ad closed)
class AdsService {
  AdsService(this.emit);

  final Emit emit;
  final ValueNotifier<BannerAd?> banner = ValueNotifier<BannerAd?>(null);

  InterstitialAd? _inter;
  RewardedAd? _rewarded;
  bool _ready = false;
  bool _bannerWanted = true;
  bool _loadingInter = false;
  bool _loadingRewarded = false;
  double _width = 360;

  void setWidth(double w) => _width = w;

  Future<void> init() async {
    await _consent();
    await MobileAds.instance.updateRequestConfiguration(RequestConfiguration(
      tagForChildDirectedTreatment:
          BfConfig.childDirected ? TagForChildDirectedTreatment.yes : TagForChildDirectedTreatment.no,
      maxAdContentRating: _rating(),
    ));
    await MobileAds.instance.initialize();
    _ready = true;
    _loadInterstitial();
    _loadRewarded();
    if (_bannerWanted) loadBanner();
  }

  String _rating() {
    switch (BfConfig.maxAdRating) {
      case 'G':
        return MaxAdContentRating.g;
      case 'T':
        return MaxAdContentRating.t;
      case 'MA':
        return MaxAdContentRating.ma;
      default:
        return MaxAdContentRating.pg;
    }
  }

  /// Google UMP consent (GDPR / EEA). Shows the form only when required.
  Future<void> _consent() {
    final c = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () {
        ConsentForm.loadAndShowConsentFormIfRequired((FormError? e) {
          if (!c.isCompleted) c.complete();
        });
      },
      (FormError e) {
        if (!c.isCompleted) c.complete();
      },
    );
    return c.future.timeout(const Duration(seconds: 20), onTimeout: () {});
  }

  void privacyOptions() => ConsentForm.showPrivacyOptionsForm((FormError? e) {});

  // ---------------- banner ----------------
  void setBannerWanted(bool on) {
    _bannerWanted = on;
    if (!on) {
      final old = banner.value;
      banner.value = null;
      old?.dispose();
    } else if (_ready && banner.value == null) {
      loadBanner();
    }
  }

  Future<void> loadBanner() async {
    if (!_ready || !_bannerWanted) return;
    final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(_width.truncate());
    if (size == null) return;
    final ad = BannerAd(
      adUnitId: BfConfig.bannerId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (a) {
          if (!_bannerWanted) {
            a.dispose();
            return;
          }
          final old = banner.value;
          banner.value = a as BannerAd;
          old?.dispose();
        },
        onAdFailedToLoad: (a, e) {
          a.dispose();
          Future<void>.delayed(const Duration(seconds: 45), loadBanner);
        },
      ),
    );
    await ad.load();
  }

  // ---------------- interstitial ----------------
  void _loadInterstitial() {
    if (_loadingInter || _inter != null) return;
    _loadingInter = true;
    InterstitialAd.load(
      adUnitId: BfConfig.interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _inter = ad;
          _loadingInter = false;
        },
        onAdFailedToLoad: (e) {
          _inter = null;
          _loadingInter = false;
          Future<void>.delayed(const Duration(seconds: 40), _loadInterstitial);
        },
      ),
    );
  }

  void showInterstitial() {
    final ad = _inter;
    if (ad == null) {
      emit({'type': 'interstitial'}); // nothing to show -> let the game continue
      _loadInterstitial();
      return;
    }
    _inter = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        emit({'type': 'interstitial'});
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (a, e) {
        a.dispose();
        emit({'type': 'interstitial'});
        _loadInterstitial();
      },
    );
    ad.show();
  }

  // ---------------- rewarded ----------------
  void _loadRewarded() {
    if (_loadingRewarded || _rewarded != null) return;
    _loadingRewarded = true;
    RewardedAd.load(
      adUnitId: BfConfig.rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewarded = ad;
          _loadingRewarded = false;
        },
        onAdFailedToLoad: (e) {
          _rewarded = null;
          _loadingRewarded = false;
          Future<void>.delayed(const Duration(seconds: 40), _loadRewarded);
        },
      ),
    );
  }

  void showRewarded(String reason) {
    final ad = _rewarded;
    if (ad == null) {
      emit({'type': 'reward', 'reason': reason, 'ok': false});
      _loadRewarded();
      return;
    }
    _rewarded = null;
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        emit({'type': 'reward', 'reason': reason, 'ok': earned});
        _loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (a, e) {
        a.dispose();
        emit({'type': 'reward', 'reason': reason, 'ok': false});
        _loadRewarded();
      },
    );
    ad.show(onUserEarnedReward: (AdWithoutView a, RewardItem r) => earned = true);
  }

  void dispose() {
    banner.value?.dispose();
    _inter?.dispose();
    _rewarded?.dispose();
  }
}
