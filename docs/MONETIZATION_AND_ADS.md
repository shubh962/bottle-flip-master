# Monetization, IAP & Ads — design and compliance notes

## 1. Currencies
| Currency | How you get it | What it buys |
|---|---|---|
| ◆ Gems (soft) | Play: perfect landings, level rewards, tasks, daily bonus (×2 for VIP) | Mid-price skins |
| ◎ Gold caps | Collect in levels | Cap skins |
| 🪙 **Coins (premium)** | **IAP packs**, streak day 7, ad rewards, Starter/Remove-Ads bonus | Premium bottles (150–400), 5 hearts (25), Triple-Jump refill (15), level skip (40), revive (5) |
| ♥ **Hearts (lives inventory)** | 3 free, +1 every 20 min (max 3 free), daily bonus, ad (5/day), IAP, coins | Revive (1 ♥ = 2 hearts back) |

## 2. IAP catalogue (IDs must match Play Console)
Coins `coins_500/1200/3000/7000/16000` · Hearts `hearts_5/20` · One-time `remove_ads`, `starter_pack`, `legend_skins` · Subscriptions `vip_weekly/monthly/yearly`.

Why this ladder sells: a **cheap entry** ($0.99), **anchor** at $4.99 labelled *Most popular*, **best value** at $19.99, a **one-time Starter Pack** shown after the 3rd completed level (max twice), and **VIP** with daily gifts that creates a habit. *Remove Ads* is a classic high-conversion one-time purchase for ad-supported games.

VIP perks: 2× gems, 5 hearts/level, 1 free revive/level, +20 🪙 +3 ♥ daily, 2 exclusive bottles, no banner/interstitial.

## 3. Ads (AdMob)
| Format | Where | Frequency control |
|---|---|---|
| Banner | Below the game (Flutter layout) | Off for VIP / Remove Ads |
| Interstitial | Between screens: Next level / Replay / Try again | every 2nd chance, ≥ 90 s apart, only after 3 completed levels, never during play, off for VIP / Remove Ads |
| Rewarded | Revive, +1 ♥ (5/day), +10 🪙 (3/day), ×2 level reward | Always opt-in; available even to VIP |

Rules followed (AdMob/Play policy): interstitials only at natural breaks; no accidental-click placements; rewarded is clearly labelled and optional; ads paused/muted audio while showing; consent via Google **UMP** form (Settings → "Ad privacy options" re-opens it).

## 4. Compliance checklist
- Privacy policy URL (in-app + Play listing). Mention: ads (AdMob), purchases (Google Play Billing), local storage, no account.
- Play Console: **Data safety** (Advertising ID, purchase history), **Ads = Yes**, content rating, target audience.
- **Children:** if kids under 13 are part of the target audience, Google's *Families Policy* applies: set `childDirected = true`, use only Families-certified ad setup, no personalised ads, and consider a parental gate before purchases. If you target general audiences (13+) keep `false`.
- Subscriptions: show price + renewal period (done) and a way to manage (Play → Subscriptions); offer "Restore purchases" (done).
- No randomised paid rewards (no loot boxes) — everything is a fixed, clearly described bundle.
- Tell users that "TEST MODE" purchases in the HTML preview are not charged.

## 5. Security notes (important for real money)
The game stores balances in `localStorage` (easy to edit on a rooted phone). For a serious launch:
1. Set `BfConfig.verifyUrl` to a small backend that validates the purchase token with the Google Play Developer API (`purchases.products.get / subscriptionsv2.get`) and answers `{"valid":true}`.
2. Preferably also keep coin/heart balances on that backend (account + cloud save).
3. Use Google Play **Real-time developer notifications** to learn about subscription renewals, cancellations and refunds.
4. Enable Play Integrity if you add server-side rewards.

## 6. Analytics events worth adding (hook points)
`level_start/complete/fail`, `revive_prompt` + choice, `store_open(tab)`, `iap_purchase(id)`, `ad_impression(format, placement)`, `ad_reward(reason)`, `vip_start`, `daily_claim`, `task_claim`. Track D1/D7/D30 retention, ARPDAU, payer conversion, ad ARPDAU. Tune: coin pack mix, interstitial cap (2 → 3), hearts regeneration time (20 → 30 min), Starter Pack timing.

## 7. Testing matrix
Fresh install · purchase each product (license tester) · cancel mid-purchase · airplane mode · reinstall + Restore · subscribe + cancel · ad load failure (airplane mode) · EEA consent form · Remove Ads → banner disappears immediately · VIP → no interstitials · rewarded closed early → no reward.
