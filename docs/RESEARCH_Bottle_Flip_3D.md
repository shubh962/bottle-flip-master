# Research — Bottle Flip 3D (Azur Interactive Games)

Sources: Google Play listing `pampam.ibf2` (updated Aug 2026), Apple App Store / Microsoft Store descriptions, aggregator pages, one independent review, and the user's own screen recordings.

## Facts about the original
- Rating 4.1–4.4 stars, 100M+ downloads on Android, hyper-casual, low-poly 3D, offline, ads + VIP subscription.
- Controls: **tap to flip, tap again in the air for a second flip / higher jump**. No hold-to-charge, no steering.
- Goal: land standing up on furniture and reach the finish line; touching the floor loses a heart (revive via ad).
- Rooms with themes (living room, bathroom with sink vanity, ironing board, etc.), 120–200+ levels, objects used as platforms: shelves, tables, chairs, sofas, TV, subwoofers, police car, fridge, desks.
- Systems: gems, **gold bottle caps** that unlock skins, 100+ skins, Endless mode (4 lives), Tasks hub, Challenges, Game Modes, Leaderboard, Triple Jump (3×/day), VIP (2× currency, rare bottles, no ads).
- Complaints: too many ads (including mid-jump), only one heart, a glitch on the moving police car.

## What we adopted (ideas, not assets)
Tap + air-tap controls, furniture platforms, themed rooms, caps/skins, Tasks Hub, Endless (4 lives), Triple Jump, records screen, moving obstacles.

## Where we deliberately differ
- **Fair ads:** rewarded ads are always optional, interstitials only at natural breaks with strict caps, one-time **Remove Ads** and VIP remove banner/interstitial. No timers, no forced ads mid-jump.
- Deterministic physics, calculated trajectories, solver-verified levels.
- Seamless level-to-level continuity (the next level starts where the last ended).
- Moving platforms carry the bottle correctly (fixes the reviewer's police-car complaint) — covered by tests.
- Original art, sounds and code; nothing copied.

## Still to build for full parity
Online leaderboard, VIP/IAP, rewarded-ad hooks (optional), 100+ skins, more rooms/levels, collect quests with bottle caps events, push notifications.
