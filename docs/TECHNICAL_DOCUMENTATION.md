# Bottle Flip Master — Technical Documentation

Version 1.2 · single-file HTML5 game · last updated 24 Oct 2026

---

## 1. Overview

Bottle Flip Master is a one-tap, side-scrolling arcade game. A plastic water bottle flips from one piece of furniture to the next. The player taps to flip, taps again in the air (up to 3 times per jump) to travel further, and must land the bottle upright. Missing costs a heart (4 hearts per level).

| Item | Value |
|---|---|
| Deliverable | `bottle-flip.html` (one self-contained file, ~72 KB) |
| Tests | `tests/bottle-flip.test.js` (190 checks, Node.js only) |
| Levels | 32 built-in (4 rooms × 8) + Endless mode + Daily challenge |
| Platforms | Any modern browser, mobile-first (portrait), works on desktop |
| Network | Only Google Fonts (Fredoka). Game works offline with fallback fonts |

---

## 2. Tech stack

| Layer | Technology | Why |
|---|---|---|
| Rendering | HTML5 Canvas 2D (`CanvasRenderingContext2D`, `Path2D`, gradients, `roundRect`) | No dependencies, fast, 60 fps on mid-range phones |
| Game logic | Vanilla JavaScript (ES2020), no framework, no bundler | Zero build step, tiny size |
| Physics | Custom fixed-timestep rigid-body (1/120 s) | Deterministic, fully testable |
| UI | DOM + CSS (glassmorphism, CSS animations, `conic-gradient` ring) | Easy to restyle, accessible text |
| Audio | Web Audio API — all sounds synthesized (oscillators + filtered noise) | No audio files, no loading time |
| Voice cheers | Web Speech API (`speechSynthesis`) | Optional "Wow! Amazing!" callouts |
| Haptics | Vibration API (`navigator.vibrate`) | Tactile landing/miss feedback |
| Storage | `localStorage` key `bf2` (JSON) | Progress, gems, skins, settings |
| Fonts | Google Fonts "Fredoka" with `ui-rounded` / system fallback | Premium rounded look |
| Tests | Node.js `vm` module with stubbed DOM/Canvas | No browser or test framework needed |

Browser APIs used: Canvas 2D, Web Audio, Web Speech, Vibration, localStorage, Page Visibility (auto-pause), Pointer Events, CSS `env(safe-area-inset-*)`.

---

## 3. Source layout (inside `bottle-flip.html`)

The `<script>` is organised in labelled sections:

| Section | Contents |
|---|---|
| State | `S` (save data), skins `SK`, load/sanitise/save |
| Audio | `A` synthesizer object, `sfx()`, `music()`, `vib()` |
| Levels | `prm(d)` difficulty curve, `reach()`, `hopOK()`/`trj()` verifier, `gen()`, `dailyLv()` |
| Physics | constants, `low()`, `stepB()`, `flap()`, `land()`, `lose()`, `upd()` |
| Input | `down()`, pointer/keyboard listeners, tap sensitivity |
| HUD & screens | `menu()`, `levels()`, `shop()`, `settings()`, `pause()`, `over()`, `win()`, `nextLevel()` |
| Rendering | `bottle()`, `plat()` (furniture), `decor()`, `wall()`, `predict()`, `draw()`, main loop |

---

## 4. Game rules

- Tap on a platform → bottle flips forward (initial lift `vy=9.6`, `vx=4.4`).
- Tap in the air → extra lift (`vy=7.4`) and forward push (`vx += 2.4`, cap 8.5). Max **3 air taps per jump**; they refill on every landing.
- Landing upright (within the level's angle tolerance) → bottle **stands**. Otherwise it **tips over** and slides off the platform (it never rests tilted).
- Falling to the floor → lose a heart, respawn standing on the last safe platform.
- 0 hearts → revive ring (50 gems, 2 hearts) or game over.
- Standing on the finish platform → level complete. Stars: 1 for finishing, +1 for ≥3 hearts left, +1 for ≥50 % perfect landings.
- **Perfect landing** (angle error < 35 % of tolerance) → +2 gems, cheer, combo.
- Boundaries: an invisible/visible wall flush with the finish platform's right edge and the start platform's left edge. The bottle can never leave the room.

---

## 5. Physics model

Fixed timestep `1/120 s`, accumulator loop, frame time capped at 50 ms.

| Constant | Value | Meaning |
|---|---|---|
| `g0` | 22 | gravity (m/s²) |
| `H`, `HW` | 0.62, 0.12 | bottle height, half-width (m) |
| Launch | `vx 4.4, vy 9.6` | first tap |
| Air tap | `vy 7.4, vx +2.4 (max 8.5)` | extra taps |
| Spin | `w = 7.45 rad/s` | **fixed**, no randomness |
| Air taps | 3 per jump | `AIR` |

**Upright assist.** While falling, a critically damped spring pulls the bottle toward the nearest upright angle: `k = as·90`, damping `2√k`. `as = 1 − 0.45·d` (strong on easy levels, weaker on hard ones).

**Landing.** The lowest of the 4 body corners is tested against each platform's top. If the angle error `|n| < tol` → stand. If the bottle lands cap-down → small bounce. Otherwise → `tip` mode (slides to the nearer edge, then falls). Tip direction is forced away from the start/finish walls so the bottle can never get stuck.

**Corner / edge protection (fix for the "bottle drops after hitting a sofa/table corner" bug).**
1. The landing window extends 0.12 m past each edge.
2. If the lowest corner is less than 0.34 m below a platform's top while the centre is within `HW` of its horizontal span, the contact is treated as a *landing* (step-up), not a side hit.
3. On landing, the bottle's centre is clamped to at least 0.07 m inside the platform edges.
4. Only deep side impacts (bottle clearly below the top) bounce the bottle away.
This is verified by 1,008 synthetic corner-clip cases in the test suite.

**Determinism.** The physics uses no random numbers. The same taps at the same times always give the same result. Randomness is limited to cosmetics (particles, which cheer word is shown, sound pitch jitter).

**Trajectory preview.** `predict()` runs the real `stepB()` on a copy of the bottle (as if you tapped now) and draws dots plus a landing ring (green = upright landing predicted, orange = would tip). Preview length shrinks on harder tiers; the ring is hidden on Expert.

---

## 6. Level system

### 6.1 Difficulty curve

`d = level / 23` (0 → 1). Parameters are linear interpolations:

| Parameter | d = 0 (L1) | d = 1 (L24) |
|---|---|---|
| Gap between furniture | 1.1 – 2.3 m | 3.0 – 5.0 m |
| Platform width | 2.4 – 3.3 m | 1.1 – 1.6 m |
| Height change per hop | ±0.3 m | ±1.1 m |
| Landing tolerance | 1.10 rad | 0.55 rad |
| Upright assist | 1.00 | 0.55 |
| Moving platforms | 0 % | up to 45 % |
| Path length | 20 m | ~118 m |

Tier labels: Easy (L1–6), Medium (L7–12), Hard (L13–18), Expert (L19–24).

### 6.2 Furniture

Type is derived from height and width (`kind()`): `desk`, `sofa` (low & wide), `chair` (low & narrow), `table`, `fridge` (tall & narrow), `shelf` (high, wall-mounted), `cart` (moving). Solid pieces extend to the floor; shelves and carts are slabs only.

### 6.3 Generation (calculated, not random)

1. A seeded PRNG (`mulberry32`, seed `1000 + level·77`, or a date hash for the daily challenge) proposes each next platform.
2. `reach(dy)` brute-forces the maximum horizontal distance for a height change and caps the gap (70 % safety factor).
3. `hopOK()` replays pre-computed trajectories (`trj()`, all tap schedules of ≤3 taps on a 0.14 s grid) from the middle of the current platform. A hop is accepted only if some schedule lands inside the target (0.3 m safety margin) with angle error `< 0.8·tol`.
4. If a hop fails, the generator retries: shorten the gap → widen the platform → move it closer in height (6 attempts).
5. The final platform is always the **finish platform**, fixed at `y = 1.2, w = 3, desk`, placed with the same verification.

Generation takes ~0.25 s per level on desktop.

### 6.4 Continuity

Every level starts **and** ends on an identical platform (`y 1.2, w 3, desk`). `nextLevel()`:
- generates the next level,
- keeps the bottle at the exact same spot on that platform and the camera at the same screen position,
- accumulates a world offset `G.off` so the wall decor and floor lines continue seamlessly,
- keeps earlier furniture drawn behind (`G.hist`, non-colliding, last 14 m),
- fades the old finish wall out over ~1.2 s and shows a "Level N" banner.

Starting a level from the menu begins fresh at the start platform.

---

## 7. Controls & sensitivity

- Tap anywhere (touch/mouse) or press Space.
- **Tap sensitivity** (Settings, 5 steps) = minimum time between accepted taps: `[0.24, 0.16, 0.10, 0.07, 0.04] s`. Default 3 (0.10 s). Low ignores accidental double taps; Max reacts to the fastest tapping.
- Page Visibility API auto-pauses when the tab/app is hidden.

---

## 8. Audio design

All sounds are generated at runtime (`A.tone`, `A.noise` with band-pass sweeps). Pitch is jittered ±3.5 % so repeats do not sound identical.

| Event | Sound |
|---|---|
| Flip | Band-passed whoosh + plastic crinkle ticks |
| Air tap | Shorter, brighter whoosh |
| Land | Body thud + hollow resonance + water slosh, **tuned per furniture** (desk woody, sofa soft, fridge metallic ring, shelf hollow) |
| Perfect | 4-note sparkle + air shimmer |
| Tip over | 5 decaying knocks |
| Bounce / wall bump | Short thump |
| Fall | Impact boom, 3 decaying bounces, slosh |
| Heart lost | Descending sawtooth |
| Combo | Rising notes (up to 4) |
| Win / lose | Fanfare / descending triangle |
| UI | click, coin |
| Music | Soft pentatonic triangle loop (toggle) |

Toggles: Sound effects, Music, Voice cheers, Vibration.

---

## 9. Reactions (comments)

Big banner (`#cm`) plus optional spoken voice: "Amazing!", "Wow!", "Awesome!", "Perfect!", "Smooth!" (perfect landing) · "Combo xN 🔥" (3+ perfects) · "Unstoppable!" (5+) · "Huge jump! 🚀" (>8 m) · "Wow! Edge landing!" / "Phew! Close one!" (edge) · "So close!", "Oops!", "Try again!", "Missed it!" (miss) · "Last heart! Careful" · "Level N" · "Legendary! ★★★" / "Great job!" (win).

---

## 10. Screens & retention

Flow: Loading → Home (live demo behind) → Play / Levels / Daily / Challenge / Skins / Settings → Game → Pause · Revive ring · Game over · Results → Next level (continues in place).

| Retention feature | Detail |
|---|---|
| Daily bonus | 20 gems × streak day (max 7×); streak resets if a day is missed |
| Daily challenge | Same level for everyone each date (seeded by date string), +60 gems once per day |
| Stars & unlocks | Level N+1 unlocks after ≥1 star on level N; 3 stars per level |
| Personal best | Best distance shown on home and results |
| Skins | 6 bottle skins, 0–400 gems |
| Gems | +2 per perfect, 20 + 10×stars per level, daily rewards; sinks: skins, revive (50) |
| Continuity | Next level begins where the last ended |
| Notification badges | Daily bonus and challenge dots on the home menu |

### Save data (`localStorage["bf2"]`)

```json
{"gems":0,"best":0,"stars":[],"skin":0,"own":[0],"snd":1,"mus":1,"hap":1,
 "voice":1,"sens":3,"day":"","streak":0,"dd":""}
```
All fields are sanitised on load (bad JSON, wrong types, out-of-range values fall back to defaults).

---

## 11. Rendering notes (3D look)

Pseudo-3D in a 2D canvas: oblique top and side faces on furniture, shaded gradients, contact shadows, wall shadow, soft vignette, floor perspective lines that scroll with the camera, and wall decor that scrolls at 0.82× speed for parallax. The bottle is drawn from a bezier outline with plastic gradient, tilting water, label (skin colour), ridged cap and highlight. Scale: `s = min(W/8, H/7.5)` pixels per metre; floor line at 66 % of the screen height.

---

## 12. Testing

Run: `node tests/bottle-flip.test.js bottle-flip.html` (about 2–4 minutes; most time is the solvability solver).

The harness loads the game's script in a Node `vm` with stubbed DOM/Canvas/Audio, then drives the real game code.

| # | Group | What is verified |
|---|---|---|
| 1 | Corrupt storage | invalid JSON / null / wrong types do not crash |
| 2 | Level validity | all 24 levels: no overlap, heights in range, finish exists |
| 3 | Tap spam | air taps per jump ≤ limit, no NaN, hearts in range |
| 4 | Idle | 60 s idle loses nothing |
| 5 | Wrong-state input | taps ignored while paused / over / respawning |
| 6 | Economy abuse | no double-claim, no double-buy, no buy without gems, no revive while alive |
| 7 | Screen sizes | 0×0, 320×480, 1920×1080, 200×2000 render without errors |
| 8 | Random tapping | 40 rounds, no crash |
| 9 | **Solvability** | a solver finds tap timings and replays them in the live game: **all 24 levels** and **14 daily seeds** are completed |
| 10 | Realism | upright landing snaps to 0°; side landing tips; toppled bottle leaves platform; respawn upright |
| 11 | Demo loop | 2 min attract mode, no NaN |
| 13 | Sensitivity | low ignores fast taps, max accepts them, bad values clamped |
| 14 | Reactions | perfect landing and a miss both show a comment |
| 15 | Scaling | path length, platform count, gaps, widths, tolerance all trend with level |
| 16 | **Corner collisions** | 1,008 corner-clip cases on every furniture type land on top |
| 17 | Edge approach | descending within ±0.1 m of an edge always lands |
| 18 | **Determinism** | identical taps with different random generators give identical results |
| 19 | **Boundaries** | bottle never passes the finish wall or start wall |
| 20 | **Continuity** | next level keeps platform, bottle spot, camera position; offsets chain across levels |
| 21 | Start == finish spec | every level can chain into any other |
| 22 | Preview accuracy | predicted landing matches the real flight (platform and x within 0.2 m) |
| 23 | Wall soft-lock | a topple on the finish platform slides away from the wall |

Manual test checklist (not automatable here): audio on iOS Safari/Android Chrome after first tap; vibration; notch/safe-area layout; low-end phone frame rate; background/foreground pause; very small and very large screens; speech voices per device.

---

## 13. How to extend

| Task | How |
|---|---|
| More levels | Raise `LV` (difficulty scales automatically via `d = i/(LV-1)`). Add tests automatically via the solver loop |
| Tune difficulty | Edit `prm(d)` (gaps, widths, tolerance, assist, moving share) then re-run the tests |
| New furniture | Add a case in `kind()`, a drawing branch in `plat()`, a colour in the 3D top-face table and a sound profile in `A.land` |
| New skin | Append to `SK` `[name, colour, darker colour, price]` |
| New sounds | Add a method on `A` and call `sfx('name')` |
| New environments (kitchen, garden) | Replace `decor()` and the wall/floor colours; keep physics unchanged |
| Add a level pack | Pass a different seed base in `start()` |
| Change tap feel | Edit `CD` (cooldowns) or flap constants (re-run solver tests afterwards) |

Rule of thumb: **any change to physics constants must also be mirrored in `trj()`/`hopRaw()` (generator) and the test planner**, then the full suite re-run.

---

## 14. Production checklist & roadmap

Done: offline-capable single file, deterministic physics, input throttling, state sanitising, auto-pause, safe-area layout, dark-mode tokens, solver-verified levels.

Not included (needs backend/SDKs/assets):
- Rewarded ads / interstitials (the revive ring is gem-based; plug an ad SDK into `revivePrompt()`).
- Online leaderboards, cloud save, accounts.
- Analytics events (level start/complete/fail, revive, purchase, retention day-N). Suggested hook points: `start()`, `win()`, `over()`, `lose()`, `buy()`, `claim()`.
- In-app purchases, push notifications for the daily bonus.
- PWA manifest + service worker (install-to-home-screen, full offline fonts).
- Real 3D (Three.js) or authored art/sound assets; localisation (all strings are inline).
- Accessibility extras: reduced-motion option, colour-blind-safe markers, screen-reader labels on buttons.

Suggested next steps: analytics → PWA wrapper → leaderboard → new rooms (kitchen, garden, office) → seasonal events.

---

## 15. Glossary

- **Hop** – one jump from a platform to the next.
- **Tap schedule** – the times of the air taps within a hop.
- **Reach** – the maximum horizontal distance achievable for a given height change.
- **Tolerance (`tol`)** – the allowed angle error (radians) for a standing landing.
- **Assist (`as`)** – strength of the spring that pulls the bottle upright while falling.
- **Continuity offset (`G.off`)** – accumulated world shift that keeps scenery seamless across chained levels.


---

## 16. v1.2 additions (competitive research → features)

Research sources: Google Play listing for *Bottle Flip 3D* (package `pampam.ibf2`, Azur Interactive Games), store/aggregator descriptions, and a third-party review. See `docs/RESEARCH_Bottle_Flip_3D.md`. All art, code and audio here are original; only game *ideas* (tap-to-flip, rooms, objects as platforms, endless mode, tasks, caps, triple jump) were adopted.

### Rooms (worlds)
`worldOf(i)` = 8 levels per room: **Living Room → Laundry & Bath → Garden → Party Night**. Each room has its own sky/wall, floor, light effects (dust motes, sun rays, disco beams), decor and music loop. Rooms cross-fade when you chain into the next one.

### Furniture / objects (`kind()`)
| Room | Objects |
|---|---|
| Living Room | desk, sofa, chair, table, **TV**, **piano**, shelf, gumball machine |
| Laundry & Bath | vanity (sink), books, washer, **bathtub**, fridge, table, shelf |
| Garden | log bench, tree stump, **rock**, **mushroom** 🍄, branch |
| Party Night | stage speakers, subwoofer, **drum**, **present**, TV, sofa, chair, gumball, books |
| Moving | toy **police car** on a rail (all rooms) |

Each object has its own landing sound (`A.land` table) and a small squash/pulse animation (speakers pulse their cone).

### Difficulty & distance
- Path length: `32 + 4.5·level` m (level 1 ≈ 33 m, level 32 ≈ 170 m). Endless chunks 34–74 m. Daily 60 m.
- `prm(d)` uses an eased curve so levels 1–8 already differ: gaps 1.3→3.4 m, widths 2.2→0.95 m (eased `d^0.8`), tolerance 0.95→0.45 rad, assist 1.0→0.5.
- Moving platforms from level 2 (`mv = (d−0.03)·1.3`, max 50 %); speed scales with `d`.
- **Crumbling platforms** (from ~level 7, up to 20 %): break 0.9 s after you land; they return on respawn; respawn always happens on solid ground.
- Per-level style (`seed % 3`): normal, *climb* (taller hops, shorter gaps) or *leap* (longer gaps, flatter).
- Generator verifies every hop with real tap schedules (`hopOK`), so every level — including daily and endless chunks — is solvable.

### Other
- **Gold caps**: collectible along every level; spend on cap-priced skins (Ruby, Aqua, Galaxy).
- **Tasks Hub**: 3 daily tasks (pool of 6) with claimable gem rewards.
- **Endless mode**: 4 lives, +1 heart per chunk, seamless chunk chaining, personal best.
- **Triple Jump**: 3 charges/day, +3 air taps (max 6).
- **Tutorial only on level 1** (finger, dashed arrow, trajectory preview, coach text). No hints elsewhere.
- **Graphics**: floor reflections, motion trail, squash on landing, condensation + rim light on the bottle, grain on surfaces, per-level colour tint, progress track HUD.
- **Audio**: music per room (marimba, birds, 4-on-the-floor beat), heartbeat at 1 heart, crumble/crash, star dings, tick on revive ring, world whoosh.

### Test additions (190 checks total)
Tutorial only on level 1 · room→level mapping and furniture sets · gold caps (placement, collect once, spend) · Tasks Hub (3 distinct, cap, claim once, daily reset) · Triple Jump · Endless (chaining, hearts, distance) · room cross-fade · crumbling platforms · early levels 1–8 are all different, longer and steadily harder · all 32 levels + 14 daily seeds + 5 endless chunks solved.


---

## 17. v1.3 — Monetization, Flutter wrapper

**Currencies & hearts.** New premium currency 🪙 *coins* (IAP) and a hearts inventory `S.hr {n,t}` with free regeneration (1 per 20 min up to 3; purchased hearts can exceed 3). Revive priority: free VIP revive → 1 heart → 5 coins → 50 gems. Level skip costs 40 coins (or a rewarded ad).

**VIP** (`S.vipU` expiry timestamp): ×2 gems (`addG`), 5 hearts per level (`maxH`), 1 free revive per level, daily +20 🪙 +3 ♥, VIP bottles, no banner/interstitial (`adsOn`).

**Store** (`store(tab)`): Coins · Hearts · VIP · Offers, product table `PR` (IDs identical to Play Console), prices overwritten by Google Play via the `products` message. Purchases are idempotent (`S.tx` keeps the last 60 transaction ids; one-time products tracked in `S.owned`).

**Ads** (`showRewarded`, `adThen`, banner via `{type:'ads',on}`): see docs/MONETIZATION_AND_ADS.md. In a normal browser the game simulates ads/purchases with a "TEST" toast/modal so everything can be played and tested without the native app.

**Bridge protocol.**
Game → native (`BFBridge.postMessage(json)`): `ready, products{ids}, buy{id}, restore, ads{on}, rewarded{reason}, interstitial, privacy_options, haptic{ms}, link{what}`.
Native → game (`bfNative.onMessage(json)`): `products{items}, purchased{id,tx}, restored{id,tx,silent}, vip{active}, pending, canceled, error, reward{reason,ok}, interstitial`.
Also `bfNative.back()`, `.pause()`, `.resume()`.

**Flutter project** (`bottle_flip_flutter/`): `lib/main.dart` (WebView host, back button, lifecycle, banner slot), `lib/iap_service.dart` (in_app_purchase, optional server verification), `lib/ads_service.dart` (google_mobile_ads + UMP consent), `lib/config.dart` (all IDs), complete `android/` project, `tools/build_aab.sh|bat`, `README_BUILD.md` (build, signing, Play Console, AdMob steps).

**Tests (156).** Added: coins/hearts/VIP economy, heart regeneration, revive priority, store tabs, test-mode purchases, bridge messages (buy/restore/ready/ads), purchase de-duplication, one-time products, Remove Ads → banner off, interstitial cadence, rewarded flows (success / failure / timeout), daily ad caps, skip-level, sanitising of new save fields.

**Known limits.** Balances live on the device (see security notes); the Dart code could not be compiled in the authoring environment — run `flutter analyze` after `setup`.


---

## 18. v1.4 — Jelly landing, stairs and 36 objects

**Jelly (sponge) landing.** Every landing starts a damped spring (`b.js`): vertical *squash* `s` (stiffness 190, damping 9.5) with matching width bulge, a sideways *shear* `k` (leans in the direction of travel; stiffness 160, damping 7) and an optional visual *hop* `hy`. The bottle is scaled about its base with `X.transform(1+0.45s, 0, −k, 1−0.55s, 0, 0)`, so the cap sways more than the base — like a sponge. Squash size = `SOFT[kind] × (0.35 + 0.35·impact)`: desk 0.3, sofa 0.6, bed 0.85, beanbag 1.0, mushroom 1.1. Takeoff has a wind-up squash; flight stretches with vertical speed. Visual only — physics is unchanged, so levels stay solvable.

**Unique twist: "Springy!"** Landing on soft objects (SOFT ≥ 0.8: bed, beanbag, mushroom, tire) gives **+1 bonus air tap** for the next jump (max 6).

**Stairs.** Generated as 3 contiguous steps (1.3 m each) rising or falling 0.42 m; every step is solid, can be landed on, and risers use the corner step-up logic. The generator verifies the hop **from the first and the last step** of a staircase, so no position on the stairs is a dead end.

**New objects (36 in total).** Living Room: TV, piano, bookcase (full of books), bed, gumball machine, sofa, chair, desk. Laundry & Bath: fridge, microwave, ironing board, vanity, washer, bathtub, books. Garden: mushroom, stump, rock, tire stack, barrel, log bench, branch. Party Night: speakers, stage, drum, cake with candles, present, beanbag, TV, chair. All rooms: stairs and the toy police car (moving). Each has its own landing sound.

**Generator hardening.** Up to 12 repair attempts per hop (shorten gap → widen → adjust height); from attempt 7 a moving platform becomes static, so every level stays solvable.

**Tests (164).** Added: jelly spring behaviour (starts, oscillates, settles; soft > hard; bonus tap), stairs geometry and risers, ≥26 distinct objects, plus trend checks that ignore stair steps.

---

## 19. v1.5 — Home screen redesign (simplified, retention-first)

Old home: 7 side buttons, sound toggles and a round Play button. New home has one clear path:

| Zone | Content | Why |
|---|---|---|
| Header | 3 glass pills (♥ hearts with next-heart timer, 🪙 coins, ◆ gems, each with a “+” that opens the Store) and ⚙ settings | Shows what the player can spend; every pill is a shop shortcut |
| Hero | Logo + live gameplay demo behind it | Premium feel, shows the game instantly |
| Gift / streak | Glowing **Daily gift** banner when claimable; otherwise a 7-day flame streak | Daily-return hook (loss aversion on the streak) |
| Primary CTA | One big **PLAY / CONTINUE** button with room name + level + progress bar | One obvious action |
| Secondary | **Endless** and **Daily challenge** (NEW badge) | Only shown after the first completed level, so new players see just PLAY |
| Dock | Store · Skins · **VIP** · Tasks (badge) · Levels | 5 bottom tabs instead of 7 scattered buttons |

Moved to Settings: sound / music / voice / vibration toggles, sensitivity, **My records**, restore purchases, privacy. First-session players see only the Play button, the pills and the dock.
Tests: 165 (added: home screen builds for 6 player states).

---

## 20. v1.6 — 7 rooms, 62 objects, collection, accessibility, production safeguards

**Rooms (themes).** Living Room → Sweet Kitchen → Laundry & Bath → Garden → Winter Cabin → Party Night → Space Station (`WORDER`). 42 levels = 7 rooms × 6. Every room has its own palette, parallax decor, light effects and music loop (kitchen pizzicato, winter bells, space drone). A "ROOM n OF 7" title card plays when you enter a new room.

**Objects: 62** (`KN`). New: aquarium (animated fish + bubbles), jukebox, piano, bookcase, bed, stove, counter, cookie jar, pot (steam), conveyor belt, toaster (pops toast), cupcakes, snowman, snowdrift, sled, log pile, fireplace (flames + sparks), console, cargo crate, sleep pod, oxygen tank, satellite, hay bale, beehive (bees), basket, cardboard box, bucket, trash can, mailbox, pizza boxes, watermelon, ice cooler, moon rover, plus earlier items. **Conveyor belt** is a real mechanic: it carries the bottle at 1.1 m/s and tips it off the end.

**Animations.** Ambient life per room (walking cat, bubbles, swaying grass + butterflies + birds, confetti, swinging pendant lamps, aurora, shooting star + floating astronaut), object animations (steam, bubbles, candle flicker, TV flicker, toast pop, notes), landing effects per material (water droplets, snow, dust, sprinkles, music notes, sparks), shock-wave ring, perfect-landing slow-motion, modal pop-in, logo float, last-heart pulse. Real-device time of day tints indoor/outdoor rooms (morning/evening/night). All respect `prefers-reduced-motion` and are skipped in Low graphics.

**Meta features.** Collection book (discover objects, milestone rewards), Lucky Spin (1 free spin/day), 9 achievements, tasks, daily gift/streak.

**Accessibility.** Bottle size 85 / 100 / 125 / 150 / 180 % (in-game − / + buttons and Settings; scaled about the base, physics unchanged), high-visibility glow + thick outline, reduced-motion support, sound/music/voice/vibration toggles, adjustable tap sensitivity.

**Production safeguards.** Error boundary in the main loop (auto-recovers to the menu after repeated errors), automatic graphics downgrade (frame-time based) + manual Auto/High/Low, off-screen culling, save-data sanitising, analytics hook (`{type:'analytics'}`) and JS error reporting through the bridge, legal pages + in-app links (Privacy, Terms, Subscriptions & refunds, Delete my data), UMP "Ad privacy options".

**Tests.** Full-suite additions: 42 levels / 14 daily / endless solvable, every room renders (high + low quality), every one of the 62 objects draws/animates/lands, collection, spin, achievements, conveyor, bottle-size physics identity, analytics/legal bridge messages.

**Running the tests in phases (each phase fits in ~5 minutes):**
```
PHASE=light  node tests/bottle-flip.test.js bottle-flip.html     # everything except the solver (≈75 s, 184 checks)
PHASE=solve LV_FROM=0  LV_TO=14 node tests/bottle-flip.test.js bottle-flip.html   # solver, levels 1-14
PHASE=solve LV_FROM=14 LV_TO=28 node tests/bottle-flip.test.js bottle-flip.html
PHASE=solve LV_FROM=28 LV_TO=42 node tests/bottle-flip.test.js bottle-flip.html
PHASE=daily  node tests/bottle-flip.test.js bottle-flip.html     # 14 daily seeds
PHASE=endless node tests/bottle-flip.test.js bottle-flip.html    # endless chunks
node tests/bottle-flip.test.js bottle-flip.html                  # everything in one go (≈10 min)
```
Bug found by the new tests and fixed in v1.6: a bottle carried to the end of a conveyor belt could re-land on the same belt forever (soft-lock); a bottle that slides off a platform now cannot re-land on it.
