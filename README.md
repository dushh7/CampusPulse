# CampusPulse

CampusPulse is a Flutter Android app for a campus lost-and-found service. The
current phase includes Firebase email/password authentication, Firestore item
reports, Storage photo uploads, and a private My Reports screen.

## Current status

- Login, student/faculty account registration, password reset, and sign-out are
  connected to Firebase Authentication.
- Authentication state controls access to the signed-in dashboard.
- Lost/found forms validate item details, category, location, and description;
  support selecting a date and a gallery photo; and collect a contact
  preference without putting an email address or phone number in a public
  report.
- Public item details are written to `items`. Contact preferences,
  identifying details, and Storage photo paths are written to the
  authenticated user's `users/{uid}/item_reports/{itemId}` subcollection.
- Reports and photos use Firestore batch writes and authenticated Storage
  uploads. Failed writes are surfaced and retain a retryable draft for the
  current app session.
- Firestore and Storage rules and the report query indexes are included in
  `firestore.rules`, `storage.rules`, and `firestore.indexes.json`. They must be
  deployed to the Firebase project before report writes and reads will work.
- Find matches ranks open lost/found report pairs by category, item-name
  similarity, and location similarity across the latest 50 open reports.
  These are suggestions, not confirmed matches.
- My Reports can generate a QR code that opens a public report page hosted by
  Firebase Hosting. The page shows public item details only.
- Accounts do not choose their own administrator role. Admin permissions must
  be granted by trusted backend configuration in a later phase.
- No Firebase project credentials are included in this repository. Without
  project settings the login screens remain available in a clearly labeled
  setup mode; the app never pretends that a sign-in succeeded.
- QR-based claim/recovery flows, notifications, and admin workflows are planned
  for later phases. Web app support remains unverified; the QR landing page is
  a separate static Hosting page.

## Data flow

![CampusPulse Firebase data flow](docs/images/campuspulse-firebase-flow.svg)

## Firebase setup and app workflow

The app gets Firebase options from compile-time Dart defines. No Firebase
configuration is stored in this repository. The Flutter app targets Android.
Register a Firebase Android app for app sign-in/report operations; a separate
Firebase Web app is useful for the public QR page's browser API key.

### 1. Create and configure the Firebase project

In the [Firebase Console](https://console.firebase.google.com/):

1. Create a Firebase project.
2. Register an Android app with application ID
   `edu.campuspulse.campus_pulse` (this must match
   `android/app/build.gradle.kts`).
3. Optionally register a **Web app** in the same project to obtain a web API
   key for QR report links. The Flutter app itself is Android-first; this web
   registration is only used by the static public report page.
4. Open **Authentication → Sign-in method** and enable **Email/Password**.
5. Create a **Cloud Firestore** database.
6. Create a **Cloud Storage** bucket. Copy its exact bucket name (for example,
   `your-project.firebasestorage.app` or the bucket name shown in your
   Firebase settings).
7. Copy the platform's API key and app ID, along with the project ID and
   messaging sender ID. The app ID for each platform is shown in that
   platform's Firebase app settings.
8. Install and sign in to the Firebase CLI, then deploy the repository's rules,
   indexes, and public report page:

```powershell
npm install -g firebase-tools
firebase login
firebase deploy --project YOUR_PROJECT_ID --only firestore:rules,firestore:indexes,storage,hosting
```

Make sure the Firebase project has a Hosting site. The default QR URL uses
`https://YOUR_PROJECT_ID.web.app/report.html`. If you use a custom Hosting
domain, pass it as `FIREBASE_PUBLIC_REPORT_BASE_URL` when running/building the
app. If your Android API key is restricted to Android apps, also pass the Web
app's API key as `FIREBASE_PUBLIC_REPORT_API_KEY`; that public key is included
in the QR URL so the page can read public item fields.

Firebase client configuration is not a substitute for access control. Do not
leave Firestore or Storage in test mode or deploy rules that allow unrestricted
read/write access. Review the included rules before deploying them, especially
the public-read access for safe fields in `items`.

### 2. Run with Firebase settings

Open a PowerShell terminal in the project directory (`C:\CampusPulse`). Supply
your own values in place of the placeholders below. The line-continuation
backtick must be the last character on each continued line.

For Android, start an emulator or connect a device, then use the **Android
app's** settings:

```powershell
flutter devices
flutter run -d YOUR_ANDROID_DEVICE_ID `
  --dart-define=FIREBASE_API_KEY=YOUR_ANDROID_API_KEY `
  --dart-define=FIREBASE_APP_ID=YOUR_ANDROID_APP_ID `
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=YOUR_MESSAGING_SENDER_ID `
  --dart-define=FIREBASE_PROJECT_ID=YOUR_PROJECT_ID `
  --dart-define=FIREBASE_STORAGE_BUCKET=YOUR_STORAGE_BUCKET
```

Replace `YOUR_ANDROID_DEVICE_ID` with an ID printed by `flutter devices`.
To build a configured Android debug APK, pass the same Android defines:

```powershell
const firebaseConfig = {
  apiKey: "AIzaSyBybQtKcSFwi6se7NTo_eW9r8jU56l-UwY",
  authDomain: "campuspulse-47c1c.firebaseapp.com",
  projectId: "campuspulse-47c1c",
  storageBucket: "campuspulse-47c1c.firebasestorage.app",
  messagingSenderId: "384141384748",
  appId: "1:384141384748:web:8ad1ca3a4d4ce36c91c589",
  measurementId: "G-GZGT0HGH1G"
};
```

The defines are required on every `flutter run` or `flutter build` invocation;
they are not saved by starting the app once. Do not put real project-specific
values in committed source files. `FIREBASE_STORAGE_BUCKET` is required for
photo upload and retrieval. If all required options are omitted, the app stays
in setup mode; if only some required options are supplied, it displays an
incomplete-configuration message. For a non-default Hosting domain, add
`--dart-define=FIREBASE_PUBLIC_REPORT_BASE_URL=https://YOUR_HOSTING_DOMAIN` to
the app run/build command. If the Android API key is restricted, also add
`--dart-define=FIREBASE_PUBLIC_REPORT_API_KEY=YOUR_WEB_API_KEY`.

The Flutter app is Android-first and does not have a configured web build
target. The static report page is independently hosted by Firebase Hosting.

### 3. Exercise the app

After launch, verify these actions against your Firebase project:

1. Register a test student/faculty account with an email address you can access.
2. Confirm the account appears in **Firebase Console → Authentication →
   Users**, then sign out and sign back in.
3. Use **Forgot password** and confirm the reset email arrives.
4. Submit a lost or found report with valid item details. The submit button
   sends it to Firebase; the form itself does not save before submission.
   Optionally attach a gallery photo and select a contact preference.
5. Confirm the public item is written to Firestore's `items` collection.
   Contact preference, identifying details, and the photo storage path belong
   in `users/{uid}/item_reports/{itemId}`; they must not be put in the public
   document.
6. Open **My Reports** and confirm the signed-in user can see their report.
   Check that a photo can be retrieved when one was uploaded. Use its QR
   button and open the link in a browser to verify the public report page.
7. From the dashboard, open **Find matches**. Create a test lost/found pair
   with the same category and similar item/location text and confirm the
   possible match is ranked above weaker candidates.
8. Sign out and confirm the signed-in dashboard is no longer accessible.

Report submissions write a public item and a private user report in one
Firestore batch. An attached photo is uploaded to
`item-photos/{itemId}/photo` first. The app limits photos to 10 MiB. A failed
write is shown to the user and retains a retryable draft for the current app
session.

### 4. Diagnose common setup issues

- **Firebase setup banner remains:** check that all four required defines
  (`FIREBASE_API_KEY`, `FIREBASE_APP_ID`,
  `FIREBASE_MESSAGING_SENDER_ID`, and `FIREBASE_PROJECT_ID`) are present and
  that the app was restarted with them.
- **Account creation says the provider is disabled:** enable
  **Authentication → Sign-in method → Email/Password** in the same Firebase
  project used by the app.
- **Firestore reports permission denied:** the database exists, but its rules
  do not authorize the operation, or the included rules have not been
  deployed. Do not work around this by enabling unrestricted access.
- **Firestore reports a missing index:** deploy `firestore.indexes.json` with
  `firebase deploy --project YOUR_PROJECT_ID --only firestore:indexes`.
- **Photo upload or download fails:** check that the Storage bucket exists,
  `FIREBASE_STORAGE_BUCKET` matches it exactly, and the included Storage rules
  have been deployed.
- **The QR page does not load:** deploy Hosting, verify the project has a
  Hosting site, and check that public reads of safe `items` fields are allowed
  by `firestore.rules`.
- **Android API key is rejected by the QR page:** if that key is restricted to
  Android apps, pass the Firebase Web app key using
  `FIREBASE_PUBLIC_REPORT_API_KEY` and verify the key allows the required
  Firebase API.

## Production and security checklist

Review and complete these before using real campus data:

- [ ] Deploy and test `firestore.rules`, `storage.rules`, and
  `firestore.indexes.json` against the intended Firebase project.
- [ ] Test rules with both an authorized account and an unrelated account;
  verify private contact/identifying details cannot be read through public
  item documents.
- [ ] Deploy Firebase Hosting and test each generated QR link in a
  signed-out browser.
- [ ] Confirm Firebase Authentication, Firestore, and Storage are enabled in
  the intended project and validate Android on an emulator or device.
- [ ] Configure production Android signing and review release configuration
  before distributing a release build.
- [ ] Grant administrator permissions only through trusted backend
  configuration. Accounts must not assign themselves administrator roles.

Notifications, admin workflows, and QR-based claim/recovery actions are planned
features and have not been implemented. A Flutter web app build target is not
configured.

## Run and verify

Start an Android emulator in Android Studio's Device Manager or connect an
Android device with USB debugging enabled. Then:

```powershell
flutter pub get
flutter devices
flutter run
```

For a Firebase-connected run, use the platform-specific command and defines
above. Run the existing static analysis and test suite with:

```powershell
flutter analyze
flutter test
```

Build a debug APK with Firebase defines as shown above. The APK is written to
`build/app/outputs/flutter-apk/app-debug.apk`.

## Project layout

- `lib/app.dart` configures the app, themes, and route handling.
- `lib/core/constants/` contains shared design constants.
- `lib/core/services/` contains Firebase initialization.
- `lib/core/theme/` contains light and dark Material 3 themes.
- `lib/core/widgets/` contains reusable interface states and controls.
- `lib/features/authentication/` contains Firebase Auth screens and services.
- `lib/features/dashboard/` contains the signed-in dashboard and session
  previews.
- `lib/features/lost_items/` contains lost/found report forms, match
  suggestions, My Reports, and QR-link generation.
- `public/report.html` is the static public page opened by report QR links.
- `firestore.rules`, `storage.rules`, and `firestore.indexes.json` define
  Firebase access controls and report query indexes.
- `lib/models/` contains report draft models.
- `lib/routes/` defines named app routes.
