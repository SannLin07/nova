# Nova implementation evidence

Date: 2026-11-11. Status: functional offline first version; full creative brief remains partially delivered.

Used the AI Agent Workflow library's feature delivery guide and shared coding, Git, security, logging, errors, dependencies, and documentation rules. `project.yaml` records Provider, feature-based architecture, GoRouter, Hive CE, forms, adaptive layout, accessibility, unit and widget modules. No library files were modified.

| Acceptance | Evidence |
| --- | --- |
| Six destinations, responsive navigation | Widget interaction tests at 320, 390 and 1440 pixels; visual browser review of desktop and phone home. |
| Mission create, edit, delete, complete and XP | Store tests prove CRUD and single award; widget test proves empty-title rejection and valid submission. |
| Focus presets, wall-clock timing, pause, resume and finish | Controlled-clock tests prove elapsed time, pause preservation, single session award, and expired saved-session recovery. Widget test exercises start and pause. |
| Daily reset, streak, progression and preferences | Store tests prove rollover, consecutive activity, XP and setting round trips. Level thresholds and unlocks derive from lifetime XP; customization is gated in store and UI. |
| Durable local data | Real Hive box is written, closed, reopened and read in a filesystem test. Memory tests prove save failure/retry and corrupt-save preservation. |
| Companion and motion | Consistent layered canvas model, idle motion and blinking, wave, work hologram, celebration particles and mood previews. App/system reduced motion gates controllers. |
| Loading, empty, errors and recovery | Loading gate, empty mission/history copy, blocked unreadable-save state, save retry banner, and route-not-found recovery implemented. |

Verification: `flutter test` passed 12 tests; `flutter analyze` reported no issues; `flutter build web` succeeded; local HTTP preview returned 200. Final layout/lifecycle refinements passed the same 12-test suite; final code and web-build checks also passed. Browser mission completion updated the progress count and disabled its checkbox. Screenshots: `nova-home.jpg` and `nova-mobile.jpg`.

Observed test failures caught and fixed dialog controller disposal during route exit, missing Material beneath desktop tiles, narrow-layout text constraints, and save callbacks after disposal. These were actual failures from this implementation.

Not run: Android/iOS build and device tests, native sound/haptics, screen-reader and keyboard audit, published deep-link hosting, notification delivery, performance profiling. No production deployment or Git commit was requested or performed.

Creative limitations: no supplied visual reference, authored 3D/Rive/Lottie pipeline, walking animation or special unlock sequences. This implementation uses procedural layered illustration with gradients. Cloud account and sync are not configured; all data is local. Remaining work is detailed in README.md.


## Production specification — character and design foundation update

The user has now requested application changes using the revised production prompt. The original offline delivery above is historical evidence; this is the current increment.

Implemented: a dedicated character feature with immutable semantic configuration, one-shot event deduplication and persistent pose restoration; a reusable renderer with idle/happy/working/celebration/thinking/tired/encouraging/walking poses, articulated limbs/head, breathing and smooth pose blending; background/TickerMode/system/app reduced-motion handling; centralized colors, typography, spacing, radii, shadows, gradients, ThemeData and theme extension; theme-aware existing screens and persisted dark/light/system appearance selection.

Preserved: six routes, mission and focus behavior, existing v1 save format and earned local progress. The new displayTheme field is optional and defaults to dark for old saves. Provider remains the current primary owner; Riverpod migration is the next foundation stage, as recorded in decisions/001-production-migration.md.

Evidence: baseline 12 tests passed. Updated suite passes 22 tests, including real theme switching/restart, legacy save compatibility, character event deduplication, focus completion pose restoration, all poses, reduced motion/background/ticker behavior and existing responsive flows. Flutter analyzer reports no issues. Web build succeeded. Browser review verified theme switching from dark to light and back, readable settings in light mode, and the walking pose through the Universe controls. Screenshots: nova-light-theme.jpg and nova-character-update.jpg. Existing browser progress remained available after the rebuild.

Dependencies added: none. Firebase configuration required for this increment: none. No Firebase project configuration or authored Rive file exists in the repository. The asset inventory at assets/character/README.md specifies the proposed renderer contract and missing final production artwork. Current art is a procedural layered implementation, not a 3D/Rive asset. Bundled English/Myanmar fonts, localization, Riverpod migration, authentication, server rewards and release/device verification remain incomplete production criteria.


## Firebase connection — 2026-11-12

User requested Firebase/database connection. Created isolated Spark project `nova-universe-dev-20261111`, registered web/Android/iOS apps, created free-tier Firestore Standard in `asia-southeast1`, enabled email/password authentication, configured local development domains and deployed tested owner-only verified-email backup rules and payload index exemption. No billing account was enabled.

Implemented real Firebase bootstrap, email auth/recovery/verification/sign-out, a repository boundary, account UI, explicit bounded snapshot backup/restore, optimistic concurrency, error mapping, account-change result guards, validation and local recovery copy preservation. Existing local progress is retained. Manual cloud archives do not make local XP a trusted backend reward balance.

Verification: 31 Flutter tests pass; 8 emulator rules tests pass. Live Firebase test passed authenticated registration/session, transactional database save/server read and denied cross-user/signed-out reads; disposable identity and fixture were cleaned up. Backend test dependencies audit is clean after a compatible patched grpc override. Analyzer is clean and the web build succeeds. Browser verification confirmed real Firebase bootstrap, the sign-in form and account deep-link refresh. Regression tests cover a startup navigation and retry issue found during browser checks. Screenshot: nova-firebase-account.jpg.

Provider remains primary; the user prioritized Firebase connection ahead of the planned Riverpod/localization migration. See `docs/firebase-setup.md` for exact scope and remaining production work. Android/iOS apps are registered/configured, not device-verified. Storage/FCM/Functions/App Check and production release remain outside this completed connection slice.

## Approved astronaut artwork and motion — 2026-11-12

The user requested the approved permanent character design in the application, with richer motion and expressions. Replaced the prototype character artwork with transparent helmet and sixteen separate suit parts derived from the approved master front view. The native Flutter 2.5D rig shares two decoded textures and articulates shoulders, elbows, wrists, hips, knees, head and torso. The original master sheets remain intact. Runtime prompts, source regions and provenance are recorded in `assets/character/runtime-v1`.

Implemented eight motions (float, wave, think, focus typing, celebrate, rest, cheer and walk), spring pose/face transitions, breathing, smooth pointer gaze, blinking, a pulsing chest core, holographic typing keys and bounded celebration particles. Six live facial presets are available: happy, thinking, sleepy, surprised, excited and focused. Universe has move/expression previews; tapping Nova greets without awarding progress. Home, Missions and Focus use the same artwork and real semantic events. Repeated event IDs do not restart reward effects; reactions restore the latest persistent activity.

Reduced-motion preferences apply through the app MediaQuery; character tickers stop for app/system reduced motion, disabled TickerMode and background lifecycle. Asset loading uses a static indicator, texture sharing and retry on failure. Existing local saves, earned XP and Firebase behavior are preserved. No new dependency, backend write or schema migration was introduced.

Verification: 36 Flutter tests pass, including decoded asset/source-region validation, all poses, six face presets, interrupted transitions, reward event replay/deduplication, greeting without XP, reduced motion/background/TickerMode, and existing account/save/responsive flows at 320 and 1440 pixels. Analyzer is clean and the web build succeeds. Browser review caught and corrected paint-opacity leakage, helmet occlusion of raised hands and forearms hidden behind the torso. Home artwork is centered with room for the greeting bubble. Settled celebration, focus typing and expression controls were reviewed in the live preview. Screenshots: `nova-approved-character-celebrate.jpg`, `nova-approved-character-focus.jpg` and `nova-approved-character-home.jpg`.

Scope: this is a front-facing layered raster animation rig. An editable 3D mesh, full 3D turnaround and authored `.riv` file are not supplied. Native-device performance, haptics and screen-reader validation remain unverified.

## Motion roadmap gap implementation — 2026-11-12

Compared the user's roadmap with the current app and retained the approved master sheets/rig, six expressions, existing motions, deadline-based focus/recovery/idempotency and Firebase account/manual backup flows. The latest user-supplied AGENTS.md explicitly retains Provider; the attempted ownership migration was reversed, with no Riverpod dependency or second state owner remaining. The feature delivery guide and shared coding, dependency, lifecycle, security and documentation rules informed this increment.

Added look-around, paused and sleeping states; slower rest movement/closed eyes; safe rest/wake controls; Universe arrival walking that preserves active reward reactions; and the same companion on Progress. The optional `focusPaused` boolean preserves a pause made before the first elapsed second and restores the paused pose; legacy v1 snapshots infer the previous behavior. No active timer/reward algorithm was replaced.

Added shared motion durations and a lifecycle/reduced-motion ambient clock; 90 stars, two gradient nebula glows, restrained parallax and occasional shooting stars; focus quieting; energy/progress-driven chest brightness without per-frame core blur; immutable transient reward events, rising XP/achievement cards and level rings/particles; progress arcs on planets; environment transitions; and preview/equip/cancel for outfits. Locked previews do not grant unlocks, XP or persist the preview. Only committed store commands publish reward events; effects have no reward callback. Save/backend boundaries are preserved.

Evidence: 47 Flutter tests pass, analyzer is clean, Android debug APK builds. New tests verify duplicate reward prevention and first-time achievement/level reveals, pause/restart, rest preserving focus time, navigation reaction priority/restoration, stopped ambient/effect tickers, and both locked preview safety and unlocked outfit/world persistence. A rendered-pixel regression test verifies that Aurora/Stardust recoloring preserves the atlas alpha channel; this fixes transparent corners being filled by a hue blend filter. Existing account, save-recovery, theme and 320/1440 layout tests pass. Web build/visual evidence is recorded in `build/verification` and `nova-roadmap-*.jpg`.

iOS was attempted without signing but Swift Package Manager failed cloning Firebase with `No space left on device`; disk free space measured 146 MiB. Removed only generated Android intermediate files from this check, preserving the built APK, and recovered headroom (3.1 GiB free). No personal files/cache cleanup or global toolchain setting change was performed. Native device execution, lower-end Android frame timings and peak memory remain unverified.

Remaining: an actual authored NOVA Rive file/layered vector source and authoring/export capability are unavailable. The working approved Flutter rig is retained and is not described as Rive. Riverpod/localization remain deferred under the latest instructions. Detailed acceptance mapping: `docs/motion-roadmap-status.md`.

Final visual verification confirmed clean Aurora preview edges, the unchanged cyan core/violet bezel, the closed-eye sleeping pose, Universe arrival walking, and the companion on Progress. Existing browser progress remained 190 XP. Screenshots: `nova-roadmap-preview.jpg`, `nova-roadmap-sleep.jpg`, `nova-roadmap-progress.jpg` and the isolated reward test `nova-roadmap-reward.jpg`. Final web and Android debug builds pass; generated Android intermediates were removed again after preserving the updated APK.

## Smooth UI, eight worlds and automatic expressions — 2026-11-12

User requested smoother UI, more planets and expressions driven by actions. Replaced the manual Universe move/expression controls with one activity-driven companion panel and live captions. Semantic configuration supports transient expression hints; previews/discoveries show surprise, planning shows thoughtfulness and equipping shows excitement. Mission/focus rewards retain existing happy/excited behavior. Critical focus, pause, reset and rest actions cancel temporary previews immediately and settle into the true activity; reaction expiry clears overrides. Every companion instance receives the same semantic expression. No animation awards XP.

Added a shared eight-world catalog retaining Nebula/Aurora/Golden hour compatibility and introducing Moonlight, Ocean, Ember, Rose and Glacier. Three worlds are available at level 1. Level gates remain in the store; unknown names and locked selections cannot change the environment. New choices use the existing theme string and round-trip through v1 saves/backup validation. Planet rendering adds crater, ocean-island, volcanic-band, ice and gas-band details under consistent dimensional lighting; thumbnails and actual sky palettes share catalog data.

Reworked the Universe panel for wide/phone layouts, moved the world gallery higher, added animated world-selection borders, caption changes, panel resizing and a smooth return to the companion when previewing an outfit. Route entrances fade/slide a single live child. Regression checks caught duplicate Navigator keys in an attempted crossfade; the final entrance animation retains only one navigation tree. Motion follows existing app/system reduced-motion and lifecycle boundaries.

Verification: `dart format lib test`, analyzer clean, 50 tests pass, and web build succeeds. Added tests cover automatic expression choice/expiry, interruption by focus actions, removal of manual expression controls, all eight world gates, saved Ocean selection and locked-world inspection without XP changes. Existing 320/1440 layouts, account, backup, focus and atlas-transparency tests pass. Live browser review confirms the new companion panel, eight visible worlds, automatic surprised expression on outfit preview and smooth scroll-to-preview. Current local browser progress was 320 XP before review and was retained. Native builds/device performance were not rerun for this UI increment; earlier native evidence remains historical.

Final screenshots: `nova-eight-planets.jpg`, `nova-auto-rest.jpg` and `nova-smooth-ui.jpg`. Browser rest changed the real pose/closed eyes and live caption automatically; wake restored idle. The original outfit, Nebula environment and 320 XP were retained after review. The local preview is open on Universe.

## Planet motion, world palettes and stable Focus — 2026-11-12

User requested individual planet animations, other theme colors, stable Focus placement when the finish action appears, and no Scaffold message on avatar taps. Added eight explicit motion profiles to the existing world catalog: orbit, libration, tide, flare, aurora, sway, frost and storm. Each planet uses the existing lifecycle-aware MotionLoop inside a RepaintBoundary. Surface details, lighting glints, orbit markers and rings move within constant widget bounds; preferences/background/TickerMode stop continuous clocks. Gallery, hero and dialog planets use the same profile data.

World selection now supplies the Material color seed and surface/elevated/hero/space tints in both brightness modes. Shared headings/buttons, navigation indicators and the Focus orbit consume themed colors. The approved helmet/suit/core identity remains independent of UI palettes. Existing selected-world persistence and level gates are unchanged; no new dependency, storage field or backend access was added.

Focus now reserves a 48-pixel finish-action slot and a scalable three-line caption slot, and uses a fixed-height primary/reset row. The finish action remains hidden initially with its space retained, appears disabled before one focused minute, then becomes usable. The avatar has constant 180-pixel bounds. Removed the global happy/celebrating message strip that changed shell height; greeting animation remains and committed rewards keep the existing overlay. Focus avatar taps use the same quiet greeting.

Verification: formatter, clean analyzer, 55 passing tests and successful web build. New tests compare exact avatar/action/caption rectangles at 320 and 390 pixels through start, first tick, pause, resume, finish, greet and reset. They verify no avatar-tap banner/snackbar, unique world motion profiles with stable bounds, paused/reduced-motion planet clocks, distinct light/dark palettes and primary-button contrast. Existing save, account, focus idempotency, automatic-expression and 320/1440 layout tests pass.

Visual QA used isolated origin 127.0.0.1:5175 to preserve the user's current session/settings. Ocean theme selection visibly changed controls and surfaces; first-tick finish text retained the exact avatar position; tapping NOVA produced a wave without a page banner; the test timer was reset afterward. Screenshots: `nova-focus-stable-idle.jpg`, `nova-focus-stable-running.jpg`, `nova-animated-worlds.jpg`. Native builds and on-device frame profiling were not repeated for this UI increment.


## Android build dependency validation — 2026-11-13

Status: project configuration corrected; full verification blocked by a separate shared Flutter SDK mismatch. Followed shared context-loading, coding, dependency, security, error-handling, documentation and Git rules and the bug-fix task guide. No feature/state/storage/backend modules changed. This directory has no Git metadata, so branch/diff checks are unavailable.

Reproduced the supplied failure with `flutter build apk --debug`: Flutter rejects AGP 9.1.0 because it requires 9.1.1, and warns that Gradle 9.3.1 is below the upcoming 9.5.0 minimum. Updated only the AGP pin in `android/settings.gradle.kts` to 9.1.1 and the Gradle wrapper distribution to 9.5.0 (retaining the existing all distribution). No validation bypass, Dart dependencies or app behavior changes. For this deterministic configuration failure, the real Android build is the regression check; no artificial Dart test was added.

Authoritative version references checked on 2026-11-13: [AGP 9.1.1 compatibility](https://developer.android.com/build/releases/agp-9-1-0-release-notes) and [Gradle 9.5.0 release notes](https://docs.gradle.org/9.5.0/release-notes.html).

Verification:
- `dart format lib test`: passed, 37 files, zero changes.
- `flutter analyze`: failed with tool crash `Unknown method dart/workspace/analysis/complete`; generated `flutter_01.log`.
- `dart analyze` fallback: exit 0, 21 informational material.dart deprecation notices; this does not count as a passing Flutter analyzer.
- `flutter test`: failed compiling all seven test files inside Flutter itself (`ui.Hyphens` missing and `SemanticsRole.slider` missing).
- `flutter build web`: failed compiling Flutter with the same missing engine APIs.
- Updated `flutter build apk --debug`: passed the original AGP minimum-version check and Gradle warning boundary, then failed Dart compilation inside Flutter with the same missing engine APIs. No APK produced. Remaining nonfatal SDK warnings concern future AGP 9.3.1 / Kotlin 2.4.20 minimums and Firebase plugins applying KGP; these were not expanded into unrelated migrations.

Separate confirmed SDK inconsistency: the App Studio launcher reports framework Flutter 3.50.0 but exports `FLUTTER_PREBUILT_ENGINE_VERSION=5f77625673248ee5846fbcaf5d3e1a3878386fd7`; its framework `bin/internal/engine.version` requires `371f77202a73e8dff57a8b3bff75bca55c090aee`. The cached engine stamp matches the older forced version. The launcher explicitly says generated edits will be overwritten. Repair/reinstall a matched SDK through its manager before relying on test/build results. Shared SDK/launcher files were not edited. No emulator execution or native device verification is claimed.


### Shared SDK repair — 2026-11-13

User authorized repair of the shared installation. Confirmed the SDK working tree was clean and the local Flutter 3.47.0 tag requires exactly the engine forced by both App Studio launchers. Preserved the former 3.50.0 framework revision as local recovery branch `nova-sdk-before-repair-20261113` and checked out the installed 3.47.0 tag (detached, intentionally pinned). No launcher edits or engine download were required. Flutter now reports framework 3.47.0 and matching engine `5f77625673`; Dart remains 3.13.0. The SDK path remains the same. Future upgrades should keep framework and launcher engine pins aligned through the SDK manager.

Reverification supersedes the failed checks above: formatter passed (37 files unchanged), `flutter analyze` passed with no issues, and all 55 tests passed. Flutter's dependency resolution adjusted SDK-constrained test dependencies (`test_api` 0.7.14 → 0.7.12 and removed unused `listen`); `pubspec.yaml` and production dependencies are unchanged. Flutter also added standard build/platform exclusions to `analysis_options.yaml`. Web/Android build and emulator launch results follow.
