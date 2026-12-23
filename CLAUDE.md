# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Rules

- Communicate with the user in Vietnamese. Use another language only when the user requests it.
- All generated documents should be saved in the `docs/` folder. If you need to save them elsewhere, ask the user before saving.
- Keep the privacy policy and the terms of use in `docs/legal/` true. A change that affects them (a new SDK or permission, data stored or sent, ads, the consent flow, the full version, age, contact or website) updates both the `en.md` and `vi.md` files in the same PR. The list of triggers and the steps are in `docs/06-release.md`, under “Khi nào phải sửa hai văn bản này”.
- Limit comments in the code. Only include comments when necessary to explain something the code does not make clear on its own.

## Project

Ring Toy: a water ring toss toy game (fill pegs with rings by pumping water jets and tilting the phone). Flutter + Flame + Forge2D, Android first (app id `com.xocami.ringtoy`, Dart package `ring_toy`); iOS waits for a Mac (milestone 5). Why this stack: `docs/adr/0001-flutter-flame-forge2d.md`.

The code is at the first milestone-1 slice: tank, three rings and the left pump button. The design docs in `docs/` are the source of truth for what to build; they are written in Vietnamese:

- `docs/01-product-brief.md`: scope, the five MVP milestones and the milestone 1 sign-off conditions. A milestone starts only after the previous one is signed off.
- `docs/02-game-spec.md`: rules, physics model, starting parameters, acceptance criteria (numbered; referenced by issues and tests).
- `docs/03-system-design.md`: target folder layout, per-file responsibilities, data flow, storage keys, milestone 1 build order. Read before adding any file under `lib/`.
- `docs/04-design-system.md`, `docs/05-screens.md`, `docs/06-release.md`: tokens/components, screens and strings, store/ads/consent rules.
- `docs/legal/`: the privacy policy and the terms of use, in English (authoritative) and Vietnamese; `ringtoy.xocami.com` is where they get published.
- `website/`: the static landing page and the two legal pages for `ringtoy.xocami.com`, deployed there. Run `node website/tools/build.mjs` after changing `docs/legal/` or the site; see `website/README.md`.

`GLOSSARY.md` gives each domain term in Vietnamese (docs, issues) with its English name (code): tank, ring, rim, peg, jet, force zone, etc. Use those English names in code.

## Commands

Flutter 3.50.1 / Dart 3.14 (pinned in CI). Run analyze and test before each commit; CI (`.github/workflows/ci.yml`) runs the same on PRs and pushes to `main`.

```
flutter pub get
flutter analyze
flutter test
flutter test test/main_test.dart                 # one file
flutter test --plain-name "locks the screen"     # one test by name
flutter run --profile --dart-define=TUNING=true  # on a real device, with the tuning panel
flutter run --dart-define=UMP_TEST_DEVICE=<hash> # the consent form, as a phone in Europe
```

## Architecture (planned, per docs/03-system-design.md)

- **Pure functions hold all spec formulas**: `lib/game/jet.dart`, `tilt.dart`, `peg_detection.dart`, `floor.dart`, `tach.dart` take numbers and return numbers, with no Flame/Forge2D/sensor imports. They are the automatically tested part; each is written together with its test in the first slice that needs it.
- **`lib/game/physics_params.dart` is the only place for physics and layout numbers.** Never hard-code a physics value elsewhere.
- **Game class** (`ring_toy_game.dart`) per frame, in order: set gravity from tilt, apply jet force to each ring rim, step physics (dt capped at 1/30 s), play the tach of the step's rim hits, run peg detection. It calls the audio and haptics services for the pump press, rim hits and counted rings; `GameScreen` calls them for the win and for a full count in Relax, keeps the best time and opens the result dialog.
- **Modes** (`lib/game/modes/`, milestone 2) read counted rings and own round state; they touch physics only to reset rings, to hold gravity down while Ready and Finished, to make the game ignore the pump buttons and stop the jets once Finished, and to make the game skip whole frames while Paused. They also name the only ring group that counts on each peg (`pegGroups`, set by `ColorMode`). `RingToyGame` takes the mode by constructor; without one there are no round rules, as in the physics tests.
- **Pages**: `HomeScreen` is the root page. It creates the mode of the tapped card, pushes the play screen that `gameBuilder` (from `app.dart`) builds, and reads the best times again once that page closes. Open pages with `appPageRoute`, and lay out every page but the play screen in `AppPage`; `GameScreen` leaves by popping itself.
- **Settings**: `app.dart` reads them each time a round opens and passes `null` for the sound, the haptics or the accelerometer that is switched off, so the game never reads them.
- **Full version**: `Purchases` (`lib/services/purchases.dart`) is a `ChangeNotifier` that holds whether the full version is owned, the price and what the full version dialog shows; the home screen, the settings and the dialog listen to it. It asks the store once as the app opens and keeps the stored value when the store does not answer. Tests give it the `FakeStore` of `test/fakes.dart`.
- **Ads**: `Ads` (`lib/services/ads.dart`) runs the consent steps in the order of `docs/06-release.md`, and `main()` waits for it before the first frame. It reaches `google_mobile_ads` only through `AdsSdk`; tests give it the `FakeAdsSdk` of `test/fakes.dart`. It never calls the SDK when the stored value says that the full version is owned. It also holds the frequency rule of the full-screen ad (`shouldShowInterstitial`) and counts the rounds in `Storage`; `app.dart` gives `Ads` to a round only in Classic and without the full version, and `GameScreen` waits for `showAfterRound()` before it leaves the result dialog. Release builds use the real ad ids of `docs/admob-ids.md`, debug and profile builds the test ids of Google: all set by build type in `android/app/build.gradle.kts`; `GoogleAdsSdk` asks `MainActivity` for the ad units, and no ad id goes into Dart. `newBanner()` gives an `AdBanner`, which `AdSlot` shows and disposes of: at the bottom of the home screen and in the result dialog, loaded before the round.
- **UI ↔ game**: HUD reads state via `ValueNotifier`; it writes back only pump press, pause, replay, shuffle. Services (`lib/services/`) are small classes created once at startup and passed down by constructor. No state-management, routing, Firebase or backend packages.
- **Tuning panel** exists only when built with `--dart-define=TUNING=true`; release builds never set it. Tune and measure frame rate in profile builds on a real phone. Tuned values are copied as JSON and pasted back as defaults in `physics_params.dart`.
- Feel, tilt, haptics and audio latency cannot be tested on an emulator; issues mark such criteria "(kiểm trên máy thật)" (check on a real device).

Strings: every UI string is in `lib/l10n/app_en.arb` and `app_vi.arb` (same keys); `flutter pub get` generates `AppLocalizations` from them. Pass `localizationsDelegates` of `app.dart` to any `MaterialApp`, never `AppLocalizations.localizationsDelegates`: those have no Material strings for `material_ui`. The tuning panel is left untranslated.

Conventions: Material widgets come from the `material_ui` package (`import 'package:material_ui/material_ui.dart'`), not `package:flutter/material.dart`. Each ticket gets its own branch and a PR into `main`.

## Agent skills

### Issue tracker

Issues live in GitHub Issues for `hungle91/ring_toy` (via `gh` CLI). See `docs/agents/issue-tracker.md`.

### Triage labels

Default five labels: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` + `docs/adr/` at the repo root. See `docs/agents/domain.md`.
