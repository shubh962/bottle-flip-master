# Google Play compliance cheat-sheet — Bottle Flip Master

> Helper notes, not legal advice. Policies change — always re-check the current Play Console forms.

## 1. Pages you must publish
| Requirement | File | Where to enter it |
|---|---|---|
| Privacy policy (public https URL, not PDF) | `legal/privacy-policy.html` | Play Console → App content → Privacy policy; also in the store listing |
| Terms of Service | `legal/terms-of-service.html` | Settings link in the game + your website |
| Subscription / refund terms | `legal/subscription-terms.html` | Linked from the VIP screen and Settings |
| Data deletion instructions | `legal/data-deletion.html` | Play Console → Data safety → "Data deletion" link |
| app-ads.txt | `legal/app-ads.txt` | Root of your developer website (AdMob ad verification) |
Set `LEGAL` in `bottle-flip.html` and `legalBase` in `lib/config.dart` to the folder URL.

## 2. Data safety form (matches how the app is built)
| Question | Answer |
|---|---|
| Does the app collect or share required user data types? | **Yes** |
| Is all data encrypted in transit? | Yes (Google SDKs use HTTPS) |
| Can users request data deletion? | Yes — link to `data-deletion.html` (no accounts; local data) |
| **Device or other IDs** (Advertising ID) | Collected **and shared** (Google AdMob) — purpose: **Advertising or marketing** (and Analytics if you add it) |
| **App info and performance** – crash logs / diagnostics | Only if you add Crashlytics/Analytics → collected, purpose: Analytics / App functionality |
| **Purchase history** | Optional: Google Play handles purchases; declare only if you store order IDs on a server |
| Location, personal info (name, email…), photos, contacts, audio, health | **Not collected** |
Declare *data shared with third parties* = AdMob. Keep the form in sync with `privacy-policy.html`.

## 3. App content declarations
- **Ads:** Yes (AdMob banner, interstitial, rewarded).
- **In-app purchases:** Yes (consumables, one-time, subscriptions).
- **Target audience:** choose **13+ / 18+** (not "under 13"). If you target children, Google's *Families Policy* applies: use `childDirected = true`, Families-certified ad setup, no personalised ads, and a parental gate — a different, stricter setup.
- **Content rating (IARC questionnaire):** cartoon/mild; no violence, sexual content, gambling, user-generated content or chat. Expect an "Everyone"/PEGI 3-type rating; purchases and ads are flagged automatically.
- **Government apps / news / health / financial:** No.
- **Advertising ID permission:** declare "uses Advertising ID" (manifest already has `AD_ID`).

## 4. Subscription rules (VIP)
- Show price, billing period and renewal clearly before purchase (done on the VIP tab) and link to cancellation (Settings → Subscriptions & refunds).
- Offer **Restore purchases** (Settings).
- Benefits must be delivered as described (2× gems, 5 hearts, free revive, daily gift, VIP bottles, no banner/interstitial).
- Create each subscription with exactly one base plan; mention any free trial in the listing.

## 5. Ads policy checklist
- [ ] Interstitials only at natural breaks (after level complete / retry) — implemented, capped.
- [ ] Rewarded ads are opt-in and clearly labelled — implemented.
- [ ] No ads covering buttons; banner sits below the game — implemented.
- [ ] Consent (UMP) shown in EEA/UK; "Ad privacy options" button in Settings — implemented.
- [ ] Do not click your own ads; use test IDs until release (`adsTestMode`).

## 6. Store listing assets
- App icon 512×512 (`docs/app_icon_512.png`), feature graphic 1024×500, 2–8 phone screenshots (portrait 9:16), short description (≤80 chars), full description (≤4000), 20–30 s promo video.
- No misleading claims, no "#1", no competitor names; do not mention features you don't have; accurately describe ads and purchases ("Contains ads · In-app purchases").
- Contact email and website in the listing.

## 7. Technical release checks
- [ ] Target API level = current Play requirement (set by Flutter's `flutter.targetSdkVersion`; update Flutter if Play asks).
- [ ] 64-bit build (default), app bundle (.aab), Play App Signing on.
- [ ] Billing Library 7+ (provided by `in_app_purchase_android` — keep packages updated).
- [ ] Test on internal testing track with license testers: purchase, cancel, restore, subscription.
- [ ] New personal developer accounts: follow Google's closed-testing requirement before production (check current rules).

## 8. Accessibility & quality (helps ratings and policy)
- Bottle size (85–180 %) and high-visibility glow in Settings and in-game buttons; reduced-motion respected; haptics/sound toggles; auto graphics quality.
