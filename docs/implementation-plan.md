# Production specification adoption

The current request authorizes changes to the app using `nova-master-prompt.md`. Preserve all existing features and the Hive v1 save schema.

1. Character/design foundation: extract the shared master renderer into the character feature; add a semantic controller with deduplicated one-shot events, persistent-state restoration and lifecycle ownership; improve distinct poses; centralize visual tokens and theme components. Verify character, reduced motion, existing journeys and web build before the next stage.
2. Application foundation: migrate Provider ownership to Riverpod, add generated English/Burmese resources with bundled fonts and persisted dark/light/system settings, and retain GoRouter paths. Make the state migration explicit and preserve v1 data.
3. Firebase/authentication: inspect environment configuration before adding services. No Firebase project or authored Rive asset currently exists in the checkout. Track configuration and asset prerequisites without inventing working integration.
4. Expand product fields and flows, followed by trusted server rewards/synchronization and production verification, in the sequence specified by the master prompt.

Character art stays one original layered canvas model until an actual authored asset is supplied. Its renderer is isolated behind the reusable character widget; `.riv` integration remains an incomplete production criterion.

Current status, 2026-11-12: approved master reference sheets and transparent runtime artwork now replace the prototype illustration in the same Flutter character boundary. Firebase email accounts/private manual backups are connected. The motion roadmap increment extends the approved rig and environmental/reward motion; see `motion-roadmap-status.md`. Latest explicit project instructions retain Provider, so Riverpod and localization remain deferred. An authored NOVA Rive rig/vector source is still missing.
