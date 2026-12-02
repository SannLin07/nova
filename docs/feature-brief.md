# Nova personal universe

Implement the supplied Nova prompt as a Flutter application for Android, iOS and web. The initial delivery is offline and single-user. No authentication provider, notification delivery service, Rive/Lottie assets, or visual reference was supplied.

Acceptance: all six destinations render responsively; daily missions can be created, edited, deleted and completed once for XP; a wall-clock focus countdown supports presets, pause, resume, reset and earned-session completion; shared activity feeds progress, level and unlocks; settings and records survive restart; corrupt or failed storage offers retry without destroying data; one consistent procedurally drawn companion reacts to state and respects reduced motion.

Selected boundaries: feature views → Provider NovaStore → NovaRepository → Hive CE. GoRouter provides stable paths. Character art is an original layered Flutter canvas illustration with procedural animation, rather than an unavailable authored 3D/Rive rig. Settings are local preferences; notification preference does not schedule OS notifications. Native store release and cloud account features are outside this initial delivery.


## New specification adoption: first implementation increment

Apply the character/design foundation first. Acceptance: one reusable semantic character model with eight previewable poses; mission and focus events cause a single appropriate reaction then restore the persistent state; app/system/background/ticker motion controls work and dispose cleanly; visual roles are centralized and the six existing screens support dark/light/system appearance; old saves still load and new preference survives restart; original feature tests still pass. Missing authored 3D/Rive assets and bundled language fonts stay explicit production gaps. See implementation-plan.md for subsequent phases.


## Firebase connection

The user prioritized Firebase/database connection. Acceptance: real isolated development project, actual email auth and bounded bootstrap/retry, verified-user private Firestore backup/restore with transaction revisions, preservation of local progress, tested allowed/denied database access, real save/read evidence with disposable fixtures, and accurate platform/configuration limits. Provider migration is intentionally deferred. See firebase-setup.md and the current task-report entry for evidence and environment identity.
