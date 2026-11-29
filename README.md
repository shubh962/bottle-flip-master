# Bottle Flip Master: 3D Jump

[![Google Play](https://img.shields.io/badge/Google_Play-Download-414141?style=for-the-badge&logo=google-play&logoColor=white)](https://play.google.com/store/apps/details?id=com.shubham.bottleflip)
![Flutter](https://img.shields.io/badge/Flutter-3.24%2B-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Version](https://img.shields.io/badge/Version-1.0.3-green?style=for-the-badge)

**Bottle Flip Master: 3D Jump** is an arcade physics bottle-flipping mobile game built with an HTML5 Canvas game engine inside a Flutter Android wrapper, featuring Google Play Billing (consumables, non-consumables, and VIP subscriptions) and Google AdMob monetization.

📲 **Download on Google Play:** [Bottle Flip Master: 3D Jump](https://play.google.com/store/apps/details?id=com.shubham.bottleflip)

---

## Features

- **Physics-Based Bottle Flipping:** Responsive swipe-to-flip mechanics with combo streaks, precision landings, and progressive difficulty.
- **Unlockable Bottles & Themes:** Collect coins through gameplay or shop packs to unlock custom bottles and environments.
- **VIP Membership:** Weekly, monthly, and yearly auto-renewing VIP plans that remove banner and interstitial ads and unlock exclusive rewards.
- **Native Play Billing Integration:** Supports one-time coin packs, permanent ad removal, and auto-renewing subscriptions with purchase restoration.
- **AdMob Monetization:** Integrated banner, interstitial, and rewarded video ads.

---

## Tech Stack

- **Framework:** Flutter (`>=3.24.0`) & Dart (`>=3.3.0 <4.0.0`)
- **Game Engine:** HTML5 / JavaScript rendered via `webview_flutter` (`^4.10.0`)
- **Monetization:** `in_app_purchase` (`^3.2.0`), `google_mobile_ads` (`^5.2.0`)
- **Utilities:** `url_launcher`, `http`

---

## Project Structure

```text
bottle_flip_flutter/
├── android/          # Android native configuration, Gradle & signing setup
├── assets/www/       # HTML5 game assets and core gameplay logic
├── docs/             # Build, release, and Play Console setup notes
├── legal/            # Privacy policy and terms documentation
├── lib/              # Flutter shell, WebView bridge, AdMob & Play Billing handlers
├── test/             # Widget and unit tests
├── tools/            # Helper build/asset scripts
└── pubspec.yaml      # Dependencies and app versioning (1.0.3+3)
