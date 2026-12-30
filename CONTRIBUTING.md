# Contributing to ScanSafe.AI

ScanSafe is a Flutter ingredient scanner. Android is the primary target. The
[public snapshot](README.md) omits private integrations and **a fresh clone
cannot yet build the full app**. You can still review code, improve documentation,
write isolated tests, or reproduce build issues without production access.

## Start a change

1. Check existing issues and pull requests for related work. For a large change,
   describe the problem and proposed approach in an issue first.
2. Fork [ScanSafe](https://github.com/AhmxAli07/ScanSafe). In Git Bash, replace
   `YOUR_USERNAME` below with your GitHub username.

```bash
git clone https://github.com/YOUR_USERNAME/ScanSafe.git
cd ScanSafe
git remote add upstream https://github.com/AhmxAli07/ScanSafe.git
git remote -v
```

For an existing clone, check `git remote -v` first. Add `upstream` only if it
is missing. `origin` should point to your fork and `upstream` to the original
repository.

Start each change from a clean working tree. Save unfinished work on its own
branch first. If the fast-forward fails, inspect the diverging commits before
continuing. Avoid force-pushing or discarding your changes.

```bash
git status --short --branch
git fetch upstream
git switch master
git merge --ff-only upstream/master
git push origin master
git switch -c fix/scan-history
```

Use a branch name that describes your change. Keep setup work separate from
unrelated UI or feature changes.

## Check your Android environment

The reference environment uses Flutter 3.50.1 stable, Dart 3.14.0, JDK 17,
Android SDK 36 and NDK 28.2.13676358. The project targets Android API 36 and
defaults to a minimum of API 24. Check the JDK selected by Flutter in
`flutter doctor -v`. It can differ from the one on your shell path.

```bash
flutter --version
flutter doctor -v
flutter pub get --enforce-lockfile
git status --short
```

The [wrapper](android/gradle/wrapper/gradle-wrapper.properties) specifies Gradle
9.3.1. [Android settings](android/settings.gradle.kts) specify AGP 9.1.1 and
still declare Kotlin 2.1.0. Flutter 3.50 requires an applied Kotlin Gradle
Plugin of at least 2.4.10 when using that plugin. If the build fails, include
the actual version from the diagnostic and the first error in your issue.
See [Flutter's Android tool requirements](https://docs.flutter.dev/release/breaking-changes/android-build-tool-minimum-versions).

The Windows runner is scaffolding. Windows startup and mobile-only features
have not been verified on desktop.

## Understand the missing build inputs

| Area | What to check |
| --- | --- |
| Android | The main `android/app/src/main/AndroidManifest.xml` is excluded. A local debug manifest needs the launcher, permissions, FileProvider and test ad metadata. Preserve the application ID `com.ahmadali.scansafeai` and existing launcher class. |
| Signing | [The app build script](android/app/build.gradle.kts) reads release properties during configuration. Missing values can block debug tasks. Report this as a build issue. Never request a release keystore or use someone else's signing credentials. |
| Dart imports | `lib/service/helper.dart`, `lib/test/ads_open.dart` and `lib/test/banner_ads.dart` are private. Local development needs substitutes for `analyzeAndCache`, `AppOpenAdManager` and `MyBannerAdWidget`. Use synthetic responses and test ads. |
| Environment | [pubspec.yaml](pubspec.yaml) bundles `.env` as an asset. Use an empty file or dummy values only. Anyone with the application package can extract bundled files, even when Git ignores them. |
| Firebase | [Startup](lib/main.dart) imports `lib/firebase_options.dart`. Android also uses `android/app/google-services.json`. Both are local files. Choose an isolated environment below. |

A fork grants no production permissions. Never request or upload production
configuration, AI keys or prompts, service account files, signing material,
personal scans or user records. If you suspect a leak, contact the maintainer
privately and keep the value out of issues, logs and screenshots.

## Choose an isolated Firebase environment

### Local emulators

Use a Firebase CLI and JDK compatible with the
[Local Emulator Suite](https://firebase.google.com/docs/emulator-suite/install_and_configure).
The following example runs Authentication and Firestore on your computer.
Use a separate directory outside the checkout. Save both files there before
starting the services. Keep the rules local.

**`firebase.emulators.json`**

```json
{
  "firestore": { "rules": "firestore.emulator.rules" },
  "emulators": {
    "auth": { "host": "127.0.0.1", "port": 9099 },
    "firestore": { "host": "127.0.0.1", "port": 8080 }
  }
}
```

**`firestore.emulator.rules`**

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
      match /history/{scanId} {
        allow read, write: if request.auth != null && request.auth.uid == uid;
      }
    }
  }
}
```

```bash
firebase emulators:start --only auth,firestore --project demo-scansafe --config firebase.emulators.json
```

**Starting emulators does not redirect the current app.** It has no emulator
switch yet. A local debug integration must use matching demo-only Android
resources and Dart configuration for `demo-scansafe`. Check for overrides under
`android/app/src/`. Never mix live Android resources with demo Dart options.

For an Android Studio emulator, a dedicated demo entry point can use the
following connections immediately after demo Firebase initialization, before
any Auth lookup, Firestore use or `runApp`. The snippet assumes the Firebase
Core, Auth and Cloud Firestore imports are present.

```dart
if (Firebase.app().options.projectId != 'demo-scansafe') {
  throw StateError('Expected the local demo project.');
}
await FirebaseAuth.instance.useAuthEmulator('10.0.2.2', 9099);
FirebaseFirestore.instance.useFirestoreEmulator('10.0.2.2', 8080);
```

Use synthetic email/password accounts and test images. Verify users can read
their own profile and scan history, while signed-out users and other accounts
cannot. Keep live OAuth, ads and AI calls disabled. See the
[Auth](https://firebase.google.com/docs/emulator-suite/connect_auth) and
[Firestore](https://firebase.google.com/docs/emulator-suite/connect_firestore)
connection guides.

### Your own development project

Use an existing, independently secured Firebase development project you
control. Follow the [FlutterFire setup guide](https://firebase.google.com/docs/flutter/setup)
with its Android registration. Verify that the Android package, Firebase App ID,
project ID and sender agree across your local JSON and Android Dart options.
Use test accounts and enforce ownership on `users/{uid}` and
`users/{uid}/history/{scanId}` in the default database.

[Google sign-in](lib/utils/google_wid.dart) currently passes a fixed web OAuth
client ID. For local testing use your project's web client and your own debug
signing certificate. Replacing the JSON alone may leave that override active.
Keep project-specific values out of the pull request. See
[Android Google Sign-In setup](https://pub.dev/packages/google_sign_in_android).

## Verify and submit

For code changes, format the Dart files you touched. When the relevant local
inputs are available, run the checks that apply to your change.

```bash
flutter analyze
flutter test
flutter build apk --debug
flutter devices
```

[The current widget test](test/widget_test.dart) still expects a counter.
Report existing failures separately from failures introduced by your change.
For device testing, confirm your debug build uses only test services before
running `flutter run -d DEVICE_ID`. Verify permission denial as well as the
successful scan path when changing the camera or gallery.

Review the exact files you intend to publish. For example, for a guide-only
change in Git Bash, run the following from the repository root.

```bash
git status --short
git add -- CONTRIBUTING.md
git diff --cached --check
git diff --cached
git commit -m "docs: clarify Android setup requirements"
git push -u origin HEAD
```

- Stage specific files. Do not force-add ignored files, upload app binaries or
  include build reports. Keep `pubspec.lock` and tracked plugin registrations
  consistent with intentional dependency changes.
- Open a pull request from your fork's topic branch into `AhmxAli07/ScanSafe`
  on `master`. Explain the problem, the change and how to reproduce it.
- List tests that passed, failed or could not run, with the reason for any
  skipped checks. Include the platform and tool versions for build issues.
  Redact personal paths, device IDs, account information and secrets.
- Address review feedback by pushing follow-up commits to the same branch.
