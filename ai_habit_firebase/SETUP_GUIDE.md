# AI Habit Predictor — Firebase Edition
## Complete Setup & Project Guide

---

## WHAT THIS APP DOES

**AI Habit Predictor** is a Flutter mobile app that helps users build consistent daily habits using an AI-powered prediction engine.

### Core Features

| Feature | Description |
|---|---|
| **Habit Tracking** | Create habits with a name, description, and weekly target (1–7 days/week) |
| **Daily Logging** | Log each habit as Completed ✅ or Missed ❌ for any date in the past 30 days |
| **Streak Tracking** | Current streak and all-time best streak update automatically |
| **AI Insights** | On-device algorithm predicts tomorrow's failure risk (Low / Medium / High) |
| **Firebase Auth** | Email + password sign-up and login |
| **Firestore Backend** | All data stored in Cloud Firestore, syncs across devices |
| **Offline Support** | Firestore SDK caches data locally — app works without internet |

### How the AI Prediction Works

No external ML server is needed. The prediction runs entirely on the device:
1. Fetches the last 30 log entries for a habit
2. Computes `rate7` = completion rate over the last 7 days
3. Computes `rate30` = completion rate over the last 30 days  
4. `failureProbability = (1 - rate7) × 0.7 + (1 - rate30) × 0.3`
5. Maps to: Low (<30%), Medium (30–60%), High (>60%)
6. Generates a human-readable recommendation

### Data Structure in Firestore

```
Firestore
└── users/
    └── {uid}/                          ← one doc per user
        ├── email, displayName, ...
        └── habits/
            └── {habitId}/              ← one doc per habit
                ├── name, targetDays, currentStreak, ...
                └── logs/
                    └── {habitId_date}  ← one doc per day per habit
                        ├── date: "2025-01-15"
                        ├── completed: true
                        └── ...
```

---

## STEP 1 — Prerequisites

Install these tools before anything else:

```bash
# Flutter SDK (latest stable)
# Download from: https://docs.flutter.dev/get-started/install

# Check Flutter is working:
flutter doctor

# Node.js (needed for Firebase CLI)
# Download from: https://nodejs.org

# Firebase CLI
npm install -g firebase-tools

# FlutterFire CLI
dart pub global activate flutterfire_cli

# Verify both are available:
firebase --version
flutterfire --version
```

---

## STEP 2 — Create a Firebase Project

1. Go to **https://console.firebase.google.com**
2. Click **Add project**
3. Name it: `ai-habit-predictor` (or anything you like)
4. Disable Google Analytics (optional, simplifies setup)
5. Click **Create project**

---

## STEP 3 — Enable Firebase Services

### 3A — Enable Authentication

1. In Firebase Console → your project → **Authentication**
2. Click **Get started**
3. Go to **Sign-in method** tab
4. Click **Email/Password** → Enable it → Save

### 3B — Enable Firestore

1. In Firebase Console → **Firestore Database**
2. Click **Create database**
3. Choose **Start in test mode** (allows all reads/writes for 30 days — fine for development)
4. Pick any region → **Done**

### 3C — Set Firestore Security Rules (for production)

In Firestore → Rules tab, replace with:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

---

## STEP 4 — Connect Flutter to Firebase (FlutterFire CLI)

This is the **most important step**. It auto-generates `firebase_options.dart`
and the platform config files.

```bash
# 1. Navigate to the flutter_app directory
cd flutter_app

# 2. Log in to Firebase
firebase login

# 3. Run FlutterFire configure — it will ask you to pick your project
flutterfire configure

# When prompted:
#   - Select your project: ai-habit-predictor
#   - Select platforms: android, ios (uncheck others if you want)
#   - It will auto-generate:
#       lib/firebase_options.dart          ← replaces the placeholder
#       android/app/google-services.json   ← replaces the placeholder
#       ios/Runner/GoogleService-Info.plist ← replaces the placeholder
```

After this command completes, `flutter run` will work.

---

## STEP 5 — Android SHA-1 Fingerprint (Required for production)

For development with the debug keystore:

```bash
# Mac/Linux:
keytool -list -v \
  -keystore ~/.android/debug.keystore \
  -alias androiddebugkey \
  -storepass android -keypass android \
  | grep -E "SHA1|SHA256"

# Windows (CMD):
keytool -list -v ^
  -keystore %USERPROFILE%\.android\debug.keystore ^
  -alias androiddebugkey ^
  -storepass android -keypass android
```

Add the SHA-1 to Firebase Console:
- Project Settings → Your Android app → Add fingerprint

---

## STEP 6 — Run the App

```bash
# Inside flutter_app/
flutter pub get
flutter run
```

That's it. The app will launch on your emulator or device.

---

## STEP 7 — Create Your First Account

1. App opens on **Sign In** screen
2. Tap **"Don't have an account? Sign Up"**
3. Enter: display name, email, password (6+ chars)
4. Tap **Create Account**
5. You are logged in and redirected to the Dashboard
6. Tap **+ New Habit** to add your first habit
7. Tap the ✅ button on a habit card to log today's completion
8. Tap the 📊 button to see AI insights

---

## PROJECT FILE STRUCTURE

```
flutter_app/
├── lib/
│   ├── main.dart                          ← App entry, Firebase init, router
│   ├── firebase_options.dart              ← Generated by FlutterFire CLI
│   ├── models/
│   │   ├── app_user.dart                  ← User profile model
│   │   ├── habit.dart                     ← Habit model (Firestore ↔ Dart)
│   │   └── habit_log.dart                 ← Daily log model
│   ├── services/
│   │   ├── auth_service.dart              ← Firebase Auth wrapper
│   │   └── firestore_service.dart         ← All Firestore CRUD + streak logic
│   ├── providers/
│   │   ├── auth_provider.dart             ← Auth state (login/signup/logout)
│   │   ├── habits_provider.dart           ← Real-time habits stream + actions
│   │   ├── logs_provider.dart             ← Real-time logs stream + log action
│   │   └── insights_provider.dart         ← On-device AI prediction
│   ├── screens/
│   │   ├── auth/
│   │   │   ├── login_screen.dart
│   │   │   └── signup_screen.dart
│   │   ├── dashboard/
│   │   │   └── dashboard_screen.dart      ← Main screen, habit list
│   │   ├── habits/
│   │   │   └── add_habit_screen.dart
│   │   ├── logs/
│   │   │   └── daily_log_screen.dart      ← Log completion + history
│   │   └── insights/
│   │       └── insights_screen.dart       ← AI risk prediction
│   └── widgets/
│       ├── gradient_background.dart
│       ├── loading_button.dart
│       └── error_snack.dart
├── android/
│   ├── app/
│   │   ├── google-services.json           ← FROM FlutterFire CLI
│   │   ├── build.gradle.kts               ← Firebase + desugaring configured
│   │   └── src/main/
│   │       ├── AndroidManifest.xml        ← INTERNET permission + cleartext
│   │       └── kotlin/.../MainActivity.kt
│   ├── build.gradle.kts
│   ├── settings.gradle.kts               ← Google Services plugin declared
│   └── gradle.properties
└── ios/
    └── Runner/
        ├── AppDelegate.swift              ← FirebaseApp.configure() called here
        └── GoogleService-Info.plist       ← FROM FlutterFire CLI
```

---

## TROUBLESHOOTING

| Problem | Fix |
|---|---|
| `firebase_options.dart has REPLACE_ values` | Run `flutterfire configure` inside `flutter_app/` |
| `FirebaseException: permission-denied` | Enable Firestore test mode or update security rules |
| `PlatformException: network_error` | Check internet connection; Firestore needs internet for first sync |
| `Gradle build fails` | Run `flutter clean && flutter pub get` then rebuild |
| `minSdk error` | Already set to 21 in `app/build.gradle.kts` — should not happen |
| `duplicate class` error | Add `multiDexEnabled = true` — already done |
| App stuck on login screen | Check Firebase Auth is enabled in console |
| `No Firebase App '[DEFAULT]'` | `FirebaseApp.configure()` in AppDelegate.swift is already set — clean build |

---

## WHAT WAS REMOVED / REPLACED FROM THE ORIGINAL PROJECT

| Original | Replacement | Reason |
|---|---|---|
| FastAPI + PostgreSQL + Docker backend | Firebase Firestore | No server to run, works everywhere |
| `dio` HTTP client | Firebase SDK | Firestore SDK handles all networking |
| JWT tokens + manual auth | Firebase Auth | Production-grade auth, no custom server |
| `google_sign_in` (broken, needed OAuth setup) | Email/password only | Works immediately with no extra config |
| `go_router` with broken redirect | Fixed router with proper `refreshListenable` | Auth-aware navigation that actually works |
| int-based IDs | String Firestore document IDs | Correct for Firestore |
| ML prediction (scikit-learn on Python server) | On-device Dart algorithm | No server needed, instant results |
