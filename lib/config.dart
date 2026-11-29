/// ============================================================
///  ALL THINGS YOU MUST EDIT BEFORE RELEASE ARE IN THIS FILE
/// ============================================================
class BfConfig {
  static const String appName = 'Bottle Flip Master';

  // ---------- Links (shown from Settings) ----------
  /// Public https folder where you host the files from the `legal/` folder (must end with '/').
  static const String legalBase = 'https://shubh962.github.io/bottle-flip-legal/';
  static const String privacyUrl = '${legalBase}privacy.html';
  static const String termsUrl = '${legalBase}terms-of-service.html';
  static const String subscriptionUrl = '${legalBase}subscription-terms.html';
  static const String deletionUrl = '${legalBase}data-deletion.html';
  static const String packageId = 'com.shubham.bottleflip';

  // ---------- Google Play Billing product IDs (create the same IDs in Play Console) ----------
  static const Set<String> consumables = {
    'coins_500', 'coins_1200', 'coins_3000', 'coins_7000', 'coins_16000',
    'hearts_5', 'hearts_20',
  };
  static const Set<String> nonConsumables = {'remove_ads', 'starter_pack', 'legend_skins'};
  static const Set<String> subscriptions = {'vip_weekly', 'vip_monthly', 'vip_yearly'};
  static Set<String> get allProductIds => {...consumables, ...nonConsumables, ...subscriptions};

  /// Optional: your server that verifies purchases with the Google Play Developer API.
  /// POST {productId, token, source}  ->  200 {"valid": true}.  Leave null to skip (not recommended for production).
  static const String? verifyUrl = null;

  // ---------- AdMob ----------
  /// true  = Google's official TEST ads (safe while developing - never click your own real ads!)
  /// false = your real ad units below.  SET TO false BEFORE YOU PUBLISH.
  static const bool adsTestMode = false;

  // Real AdMob ad unit IDs (AdMob > Apps > Ad units)
  static const String realBanner = 'ca-app-pub-2427221337462218/4171896797';
  static const String realInterstitial = 'ca-app-pub-2427221337462218/3018597221';
  static const String realRewarded = 'ca-app-pub-2427221337462218/3980325106';

  // Google test IDs (official, public)
  static const String testBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const String testInterstitial = 'ca-app-pub-3940256099942544/1033173712';
  static const String testRewarded = 'ca-app-pub-3940256099942544/5224354917';

  static String get bannerId => adsTestMode ? testBanner : realBanner;
  static String get interstitialId => adsTestMode ? testInterstitial : realInterstitial;
  static String get rewardedId => adsTestMode ? testRewarded : realRewarded;

  /// Set true if the game is directed at children under 13 (then use Families-certified setup only).
  static const bool childDirected = false;
  /// Max ad content rating: 'G', 'PG', 'T' or 'MA'.
  static const String maxAdRating = 'PG';
}