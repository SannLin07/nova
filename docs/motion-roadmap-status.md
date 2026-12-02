# Motion roadmap implementation

Source: the user's NOVA_Motion_and_Character_Roadmap.md, adopted 2026-11-12. Preserve the approved master character and all existing working capabilities. The document's request to approve the master design is already satisfied; do not repeat that milestone.

| Roadmap area | Existing capability / action |
| --- | --- |
| Master design and reference sheets | Already delivered; preserve all seven originals |
| Articulated character, expressions, spring transitions | Already delivered; extend the same rig |
| Focus deadline timing, restart recovery and duplicate reward prevention | Already delivered; preserve and regression-test |
| Auth/private database backups | Already delivered; no backend changes |
| Look around, paused, sleeping states | Added to the existing rig and Universe controls; idle looks around occasionally |
| Rest state and navigation | Rest/wake controls pause active focus safely; Universe arrival walks then restores activity |
| Environment | Added 90 drifting stars, two soft nebula gradients, parallax and a shooting star per 48-second cycle; quieter during focus |
| Energy core | Brightness follows focus progress/rest energy using gradients without per-frame core blur |
| XP/level/achievement reveals | Added immutable transient reward events, rising XP cards, level rings/particles and first-time achievement reveals |
| Worlds and outfits | Progress arcs react to XP; world changes ease between environments; locked outfits can be previewed without equipping; unlocked choices persist |
| Shared state ownership | Retain Provider under the latest explicit project instructions; Riverpod remains deferred |
| Progress companion | Added the same approved companion with real activity state |
| Authored Rive rig | Missing layered vector source and NOVA .riv asset; do not replace approved identity with a sample asset or claim native rig is Rive |
| Android/iOS/low-end performance | Android debug APK builds; iOS dependency fetch failed with disk full; no physical-device/frame-performance verification |

Motion never grants rewards. Store commands award once and publish immutable presentation events afterward. Reduced motion and background lifecycle must stop ambient/effect tickers. Active session state, v1 local saves, routes and manual cloud backup boundaries must remain compatible.

Later UI update: manual Universe move/expression selectors were replaced with automatic action-driven faces and live captions. The gallery now contains eight worlds with painted surface details. See the latest task-report entry for the 50-test verification; the earlier roadmap evidence below is historical.

## Verification and limits

47 Flutter tests pass, including new reward deduplication/achievements, immediate paused-session restart, rest/wake and energy, ambient lifecycle/reduced motion, locked previews, unlocked outfit/world persistence, alpha-preserving outfit recoloring and the existing save/auth/responsive journeys. Analyzer is clean. Android debug compilation succeeds; the APK remains at `build/app/outputs/flutter-apk/app-debug.apk`. Web preview/build evidence and native logs are in `build/verification`.

The iOS check reached Swift Package Manager but failed cloning Firebase with `No space left on device`. Disk free space was 146 MiB. Removing only this check's generated Android intermediates retained the APK and recovered space (3.1 GiB free afterward). No personal files/caches were removed. iOS compilation, signing, physical-device performance, frame timing and peak memory remain unverified.

There is no authored NOVA `.riv` or layered vector source in the checkout, and no Rive authoring/export tool is connected. The approved Flutter rig remains active. Runtime/authoring Rive delivery is an explicit remaining prerequisite, not an implemented feature. Provider remains primary under the latest user-supplied AGENTS.md; no Riverpod dependency remains.
