# Bottle Flip Master — Flutter project (Android)

**Extract → paste your HTML → build.** The full Android project, Google Play Billing (IAP) and AdMob
(banner + interstitial + rewarded) are already wired to the game's bridge.

```
bottle_flip_flutter/
├─ assets/www/index.html        ← PASTE YOUR GAME HTML HERE (replace this file)
├─ lib/config.dart              ← product IDs, AdMob ad unit IDs, privacy URL
├─ lib/main.dart · iap_service.dart · ads_service.dart
├─ android/app/build.gradle.kts ← applicationId (your package name) + signing
├─ android/app/src/main/AndroidManifest.xml ← AdMob App ID
├─ tools/build_aab.sh | .bat    ← one-click Play Store bundle
└─ docs/                        ← technical docs, monetization & ads guide
```

## 1. One-time setup on your computer
1. Install **Flutter 3.27 – 3.35 (stable)** → https://docs.flutter.dev/get-started/install/windows (or macOS/Linux)
2. Install **Android Studio** (it brings the Android SDK + Java 17) and run `flutter doctor --android-licenses`, then `flutter doctor` — all Android items must be green.

## 2. Build in 4 steps
1. **Extract** the zip.
2. **Paste** your game as `assets/www/index.html` (overwrite the existing file).
3. *(Recommended)* change your package name in `android/app/build.gradle.kts`:
   `applicationId = "com.yourcompany.bottleflip"` (must be unique on Google Play, cannot be changed later).
4. Build:
   ```bash
   cd bottle_flip_flutter
   flutter pub get
   flutter run                       # test on a phone / emulator (test ads, test IDs)
   ./tools/build_aab.sh              # Windows: tools\build_aab.bat   → app-release.aab for Google Play
   ./tools/build_apk.sh              # optional: installable .apk for quick testing
   ```
Output bundle: `build/app/outputs/bundle/release/app-release.aab`.
The first build downloads Gradle + dependencies (5–10 minutes).

> It works out of the box with **Google's test ad IDs** and test AdMob App ID. Before publishing, do section 4 and 5.

## 3. Sign the release (Play Store requires your own key)
```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
Create `android/key.properties` (already git-ignored):
```
storePassword=YOUR_PASSWORD
keyPassword=YOUR_PASSWORD
keyAlias=upload
storeFile=C:/full/path/to/upload-keystore.jks
```
`android/app/build.gradle.kts` reads it automatically. Back the keystore up — losing it blocks updates
(enable *Play App Signing* in Play Console for extra safety).

## 4. AdMob (ads)
1. admob.google.com → *Apps → Add app* → copy the **App ID** (`ca-app-pub-XXXX~YYYY`) into
   `android/app/src/main/AndroidManifest.xml` (replace the Google test ID).
2. Create 3 ad units (Banner, Interstitial, Rewarded) → paste them in `lib/config.dart` and set
   `adsTestMode = false`.
3. *Privacy & messaging* → create the consent message (GDPR/US states). The app shows it with Google UMP;
   Settings → "Ad privacy options" re-opens it.
4. Host `app-ads.txt` on your developer website.
Never click your own real ads — use test mode while developing.

| Ad | Behaviour |
|---|---|
| Banner | adaptive, below the game, hidden for VIP / **Remove Ads** |
| Interstitial | only between screens (Next / Replay / Try again), every 2nd chance, ≥ 90 s apart, only after 3 completed levels |
| Rewarded | always optional: revive, +1 ♥ (5/day), +10 🪙 (3/day), ×2 level reward |

## 5. In-app products (Google Play Console → Monetize → Products)
Create these **exact IDs** and activate them. Prices in the game come from Google Play automatically.
| ID | Type | Price idea |
|---|---|---|
| coins_500 / coins_1200 / coins_3000 / coins_7000 / coins_16000 | In-app product (consumable) | 0.99 / 1.99 / 4.99 / 9.99 / 19.99 |
| hearts_5 / hearts_20 | consumable | 0.99 / 2.99 |
| remove_ads | one-time | 3.99 |
| starter_pack | one-time | 1.99 |
| legend_skins | one-time | 2.99 |
| vip_weekly / vip_monthly / vip_yearly | **Subscription** (one base plan each) | 2.99 / 7.99 / 39.99 |

**Test without paying:** Play Console → *Setup → License testing* → add your Gmail → upload the .aab to
*Internal testing* → install from the test link. (Purchases only work from a Play-installed build.)

## 6. Release checklist
- [ ] `applicationId` changed · `key.properties` created · version bumped in `pubspec.yaml` (`version: 1.0.0+1` → `1.0.1+2` …)
- [ ] AdMob App ID + 3 ad unit IDs set · `adsTestMode = false`
- [ ] `privacyUrl` and `packageId` set in `lib/config.dart`
- [ ] Store listing: icon (512×512 — `docs/app_icon_512.png`), screenshots, privacy policy, Data safety (Advertising ID, purchases), content rating, target audience
- [ ] Products created/activated and one test purchase + restore done
- [ ] Optional but recommended: server verification URL (`verifyUrl`) — see docs/MONETIZATION_AND_ADS.md

## 7. Updating the game later
Replace `assets/www/index.html`, raise the version in `pubspec.yaml`, run `tools/build_aab`, upload.

## 8. Troubleshooting
| Problem | Fix |
|---|---|
| `flutter.sdk not set in local.properties` | run `flutter pub get` once inside the project folder |
| Gradle / AGP / Kotlin version warning from Flutter | Flutter prints the exact version it wants — edit the 3 versions in `android/settings.gradle.kts` and `distributionUrl` in `android/gradle/wrapper/gradle-wrapper.properties` accordingly |
| `minSdkVersion` error | already 23; don't lower it (AdMob) |
| White/blank screen | HTML must be exactly `assets/www/index.html` and `flutter pub get` re-run |
| No sound until you tap | normal for browsers/WebViews — the game starts audio on the first tap |
| "Item not found" when buying | product ID not created/active, or app not installed from a Play testing track |
| Rewarded ad says "no ad available" | ads need a few seconds to load; test mode needs internet; new ad units can take hours to fill |
| Dart API error after a package upgrade | `flutter pub upgrade`, follow the analyzer's one-line rename suggestion |

## 9. Bridge protocol (for developers)
Game → Flutter (`BFBridge.postMessage(json)`): `ready, products, buy{id}, restore, ads{on}, rewarded{reason}, interstitial, privacy_options, haptic{ms}, link{what}`
Flutter → Game (`bfNative.onMessage(json)`): `products{items}, purchased{id,tx}, restored{id,tx,silent}, vip{active}, pending, canceled, error, reward{reason,ok}, interstitial`
Also: `bfNative.back()` (true if handled), `bfNative.pause()`, `bfNative.resume()`.
