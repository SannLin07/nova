# NOVA — Your Personal Universe

A Flutter companion for daily missions, focused work, and personal growth. Includes responsive phone navigation and a desktop sidebar, an original animated astronaut, six screens, local progress, and unlockable worlds.

## Run

Use Flutter 3.47 / Dart 3.13 or a compatible newer SDK:

```sh
flutter pub get
flutter run -d chrome
```

To run on a connected phone, select its identifier from `flutter devices` and run `flutter run -d <device>`. Android and iOS project scaffolds are included; native devices and signing have not been verified.

## Check

```sh
dart format lib test
flutter analyze
flutter test
flutter build web
```

To serve the compiled web app locally: `python3 -m http.server 5173 --bind 127.0.0.1 --directory build/web`.

## Behavior

Mission checks award XP once per day. Titles and categories can be edited; deleting completed missions preserves earned lifetime XP. Mission checks reset on the next local calendar day. Focus earns 2 XP per full minute, requires at least one minute, and saves one session per finish. A deadline keeps running sessions accurate across backgrounding or reopening; pause freezes the remaining time. A level takes 250 XP. Aurora unlocks at level 3, Stardust at level 5, and Golden Hour at level 10.

Hive CE stores a versioned JSON snapshot in a local box. Save operations are serialized. Storage failures preserve in-memory progress with a retry action; unreadable data is preserved and blocks edits until a successful reload. No secrets or cloud account are stored. Browser/app data clearing removes local progress; cloud backups are now available as explicit account actions; see the Firebase section below.

## Project decisions

The adopted AI Agent Workflow library is `/Users/sanlin/Desktop/Main/ai-agent-workflows`. `project.yaml` pins the chosen modules. Feature delivery follows acceptance definition → boundary tracing → implementation → alternate-path testing → evidence report. See `docs/feature-brief.md` and `docs/task-report.md`.

Provider owns shared state; GoRouter owns routes; Hive CE is behind NovaRepository. The companion uses the approved astronaut artwork in a layered Flutter 2.5D rig, with independently moving joints and live facial features. Motion respects both app and operating-system reduced-motion preferences. NOVA’s expressions now follow actions automatically across the app; tapping Nova triggers a greeting. Appearance in Settings switches between dark, light, and system themes and survives a restart.

Dependencies verified against their official package entries on 2026-11-11: [Provider](https://pub.dev/packages/provider), [GoRouter](https://pub.dev/packages/go_router), [Hive CE Flutter](https://pub.dev/packages/hive_ce_flutter). Resolved versions live in `pubspec.lock`.

## Remaining product work

This is a functional offline first version with Firebase accounts and manual cloud backup, not a native-store release. Editable 3D/Rive source, special level-up sequences, rich environment animation, native launcher artwork, OS-scheduled notifications and automatic cross-device synchronization remain. Approved character references and a layered animated runtime are delivered. Notification settings control in-app encouragement; they do not schedule OS notifications. Device sound/haptics and assistive technology need native-device validation.


## Current production-specification increment

Character animation now lives in `lib/features/character`; the semantic controller owns event reactions and returns to the latest persistent pose. Renderer instances respect backgrounding, TickerMode and system/app reduced motion. Visual tokens and both light/dark themes live in `lib/design_system/theme/app_theme.dart`; the existing screens consume theme roles.

The implementation plan is in `docs/implementation-plan.md`; the adoption decision is in `docs/decisions/001-production-migration.md`. Provider-to-Riverpod migration and English/Burmese localization remain the next foundation stage. No additional package or Firebase configuration was added in the character/design increments. See `assets/character/README.md` for delivered assets and the runtime contract.


## Firebase is connected

NOVA Development (`nova-universe-dev-20261111`) provides email/password authentication and private Firestore backup/restore. Open Settings → Manage account, register/sign in, verify your email and refresh your account, then refresh/save/restore a backup. Existing local progress stays on the device and is never uploaded automatically.

Normal Flutter runs now use the registered development Firebase options. The project uses Spark with billing not enabled. See `docs/firebase-setup.md` for platform configuration, deployed access rules, emulator tests, explicit environment overrides and current limits. Cloud backup is a manual archive, not automatic cross-device synchronization or a trusted XP service.

## Motion roadmap update

Existing artwork, expressions, deadline-based focus and cloud features were retained. New capabilities include occasional idle looking, paused/sleeping poses, explicit rest/wake controls, Universe walking on arrival, a companion on Progress, ambient drifting stars/nebula/parallax/shooting stars, focus/rest-driven core brightness, XP and achievement reveals, level-up rings, progress-reactive planets and smooth outfit previews. Locked suits can be tried visually; equipping still respects earned levels. Previewing never changes XP or the saved outfit.

Provider remains the primary owner as required by the latest project instructions. A compatible optional `focusPaused` field preserves immediate pauses across restart; existing v1 saves and backups remain readable. All effects are presentation only and respect reduced motion/background lifecycle. See `docs/motion-roadmap-status.md` for implemented, skipped and remaining items, including the missing authored Rive asset and native performance checks.

## Automatic companion and expanded worlds

The main Universe screen now uses action-driven expressions rather than manual pose/expression selectors. Planning shows a thinking face; discoveries and outfit previews show surprise; equipping a suit shows excitement; focusing shows concentration; pauses soften the expression; rewards show happiness/celebration; rest closes NOVA’s eyes. Focus, pause and rest interrupt preview reactions immediately. Short reactions return to the latest real activity.

Eight worlds have distinct palettes and painted surfaces: Nebula, Moonlight, Ocean, Ember, Aurora, Rose, Glacier and Golden hour. The first three are available at level 1; later worlds retain level gates. Selection changes the real environment and survives restart. Outfit previews scroll smoothly back to the companion; page entrances, captions, panel resizing and selection borders ease between states, with reduced-motion alternatives.

Each world now has an individual animation profile: orbiting rings, lunar libration, ocean tides, ember flares, aurora shimmer, rose-ring sway, glacial glints and drifting storms. Motion stays inside fixed planet bounds and stops for reduced motion, hidden routes and app backgrounding. Selecting a world also changes the Material color scheme, navigation selection, headings, primary buttons and surface/hero tints in light and dark modes; NOVA’s master colors remain fixed.

Focus reserves space for the finish action and a three-line caption from the beginning, keeping NOVA’s layout position stable through timer states. The finish action becomes usable after one focused minute. Avatar taps animate the companion without inserting a Scaffold message/banner; reward feedback remains an overlay rather than changing the page height.
# nova
