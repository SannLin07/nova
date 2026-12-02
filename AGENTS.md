# Nova project guidance

Use the workflow library at `/Users/sanlin/Desktop/Main/ai-agent-workflows` and its `shared/documentation/agent-context-loading.md`. `project.yaml` selects the applicable versioned modules. Follow shared coding, error-handling, security, dependency, documentation and Git rules; use the feature delivery guide for new behavior.

Nova is a Flutter application. Keep user capability views in `lib/features`, shared visual components in `lib/shared`, and cross-feature state and storage in `lib/core`. Provider owns NovaStore. GoRouter owns URLs. CharacterController in `lib/features/character` owns semantic poses and one-shot reactions; renderer-specific animation stays inside the reusable character widget. The shared theme and visual tokens live in `lib/design_system/theme`. Hive CE stores a versioned local JSON snapshot; never silently overwrite an unreadable save. Firebase Authentication and Firestore are connected to the isolated development project documented in `docs/firebase-setup.md`. Cloud backups are explicit user actions. Keep local snapshot XP separate from trusted server rewards; direct writes to protected reward/unlock data remain denied. Never place privileged Firebase credentials in Flutter.

Run `dart format lib test`, `flutter analyze`, `flutter test`, and `flutter build web`. Record evidence and limitations in `docs/task-report.md`. Do not claim native device verification from web or widget checks.

For production-specification work, read `docs/implementation-plan.md` and `docs/decisions/001-production-migration.md` before changing state ownership, persistence, or backend integration. The current increment retains Provider; Riverpod and localization migration remain pending.
