# The optional backend and the owner's console

Chat Media Cleaner works with no backend at all, and that is still the default: a build made without
the Firebase values below has **no internet permission** and behaves exactly as before. This document
describes what changes when you switch the backend on, how to set it up, and what is still waiting
for a decision.

Modelled on the owner console of Devalay (another app by the same developer), cut down to what a
file manager can justify. Nothing in the repository creates or deploys anything by itself.

## What a backend-enabled build sends

| Where | What | When |
|---|---|---|
| Firestore `config/app` (read) | Nothing is sent; the app reads `minBuild`, `latestBuild` and one announcement. No account. | Each time the app opens |
| Firestore `installs/{uid}` | `firstSeen` (once), `lastSeen`, `v` app version, `build` build number, `lang` the phone's language code (`en`, `hi`…) | At most once a day, and **only after the user tapped "Share"** on the one-time question |
| Firestore `feedback/{auto}` | `uid`, `at`, `kind` (idea / problem / praise), `text` ≤ 2000 characters, `lang`, `v`, `build`, `done` | When the user sends feedback from Settings |

`uid` is a Firebase anonymous account made for the install the first time it reports or sends
feedback: a random id with no name, e-mail, phone number or advertising id behind it.

**Never sent:** file names, folder names, paths, counts or sizes of files, thumbnails, hashes, anything
from a chat, the device model, the Android version, location, contacts. `firestore.rules` refuses any
field that is not in the table (`installShape()`), and `tools/admin/rules.test.mjs` checks that a
record with `files`, `folder` or `dev` is rejected.

What the user controls (all in Settings → Privacy and feedback, shown only in a backend-enabled build):

- **Share anonymous statistics**: off until they answer the one-time card on the home screen ("Help
  improve the app?" → *Share* / *No thanks*). Nothing is reported before that answer.
- **Delete my statistics**: deletes `installs/{uid}`, their feedback and the anonymous account, and
  turns sharing off.
- The remote settings are read regardless (no account, nothing identifying is sent), so a forced
  update also reaches people who share nothing.

Code: `lib/features/backend/` (domain interfaces, Firebase adapters, controller, screens).

## The owner's console

Settings → tap the **Version** line 7 times → sign in with Google.

- **Overview** (`lib/features/admin/domain/admin_stats.dart`, unit-tested): installs; new today / 7 /
  30 days; active today / 7 / 30 days; not seen for 30+ days; opened on one day only; new installs per
  day for 14 days; splits by app version and by phone language. Reads up to 5000 install records per
  open (pull down to refresh). It counts only installs that share statistics, so treat the numbers as
  a floor; Play Console has the true install count.
- **Feedback**: open / done, with your own note per item, and delete. The latest 200.
- **App** (remote settings):
  - *Build on Google Play* (`latestBuild`): older builds get a "A newer version is available" card.
  - *Oldest build allowed* (`minBuild`): builds below it show only "Update needed" and a button to
    Google Play. The console asks before raising it, and both the console and the rules refuse a value
    above `latestBuild`. The last fetched settings are kept on the phone, so going offline does not
    lift the block; a damaged or missing document blocks nothing.
  - *Announcement*: title, message and an optional `https://` link, shown on the home screen until
    the user closes it.

Not ported from Devalay, on purpose: live presence, the per-user list, the event timeline, the support
chat and **push notifications**. Push would need a notification permission prompt, an FCM token per
install and a Cloud Function on the Blaze plan; the in-app announcement covers "tell everyone
something" without any of that. It can be added later behind the same gate.

### Who is an admin

Hiding the entry behind seven taps is a convenience. The control is `firestore.rules`: cross-install
reads and writes to `config/app` are allowed only for an account with the custom claim `admin: true`,
or one that has a document at `admins/{uid}`. No app can write either.

1. Open the console on your phone and sign in with Google. It says "Not an admin" and shows the
   account id.
2. Either run the script (needs `gcloud auth application-default login` as an owner of the project):

   ```bash
   cd tools/admin && npm install
   node set-admin-claim.mjs --project <project-id> --email you@gmail.com
   ```

   or create the Firestore document `admins/<account id>` (any field) in the Firebase console.
3. Tap **Check again** (the app fetches a fresh token).

`--revoke` removes the claim and signs that account out everywhere.

## Setting it up (needs your OK at each step)

Nothing below has been done. Each step is yours to take or to ask for.

1. **Create a Firebase project** (Spark plan is enough: no Cloud Functions). Add an Android app with
   package `dev.chandra.chat_media_cleaner`.
2. **Authentication** → enable *Anonymous* and *Google*. Register the SHA-1 of every signing
   certificate on the Android app: the upload key, the **Play app-signing key** (Play Console → Setup →
   App signing) and the debug key. Google sign-in fails without them.
3. **Firestore** → create the database (for example `asia-south1`), then deploy the rules:

   ```bash
   firebase deploy --only firestore:rules --project <project-id>
   ```

4. Copy `config/backend.example.json` to `config/backend.json` (git-ignored) and fill in the five
   values from the project's `google-services.json`. No `google-services.json` and no Gradle plugin
   are needed: the app starts Firebase from these values.
5. Build with them:

   ```bash
   flutter build appbundle --release --dart-define-from-file=config/backend.json
   ```

   Without `--dart-define-from-file` the same code builds the offline app: `BackendConfig.isConfigured`
   is false, Firebase is never started, every online screen and setting is hidden, and
   `android/app/build.gradle.kts` merges `src/offline/AndroidManifest.xml`, which removes the
   `INTERNET` and `ACCESS_NETWORK_STATE` permissions the Firebase libraries bring in. CI and
   `flutter run` without the file build that offline app.
6. Before a release with the backend: publish the new privacy policy and update Data safety
   ([docs/play/backend-privacy-changes.md](play/backend-privacy-changes.md)), and correct the store
   listing and the All files access declaration, which both say the app has no internet permission.
7. Recommended once it is live: turn on **App Check** (Play Integrity) for Firestore, so only the real
   app can write install records and feedback. Without it anyone with the project id can sign in
   anonymously and add junk records (they still can't read anything).

## Trying it locally (emulators, no real project)

```bash
firebase emulators:start --project demo-chat-media-cleaner        # needs Java 21+
(cd tools/admin && npm install && npm run seed)                   # test admin, installs, feedback
flutter run --dart-define-from-file=config/backend.emulator.json  # on an Android emulator
```

A **debug** build with `USE_EMULATORS` talks to the emulators on `10.0.2.2` and the console's sign-in
page also offers an e-mail sign-in for the seeded accounts (`owner@example.test` is an admin,
`guest@example.test` is not; password `emulator-only`). Release builds ignore the flag.

If ports 8080 and 9099 are taken (another project's emulators), start the emulators on other ports and
add `"FIRESTORE_EMULATOR_PORT"` and `"AUTH_EMULATOR_PORT"` to a copy of `config/backend.emulator.json`.
The emulators speak plain HTTP, which Android blocks by default; the **debug** manifest allows it for
`10.0.2.2` only (`android/app/src/debug/res/xml/network_security_config.xml`). Release builds don't
contain that file.

This was run once on an Android 16 emulator before the code was merged: the one-time question, the
install record (exactly `firstSeen`, `lastSeen`, `v`, `build`, `lang`), feedback, "Not an admin" →
`set-admin-claim.mjs` → **Check again** → the three tabs, and an announcement saved in the console
showing up on the home screen after a restart.

## Tests

```bash
flutter test                                  # stats, controllers and every screen, against fakes
(cd tools/admin && npm install && npm run test:rules)   # firestore.rules on the Firestore emulator
```

The Firebase adapters themselves (`lib/features/backend/data/firebase_*.dart`,
`lib/features/admin/data/firebase_admin_backend.dart`) are thin and are exercised only by running the
app against the emulators, as above. Google sign-in can only be tried against a real project.

## Costs and limits

- Spark Firestore: 50k reads and 20k writes a day. Each active install costs 1 config read a day plus,
  if it shares statistics, 1 read and 1 write. Opening the Overview reads every install record (up to
  5000).
- The download grows by about 2 MB (Firebase Auth, Firestore, Google sign-in), also in the offline
  build, where the libraries are present but never started.
- A backend-enabled build also declares `USE_BIOMETRIC`, `USE_FINGERPRINT` and `READ_GSERVICES`
  (from the Google sign-in libraries). The offline build removes them too.

## Decisions waiting on you

1. **Whether to ship the backend at all.** The app's listing, its privacy policy and its All files
   access declaration all rest on "no internet permission". An app that holds All files access *and*
   the internet permission is a different promise to users and a harder Play review. Shipping the
   offline build (today's behaviour) stays possible forever; the code costs it nothing but size.
2. Create the Firebase project and give it the SHA-1s (step 1–2).
3. Deploy `firestore.rules` (step 3).
4. Accept the data collection described above; publish the policy and Data safety changes.
5. Statistics are asked once and off until answered. Say so if you would rather have them on by
   default with an opt-out; that is a one-line change in `BackendController`, plus a policy edit.
6. Whether to add push announcements (see above).
7. Release a build made with `config/backend.json`.
