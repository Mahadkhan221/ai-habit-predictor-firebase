# ✨ AI Habit Predictor — Firebase Edition ✨

> Transform your daily routines into long-term habits with an intelligent, offline-first Flutter application powered by on-device AI predictions and Cloud Firebase.

---

## 🚀 Welcome to AI Habit Predictor

**AI Habit Predictor** is a modern, cross-platform Flutter application engineered to help users track habits, analyze trends, and preemptively manage routine failures. By combining a local statistical prediction algorithm with a seamless Firebase backend, the app delivers a private, reliable, and intelligent personal habit assistant.

### 🌟 Core Features

- **📊 Habit Tracking:** Set weekly targets (1–7 days/week) with custom names and clear, descriptive goal tags.
- **✅ Daily Logging:** Quick-log completions or misses for the last 30 days.
- **🔥 Streak Tracking:** Keep your motivation high with automatically updated current and all-time best streaks.
- **🔮 On-Device AI Prediction:** A local algorithm predicts tomorrow's failure risk (`Low`, `Medium`, `High`) and suggests personalized recommendations based on your completion history.
- **🔒 Production-Ready Auth:** Built-in secure email & password login with Firebase Authentication.
- **🌐 Offline-First Firestore:** Full cloud synchronization backed by Firestore's local cache. Keep tracking even when you are completely offline!

---

## 🧠 How the On-Device AI Works

No expensive GPU servers or complex web requests needed. Your prediction analysis runs instantly and securely on-device:

1. **History Retrieval:** The app analyzes your completion logs for the last 30 days.
2. **Short-Term Trend ($Rate_{7}$):** Completion rate over the last 7 days.
3. **Long-Term Trend ($Rate_{30}$):** Completion rate over the last 30 days.
4. **Weighted Risk Calculation:** 
   $$\text{Failure Probability} = (1 - Rate_{7}) \times 0.7 + (1 - Rate_{30}) \times 0.3$$
5. **Risk Mapping & Dynamic Coaching:**
   - 🟢 **Low Risk (<30%):** You're on track! Keep up the momentum.
   - 🟡 **Medium Risk (30–60%):** Slipping slightly. A gentle prompt recommends focusing on today.
   - 🔴 **High Risk (>60%):** Attention needed! Actionable advice helps you restart without guilt.

---

## 📁 Project Architecture

The codebase follows a clean, provider-based architecture designed for clarity and maintainability:

```text
flutter_app/
├── lib/
│   ├── main.dart                 # App Entry Point, Routing, & Firebase Init
│   ├── models/                   # Data Schema (User, Habit, Log)
│   ├── services/                 # Firebase Auth & Firestore CRUD Interfaces
│   ├── providers/                # Real-Time State Providers (Riverpod/Provider style)
│   ├── screens/                  # Auth, Dashboard, Logs, & Insights Screens
│   └── widgets/                  # Reusable UI (Loading, Background, Alerts)
```

### 🗄️ Firestore Schema

```text
Firestore Database
└── users/
    └── {uid}/                          ← One document per registered user
        ├── email
        ├── displayName
        └── habits/
            └── {habitId}/              ← Subcollection of habits
                ├── name
                ├── targetDays
                ├── currentStreak
                └── logs/
                    └── {habitId_date}  ← Subcollection of logs (e.g., "habit123_2026-06-20")
                        ├── date
                        └── completed
```

---

## 🛠️ Step-by-Step Installation & Setup

Set up your workspace and get the project running locally in just a few minutes.

### 📋 Prerequisites

Ensure you have the following installed:
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (latest stable)
- [Node.js](https://nodejs.org) (for the Firebase CLI)
- Firebase CLI & FlutterFire CLI

```bash
# Verify Flutter
flutter doctor

# Install Firebase CLI globally
npm install -g firebase-tools

# Activate FlutterFire CLI
dart pub global activate flutterfire_cli
```

### 1️⃣ Create your Firebase Project
1. Open the [Firebase Console](https://console.firebase.google.com).
2. Create a project named `ai-habit-predictor`.
3. In **Authentication**, enable the **Email/Password** sign-in method.
4. Under **Firestore Database**, create a database. Select **Start in Test Mode** (fine for initial development).

### 2️⃣ Configure Cloud Security Rules
Go to **Firestore Database** ➔ **Rules** tab, and paste the following configuration:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### 3️⃣ Connect the Flutter App
Navigate to the app folder and initialize Firebase configuration:
```bash
cd ai_habit_firebase/flutter_app
firebase login
flutterfire configure
```
Select your project (`ai-habit-predictor`) and check `android` and `ios`. This automatically generates files like `firebase_options.dart`.

### 4️⃣ Add Android Keystore (SHA-1)
For Android Google Play Services compatibility, find your debug SHA-1 signature:
```powershell
# Windows PowerShell
keytool -list -v `
  -keystore $env:USERPROFILE\.android\debug.keystore `
  -alias androiddebugkey `
  -storepass android -keypass android
```
Add the generated SHA-1 fingerprint in your Firebase Project Settings under the Android App section.

### 5️⃣ Run the Application
```bash
flutter pub get
flutter run
```

---

## 🤝 Contribution & License
This project is prepared for demonstration and open-source distribution. Feel free to fork, open pull requests, or log issues to enhance the predictive algorithm or offline capabilities! 
