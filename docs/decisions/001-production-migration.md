# Adopt the new Nova production specification

Status: accepted by the user's request to modify the app using the revised prompt.

Preserve the existing usable offline app, stable routes and version-1 Hive snapshots. Work in verified phases. Feature-first grouping remains; domain contracts will be extracted at meaningful boundaries. Riverpod is the target state owner, replacing Provider during the foundation phase rather than creating two writable states. Existing local XP remains local history until a deliberate cloud import/reward policy is implemented.

The first phase isolates character behavior from NovaStore and centralizes the design system. Provider remains the primary state tool during this bounded phase. CharacterController owns semantic animation state and one-shot event timing; NovaStore forwards product events to it and listens for view notifications. This is a presentation boundary, not a second source of business state. The phase-2 Riverpod composition will own these dependencies.

No real Firebase configuration, 3D scene, `.riv` rig, or animation license is present. The existing procedural renderer is retained and improved, and its production asset replacement contract is explicit. Do not describe it as an authored 3D/Rive implementation.


2026-11-12: the user explicitly prioritized Firebase/database connection. Keep Provider during this bounded backend connection so the existing app remains stable. Add Firebase Auth and an owner-isolated manual backup repository without attempting Riverpod/localization concurrently. This changes phase ordering, not the target architecture. The development project, rules and evidence are documented in `docs/firebase-setup.md`.


2026-11-12, motion roadmap adoption: the user reaffirmed that this increment retains Provider. Riverpod and localization remain deferred. Extend motion presentation while preserving the existing state owner, deadline timer, snapshots and account boundaries.
