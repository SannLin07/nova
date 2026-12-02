# Nova Firebase connection

Connected development project: **nova-universe-dev-20261111** (NOVA Development). Created and configured for this app; billing has not been enabled. Firestore Standard uses the default database in Singapore (`asia-southeast1`) with the free tier enabled. Configuration was verified on 2026-11-12.

Console: https://console.firebase.google.com/project/nova-universe-dev-20261111/overview

## What works

- Firebase initialization in the app bootstrap, with bounded startup and retry.
- Email/password registration, sign-in, password recovery, verification-email sending, account refresh and sign-out.
- Private Firestore backup/restore, requiring a verified email.
- Optimistic concurrency through a transaction and revision number; a stale device cannot overwrite a newer cloud revision silently.
- Snapshot validation before upload/restore. Current backup size limit: 450,000 UTF-8 bytes.
- Existing local progress remains on the device; signing in never automatically imports, uploads or replaces it.

Open Settings → Manage account. Create an account, verify the email, choose Refresh account, then Refresh backup. Back up this device explicitly. Restore asks for confirmation and saves the previous local snapshot under `recovery-before-restore` in the existing `nova_v1` Hive box before replacing it.

Backups are personal archives. Their XP is untrusted local progress, not an authoritative server reward balance. No client can write Firestore reward, level-summary or unlock records under the deployed rules. The data model intentionally starts with one bounded backup document, not unlimited mission/history arrays in a profile document. Per-record synchronization and trusted server reward processing remain future work.

## Platform configuration

| Platform | Firebase app ID | Identity |
| --- | --- | --- |
| Web | `1:137607386564:web:039d6e3024888f6b568091` | NOVA Web |
| Android | `1:137607386564:android:df7a494cc249cc0e568091` | `app.nova.nova` |
| iOS | `1:137607386564:ios:d1f1f1cb68e1f452568091` | `app.nova.nova` |

Public client configuration is in `lib/firebase_options.dart`, `config/firebase/*.dev.json`, `android/app/google-services.json`, and `ios/Runner/GoogleService-Info.plist`. These are Firebase client identifiers, not Admin credentials. Flutter initializes through explicit FirebaseOptions. Android/iOS apps are registered and configured; device builds and sign-in have not been verified. Re-run FlutterFire configuration when adding native services that require additional Gradle/Xcode integration.

Normal `flutter run` and `flutter build web` select this development project. Use a complete matching `--dart-define-from-file=config/firebase/<platform>.dev.json` for explicit environment selection. Partial overrides are rejected to avoid mixing projects. `--dart-define=NOVA_OFFLINE=true` starts the existing local experience without Firebase.

No passwords, Firebase CLI tokens, service-account files or privileged credentials are in the client configuration. Local development auth domains include `localhost` and `127.0.0.1`.

## Access rules and environment boundaries

`users/{uid}/backups/main` contains schemaVersion, payload, revision and a server timestamp. Only the matching verified user may read/create/update it. All other client database paths are denied. Payload is an untrusted private archive; it is not interpreted by rules as proof of earned rewards. Invalid backup formats are rejected by the client before restore.

`firestore.rules` and `firestore.indexes.json` are deployed to the development project. The large payload field is exempted from indexing. Test rules locally before changing deployment:

```sh
npm install --prefix backend
npx --yes firebase-tools emulators:exec --only auth,firestore --project demo-nova 'npm --prefix backend test'
```

The explicit `demo-nova` target prevents emulator tests from reaching the real project. Deployment uses an explicit real project:

```sh
npx --yes firebase-tools deploy --only firestore:rules,firestore:indexes --project nova-universe-dev-20261111
```

Only use that deployment command for this development project. Production/staging projects are not configured. No Hosting, Functions, Storage bucket, FCM, Analytics, Crashlytics or App Check enforcement was provisioned by this connection task. A bucket name appearing in public SDK options does not establish an active Storage integration. Google/Apple sign-in is not shown as working.

## Verification

- Flutter tests: 31 passed, including backup validation, stale revision failure, account-switch races, real Hive recovery preservation, disconnected-cloud UI, full account-form/backup-control wiring, startup retry, preservation of navigation during initialization, and prior app behavior.
- Firestore Emulator Suite: 8 tests passed for owner access, denied signed-out/cross-user/unverified access, field/schema/size validation, revisions, timestamps and denied trusted-reward writes.
- A live disposable development identity successfully registered and established a verified session. A real Firestore transaction saved a fixture and read it from the server. Deployed rules denied cross-user and signed-out reads. The fixture and identity were removed afterward. This test never uploaded the user's local progress.
- The backend test dependency audit reported zero vulnerabilities after applying a compatible patched grpc dependency override.

The live smoke script is `backend/test-live.mjs`. It is restricted to the exact development project and requires an existing signed-in official Firebase CLI installation via `FIREBASE_CLI_LIB`. It keeps administrator credentials and generated test passwords in memory only. The script creates and removes its own disposable fixtures; it is not part of Flutter or a production authentication bypass.

Email inbox delivery and real-device flows still need user/device validation. App Check, abuse controls, automatic sync, account deletion and server-validated rewards require additional implementation before a production release.

Official references checked during setup: https://firebase.google.com/docs/flutter/setup ; https://firebase.google.com/docs/auth/flutter/password-auth ; https://firebase.google.com/docs/firestore/security/rules-conditions ; https://firebase.google.com/docs/firestore/manage-data/transactions ; https://firebase.google.com/docs/emulator-suite/install_and_configure .

Final checks: `flutter analyze` clean, `flutter build web` successful. Browser review confirmed live Firebase bootstrap, the real sign-in form and account-page refresh without losing the route. Screenshot: `nova-firebase-account.jpg`.
