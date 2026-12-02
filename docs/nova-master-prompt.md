# NOVA — Your Personal Universe
## Master Flutter implementation prompt

You are implementing NOVA, a character-led productivity and personal growth application for Android, iOS, and web. Work in the existing repository, preserve working behavior and saved user data, and deliver verified increments toward the production requirements below.

The product philosophy is: **Every small step creates a brighter universe.**

NOVA should feel like a premium productivity app, a cozy companion, and a personal space adventure. The companion is the emotional center of the experience. Use a calm cosmic environment, clear hierarchy, restrained glow, rounded components, and expressive animation.

## 1. Start here: inspect, plan, and establish evidence

1. Read applicable `AGENTS.md` instructions, `project.yaml`, architecture decisions, the dependency manifest and lockfile, tests, and platform configuration. Check the installed Flutter/Dart toolchain before choosing APIs or packages.
2. Follow the adopted AI Agent Workflow library's context-loading guide and feature delivery procedure. Load shared rules and only the selected modules relevant to the current phase, including their required modules. Preserve module IDs and resolve available version pins from the library rather than inventing them.
3. Run the existing relevant checks to establish a baseline. Distinguish pre-existing failures from regressions.
4. Create an implementation plan, migration decision record, acceptance checklist, and phase evidence report before substantial refactoring. Use existing project documents when they serve these purposes.
5. Start Phase 1. Continue sequentially through verified work. When a prerequisite is unavailable, record the exact dependency, keep that criterion incomplete, and continue only work that is independent of it.

### Existing Nova baseline

The repository currently contains a functional offline Flutter application with six destinations, Provider-owned shared state, GoRouter navigation, Hive CE local snapshots, a layered canvas astronaut, and automated tests. Verify this baseline against the checkout; it is context, not evidence that current checks pass.

The target below intentionally changes the architecture to Riverpod and adds Firebase. Reuse existing screens, visual assets, domain behavior, and relevant tests. Record the migration in project configuration and architecture decisions. Avoid replacing working features merely to match a sample folder tree.

### Implementation boundaries

- Complete application behavior locally and against emulators before representing cloud integration as working.
- A prepared Firebase adapter, an emulator result, a configured deployed backend, and a verified production environment are four different states. Report them separately.
- Missing assets may have a documented temporary renderer. Missing backend configuration must produce an explicit unavailable/setup state, never successful-looking authentication, synchronization, or trusted rewards.
- Prepare release artifacts and deployment instructions. Deploy services, publish releases, or incur paid cloud changes only within the user's authorized scope.

## 2. Target stack and ownership

| Concern | Target |
| --- | --- |
| Framework | Flutter / Dart compatible with the actual toolchain |
| Architecture | Feature-first organization with clean domain, data, and presentation boundaries |
| State | Riverpod as the single primary state-management system after migration |
| Routes | GoRouter |
| Backend | Firebase Authentication, Firestore, authenticated Cloud Functions |
| Avatars | Firebase Storage when avatar upload is implemented |
| App integrity | Firebase App Check where supported and configured |
| Character | Rive-compatible 2D/2.5D rig, derived from one original master identity |
| Decorative motion | Lottie where an actual authored asset adds value; Flutter animation otherwise |
| Localization | Generated English and Burmese localization resources |
| Local data | Existing Hive CE storage retained where it owns recovery, migration, or the offline outbox |

Use additional Firebase products only for a concrete implemented capability: FCM for remote notifications, Crashlytics for supported mobile crash reporting, Analytics after the required consent decision, and Remote Config only for an identified configurable behavior. Scheduling a local reminder is a separate capability from FCM delivery.

Verify dependency APIs, compatibility, maintenance, licenses, and platform support against official sources when adding packages. Record the resolved versions and source date. Freezed, JSON generation, chart packages, and Riverpod generation are optional tools, not mandatory dependencies.

### Architecture rules

Use `app/` for bootstrap and navigation, `design_system/` for tokens and components, `features/<capability>/` for product behavior, and a small `core/` for genuine cross-feature contracts.

Within a feature, introduce `domain/`, `data/`, and `presentation/` when they contain real responsibilities. Domain entities and use cases are independent of Flutter widgets and Firebase SDK types. Data adapters own serialization, platform calls, queries, and exception translation. Presentation owns view state and user intents.

Use immutable, validated entities; explicit enum serialization; stable identifiers; UTC instants at storage boundaries; documented date/timezone conversion; and schema versions with tested migrations. Keep Firestore snapshots and SDK timestamps out of domain interfaces.

Use Riverpod providers for dependencies, streams for observable backend data, and Notifier/AsyncNotifier where mutable workflow state is needed. Use the APIs appropriate to the resolved Riverpod version. Give subscriptions, timers, controllers, and asynchronous results explicit owners and cleanup.

Migrate Provider incrementally behind tested boundaries. A temporary compatibility bridge must have a clear owner, migration scope, and removal condition. Do not give Riverpod and Provider independent writable copies of the same state. Finish the foundation migration before adding new feature state.

## 3. Phase 1 — Master character and design system

Establish these foundations before expanding product screens. Preserve the existing usable app while replacing shared foundations incrementally.

### Master identity and asset contract

Create one original small astronaut with large expressive eyes, a recognizable helmet, a white and purple suit, a glowing chest core, soft materials, and friendly proportions.

Create an asset inventory with provenance, license, version, intended platform, and delivery status. Required production assets are the master reference, front/side/three-quarter views, transparent renders, and idle, working, happy, celebration, thinking, tired, and walking poses/animations. Preserve face, proportions, helmet, palette, and materials across all assets.

Use Blender or another suitable modeling workflow when available. A static render is reference artwork; it is not a complete animated 3D rig. If final artwork or a `.riv` file is unavailable, preserve or improve the layered procedural renderer and document its limitations. Do not create empty assets or claim that a final rig exists.

Document the proposed Rive artboard, state-machine name, input names/types, state mapping, asset version, and fallback behavior. Verify this contract against a real asset before marking the Rive integration complete.

### Character feature

Create a dedicated character feature with a controller, an immutable animation configuration, a renderer adapter, and one reusable `NovaCharacter` widget.

Expose semantic states:

- Idle: float, breathe, blink, slight rotation and occasional head movement.
- Working: desk, holographic typing, focused expression and small head movements.
- Happy: smile, wave and a short bounce.
- Celebrating: raised arms, jump, star/confetti burst and energy glow.
- Thinking: upward gaze, head tilt and hand near the face.
- Tired: resting pose, yawn and reduced chest glow.
- Walking: coordinated body and limb motion.

Expose semantic operations such as `setIdle`, `setWorking`, `setHappy`, `celebrate`, `setThinking`, `setTired`, `setWalking`, and `updateEnergy`. Screens must not manipulate renderer-specific controllers.

Support configurable dimensions, fit, floating, interaction callbacks, energy, and reduced motion. Persistent state and one-shot celebration events are separate. Each event has an identity so rebuilds or stream replays cannot restart the same reward animation. Define priorities: an active celebration can temporarily interrupt working, then return to the appropriate persistent state.

Character events: app opening → idle; focus start/resume → working; focus pause/cancel → idle; mission completion → happy; all daily missions, completed focus, milestone or level-up → celebration; empty state → thinking; an appropriate rest message → tired.

Floating combines gentle vertical/horizontal movement, optional rotation, breathing, and shadow variation. Own one animation loop per mounted character instance; dispose it, respect TickerMode and app lifecycle, and stop unnecessary motion in the background. Respect the operating-system setting and the user's animation preference. Reduced motion must also affect particles, charts, page transitions, and celebratory effects.

### Design system

Create semantic colors, typography, spacing, radii, shadows, gradients, ThemeData, and a ThemeExtension. Shared tokens are the source of truth; screens consume theme roles. Character artwork may use its documented asset palette.

| Role | Dark palette |
| --- | --- |
| Background / secondary | `#080B16` / `#10172A` |
| Surface / elevated | `#151E35` / `#1D2742` |
| Primary / secondary purple | `#8B6CFF` / `#B39AFF` |
| Cyan / pink / gold | `#58DDF5` / `#F28BD8` / `#FFD479` |
| Primary / secondary text | `#F5F3FF` / `#929BB7` |
| Success / warning / error | `#5DE0A1` / `#FFC76B` / `#FF718A` |

Dark is the primary experience. Define readable semantic light-theme equivalents and support dark/light/system preferences independently of unlockable universe backgrounds.

Use an English sans-serif such as Inter and bundled Noto Sans Myanmar or a verified suitable equivalent. Include font licenses. Bundle required fonts; no runtime font download dependency. Define display, headline, title, body, label, and caption styles. Verify Burmese shaping, mixed-script strings, wrapping, line height, and text scaling.

Use a spacing scale of 4/8/12/16/20/24/32/40/48 and radii of 8/12/16/24/32 where appropriate. Build reusable cards, buttons, fields, navigation, XP/level indicators, progress rings, charts, badges, loading, empty, error and confirmation components as real features need them.

**Phase gate:** the same character renders in multiple contexts; semantic state changes and event deduplication work; floating/lifecycle/reduced-motion tests pass; shared components use centralized themes. A documented temporary renderer can satisfy the functional phase gate, while final authored-art/Rive criteria remain explicitly open for release.

## 4. Phase 2 — Application foundation and migration

Deliver bootstrap states, Riverpod ownership, GoRouter, English/Burmese localization, theme switching, and typed application failures. Startup must reach a usable route or an actionable error/retry state within a bounded operation; preserve diagnostics safely.

Localize all product-owned visible strings, validation, tooltips, semantics, plurals, dates, and numbers. Preserve user-authored content. Do not display raw platform/backend exceptions. Verify Burmese translations and flag any copy awaiting fluent review.

Preserve stable routes and deep-link/back/refresh behavior. Keep the five primary destinations: Home, Missions, Focus, Progress, Universe. Account/settings is reachable from the profile. Add onboarding and authentication routes; wire real auth guards in Phase 3. Define loading, verified/unverified, signed-out, and deletion-in-progress routing states without redirect loops.

Support SafeArea, keyboards, readable text scaling, accessible touch targets and semantics, contrast, focus order, and reduced motion. Use phone bottom navigation and appropriate tablet/desktop layouts with constrained content width.

### Local data migration

Inventory the actual Hive snapshot schema before changing it. Preserve a recoverable original copy and test migration, interruption, retry, and unsupported/corrupt versions. Keep existing personal data available until a successful migration is confirmed.

Separate legacy local XP from server-confirmed XP. Importing user-authored missions or session history must not grant trusted rewards from client-submitted historical balances. Explain the import behavior and resolve data conflicts without silently replacing cloud or local records. Isolate caches and pending actions by user ID; prevent cross-account leakage.

**Phase gate:** the app starts, routes work, language/theme persist and render correctly, state ownership is unambiguous, migration tests preserve existing records, and the analyzer passes. Auth-dependent routing remains incomplete until Phase 3 evidence exists.

## 5. Phase 3 — Firebase and authentication

Create environment-specific development/staging/production configuration. Keep emulator setup separate from production. Inspect actual platform IDs and FlutterFire setup. Client Firebase configuration is distinct from private credentials; privileged service-account material and Admin SDK code never belong in Flutter.

Implement Firebase initialization, an authentication repository, and these flows: onboarding; email/password login and registration; password visibility/validation; email verification and resend cooldown; password recovery and generic confirmation; account-creation success; restored sessions; sign-out; recoverable auth failures; and reauthentication when required.

Google and Apple options appear enabled only when their provider and platform configuration have been verified. Document provider setup, authorized domains, redirect URLs, signing fingerprints, capabilities, and supported platforms as applicable. Avoid revealing whether an email address has an account in password-recovery feedback.

Use the SDK's session handling; never store passwords. Clear user-scoped caches, listeners, and pending UI state on sign-out/account switch. Define pending-write handling so another account cannot inherit queued actions.

Store onboarding completion explicitly and define how device onboarding and account onboarding reconcile. Completed onboarding stays completed unless deliberately reset.

**Phase gate:** emulator authentication journeys pass; configured real-project auth is verified separately; protected routes, persistence, verification, recovery, and account switching behave correctly. Missing project/provider configuration leaves the corresponding integration blocked, with exact setup instructions.

## 6. Phase 4 — Complete product behavior

Deliver complete vertical paths through presentation, domain, and repositories. Use emulator-backed Firebase adapters and connect deployed environments only when configured. Keep pending local activity visibly distinct from confirmed backend rewards.

### Home

Show greeting, avatar, notification entry, level, streak, floating Nova, cosmic environment, actual focus time, mission completion and XP. Keep “Your universe starts here.” and “Every small step creates a brighter future.” as localized product copy. Provide mission, focus and progress actions plus loading, empty, unavailable and retry states. Production metrics come from stored activity, never seeded demo balances.

### Missions

Model ID, owner, title, description, category, priority, status, reward, due date, creation/update/completion timestamps. Categories: Learning, Work, Health, Personal, Other. Support create/edit/delete/complete, permitted reopen, filters, sort, search and daily grouping. Confirm destructive actions.

Separate recurring mission definitions from dated occurrences. Define completion identity per occurrence. Reopening or recreating a completion request does not grant another reward for that occurrence. Deleting a mission preserves earned reward history and aggregate integrity. Use a recoverable tombstone when synchronization requires it.

### Focus

Support 15/25/45/60 minutes, validated custom duration, start/pause/resume/finish/cancel, progress ring, working Nova, statistics and paginated history. Define the allowed custom range and the minimum valid reward duration as a documented versioned policy.

Persist stable session IDs, planned duration, start/pause/resume times and accumulated active duration. A periodic callback updates display only. Use monotonic elapsed time within a running process and documented timestamp reconciliation across restarts. Test backgrounding, process death, clock changes, repeated pause/resume, and timezone changes. Clamp invalid elapsed values and make finish idempotent.

Canceled or invalid sessions earn no XP. A finished local session can be pending verification. Do not present client-clock activity as independently proven server activity; enforce the backend reward policy in Section 7.

### Progress

Show total/daily XP, level, daily/weekly/monthly focus, completed missions, completion rate, current/longest streak, activity and completion trends. Provide date filters, chart tooltips, empty states and responsive charts. Read immutable activity/reward history so edits or deletion do not rewrite past earned totals.

Define user timezone, day boundaries, week start, partial intervals, missed-day streak behavior, and timezone-change policy. Store instants in UTC and derive documented local date buckets. Test boundary cases, including daylight-saving transitions where relevant.

### Universe

Show Nova, level, XP, achievements, accessories, outfits, planets, milestones, owned/locked items and selected appearance. Persist selections; validate ownership and unlock rules at the trusted boundary. Separate presentation previews from ownership. Apply outfits consistently to the same master identity.

### Profile and settings

Support display name/avatar editing, email and verification state, supported password changes, goals, language, dark/light/system theme, sound, haptics, animation, notification preferences, privacy/terms/about, logout and account deletion. Draft legal copy must be labeled for owner review, not represented as approved policy.

Request notification permission at the point of use; handle denial and platform support. Store user-scoped tokens with refresh/revocation and logout behavior when remote messaging is implemented. An in-app preference alone does not prove scheduled or push delivery.

**Phase gate:** each feature has success, empty, error/retry and important boundary-path evidence; all six destinations remain usable; character events fire once; metrics use real stored records. Backend trust and offline convergence must meet Phase 5 before production completion.

## 7. Phase 5 — Trusted backend and synchronization

### Data organization

Use user-isolated Firestore paths and paginate growing collections. Keep user settings, profiles and character selections distinct from server-owned aggregates.

Suggested paths beneath `users/{uid}`: `profile/main`, `missions/{id}`, dated mission occurrences, `focusSessions/{id}`, `dailyActivity/{dateId}`, `progress/summary`, `achievements/{id}`, `character/main`, `notifications/{id}`, `settings/preferences`, and a server-owned reward ledger. Adjust the schema to actual query/transaction requirements and record indexes.

Client-editable fields include validated mission drafts, profile preferences, and owned-item selections. XP, levels, streak aggregates, earned activity, unlock ownership, completion receipts and reward ledger entries are server-owned. Define field allowlists and state transitions explicitly.

### Reward and timer trust

Implement authenticated callable operations such as mission completion, focus lifecycle/completion, customization selection and deletion requests. Determine the smallest useful API; keep XP calculation, achievement evaluation and aggregate updates private server-side helpers rather than generic public award endpoints.

Derive UID from authentication. Validate ownership, current state, input bounds and reward policy. The server calculates XP from its own policy and stored records, not a client-supplied reward value.

Make the reward ledger key derive from the stable domain event: user + mission occurrence, or user + focus session. A newly generated request ID must not bypass event-level deduplication. Atomically create the receipt/ledger entry, transition the activity and update aggregates using appropriate transactions. Retries return the original confirmed result. Test concurrent duplicates and timeout-after-commit recovery.

For trusted online focus, record lifecycle transitions with server timestamps and cap rewardable intervals to the server-recorded session policy. Define how offline-created activity is imported, capped, rejected or marked unverified. App Check and client timestamps do not prove that a person focused. Preserve offline usability while clearly distinguishing unverified activity from confirmed rewards.

### Offline contract

Assign one source of truth to each data class. Choose Firestore persistence or an app-owned Hive cache/outbox deliberately; document any overlap. Keep stable operation/event IDs, explicit pending/syncing/confirmed/failed states, retry/backoff, replay handling and bounded queues.

Specify conflicts for mission edits/deletion/completion, preferences, active focus sessions on multiple devices, account switching, and server-rejected actions. Confirmed XP/unlocks come from the backend. Pending rewards have separate presentation and are never added twice. Test offline edits followed by reconnection and cross-device conflicts.

### Security and uploads

Use deny-by-default Firestore and Storage rules. Test unauthenticated access, cross-user reads/writes, field/type/size validation, illegal transitions, immutable ownership, restricted aggregates and unlock writes. Client rules are not the authorization boundary for Admin SDK functions; functions validate their own requests.

Use the same restrictive rule intent for emulator and production; any development differences must be explicit, scoped and excluded from production. Configure App Check enforcement only after supported client setup and verification. Keep production debug tokens and secrets out of source and logs.

Restrict avatar uploads by user path, type and size; verify content server-side where required. Handle replacement, failed uploads, abandoned files and deletion cleanup. Bundle reusable character assets when practical.

### Account deletion

Use a documented, resumable server-owned deletion workflow. Require explicit user confirmation and recent authentication as appropriate. Mark the account as deleting and deny new activity before cleanup. Remove or anonymize subcollections, avatars, notification tokens, queued work and associated data according to the retention policy. A parent-document deletion alone is insufficient.

Record job progress, make each step retry-safe, and delete the Auth identity at a deliberate final stage. Define how users observe/recover failed deletion. Claim completion only when the documented cleanup criteria are satisfied; do not leave orphaned private data behind a success screen.

**Phase gate:** emulator tests prove user isolation, denied client reward writes, server authorization, concurrency-safe idempotency, offline recovery and resumable deletion. Deployed rules, functions, App Check and provider configuration require separate environment-specific evidence.

## 8. Phase 6 — Verification and release preparation

Run the formatter, analyzer, applicable unit/widget tests, integration tests, Firebase emulator tests and platform builds. Use actual project commands and compatible tools. Do not treat an unchecked checklist or mocked boundary as verification.

Required coverage:

- Domain: XP/level policies, streak/date boundaries, timer reconciliation, validation, immutable-model serialization and local migration.
- Widgets: auth forms, onboarding, mission actions, focus controls, localized/theme variants, loading/empty/errors, text scaling and navigation.
- Character: state transitions, event replay/deduplication, lifecycle cleanup and reduced motion.
- Integration: onboarding, auth, mission completion, focus recovery/completion, progress confirmation, locale/theme persistence, logout/account switching and account deletion.
- Emulators: CRUD isolation, security rules, callable authorization, duplicate/concurrent rewards, failed sync and deletion retries.
- Platforms: Android/iOS/web builds; real-device auth providers, lifecycle, Burmese fonts, notifications and sound/haptics where supported.

Review low-end Android animation/frame behavior, asset size, startup, bounded chart data, history pagination, query/index costs, listener ownership and accessibility. Record measured evidence and concrete limits rather than broad performance/security claims.

Document Firebase environments, provider/Console setup, rules/indexes/functions/storage deployment, App Check, emulator commands, notification setup, secret management, signing prerequisites, release configuration, rollback and data migrations. Deployment preparation is separate from actual publication.

### Phase report

At every phase boundary, report:

1. Implemented behavior and acceptance criteria satisfied.
2. Files changed and material architecture/dependency decisions.
3. Commands executed and their results.
4. Missing configuration/assets and exact next actions.
5. Remaining limitations, failed/not-run checks, and next eligible work.

Use `verified`, `failed`, `not run`, `blocked`, or `not applicable` per criterion. Report the specific tested boundary and environment. Keep incomplete criteria open while continuing independent work.

## 9. Final definition of done

The production implementation is complete only when every applicable requirement has evidence:

- Consistent master identity, required authored assets, verified Rive state contract and reusable character behavior.
- Centralized accessible design system; persisted theme/language; verified English and Burmese rendering/copy.
- Working onboarding, configured real authentication, recovery, verification, restored sessions and protected routes.
- All six destinations, complete mission management, recoverable focus sessions and real analytics.
- Server-validated rewards/unlocks, concurrency-safe idempotency and coherent offline synchronization.
- User-isolated data, tested rules/functions/storage, safe account switching and resumable account deletion.
- Verified required notification behavior and platform integrations.
- Passing relevant tests/analyzer, Android/iOS/web build evidence, and device checks for supported capabilities.
- Reviewed environment configuration, security controls, release documentation and known limitations.

A temporary character renderer, emulator-only backend, missing signing setup, or unconfigured provider remains a named incomplete production criterion. Deliver useful verified increments without describing partial implementation as production-ready.

**Begin by inspecting the checkout, recording the migration plan and baseline, then implement Phase 1: the master character and shared design system.**
