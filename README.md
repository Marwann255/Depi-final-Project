<div align="center">

<img src="docs/architecture.png" alt="Pharaoh Lense overview" width="100%"/>

# 🏺 Pharaoh Lense

### AI-Powered Ancient Egyptian Artifact Recognition

Point your camera at an artifact, identify it **on-device**, and ask an **AI tour guide** about its story, in Arabic or English.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![TensorFlow Lite](https://img.shields.io/badge/TensorFlow_Lite-FF6F00?style=for-the-badge&logo=tensorflow&logoColor=white)
![Gemini](https://img.shields.io/badge/Gemini-8E75B2?style=for-the-badge&logo=googlegemini&logoColor=white)

**Built for the DEPI (Digital Egypt Pioneers Initiative), Mobile Development (Flutter) Track**

</div>

---

## 📑 Table of Contents

- [Overview](#-overview)
- [Features](#-features)
- [Screenshots](#-screenshots)
- [How Recognition Works](#-how-recognition-works)
- [AI Tour Guide](#-ai-tour-guide)
- [System Architecture](#-system-architecture)
- [Tech Stack](#-tech-stack)
- [Project Structure](#-project-structure)
- [Getting Started](#-getting-started)
- [Git Workflow](#-git-workflow)
- [Limitations](#-limitations)
- [Team](#-team)

---

## 🌟 Overview

Visitors to museums and archaeological sites often struggle to identify what they are looking at and to understand its meaning.

**Pharaoh Lense** solves this in three steps:

1. 📸 **Capture** a photo of an artifact (camera or gallery).
2. 🔍 **Identify** the most likely match using an on-device TensorFlow Lite model.
3. 🤖 **Ask** the AI guide anything about it, powered by Gemini through Firebase AI.

It also includes a **Trip Tracker** so travelers can plan visits and track the places they have seen.

---

## ✨ Features

| Feature | Description |
|---|---|
| 📸 **Artifact Scanner** | Take a photo with the camera or pick one from the gallery |
| 🧠 **On-device Recognition** | Image embeddings are matched against a local gallery with no server round trip |
| 🏛️ **Artifact Information** | Name, period, category, date range, and match confidence |
| 🤖 **AI Tour Guide** | Streaming chat in **Arabic & English**, focused on ancient Egyptian artifacts |
| 🗺️ **Trip Tracker** | Create trips, check off places, and watch the progress bar fill up |
| 🔐 **Flexible Sign-in** | **Google Sign-In** or **Guest** mode via Firebase Authentication |
| ☁️ **Cloud Sync** | Profile and trips stored in Cloud Firestore |
| 🛡️ **App Check** | Firebase App Check protects backend resources |

---

## 📱 Screenshots

<div align="center">

| Welcome | Home | Scanner | Artifact Info |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/welcome.png" width="200"/> | <img src="docs/screenshots/home.png" width="200"/> | <img src="docs/screenshots/scan.png" width="200"/> | <img src="docs/screenshots/artifact_info.png" width="200"/> |

| AI Tour Guide | Trips | Trip Progress | Trip Completed |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/ai_guide.png" width="200"/> | <img src="docs/screenshots/trips_list.png" width="200"/> | <img src="docs/screenshots/trip_progress.png" width="200"/> | <img src="docs/screenshots/trip_complete.png" width="200"/> |

| Guest Profile | Settings |
|:---:|:---:|
| <img src="docs/screenshots/profile_guest.png" width="200"/> | <img src="docs/screenshots/settings.png" width="200"/> |

</div>

---

## 🧠 How Recognition Works

Recognition runs **entirely on the device**:

```
Photo (camera / gallery)
   │
   ▼
Orientation fix & resize (224×224)
   │
   ▼
RGB preprocessing
   │
   ▼
TensorFlow Lite embedder  ──►  1280-D image embedding
   │
   ▼
Similarity match against the local gallery (89 artifact IDs)
   │
   ▼
Top match  +  metadata from lookup.json
```

Because the gallery embeddings and the model ship with the app, identification works without any network call. Only the AI chat needs internet.

---

## 🤖 AI Tour Guide

- Built with **Firebase AI** and **Gemini** (`gemini-3.5-flash-lite`).
- Responses are **streamed** for a fast, chat-like experience.
- Supports **Arabic and English**.
- The system prompt focuses the model on ancient Egyptian artifacts and instructs it **not to guess names or dates** it is unsure about.

---

## 🏗️ System Architecture

```mermaid
flowchart LR
    U([User]) --> A[Flutter App]
    A --> R[Local TFLite Model<br/>+ Local Gallery Embeddings]
    R --> M[Artifact Match / Details]
    A --> F[Firebase AI]
    F --> G[Gemini]
    G --> S[Streaming Chat Response]
    A --> AU[Firebase Auth<br/>Google Sign-In]
    A --> FS[(Cloud Firestore)]
    A --> AC[App Check]
```

The full overview infographic is available in [`docs/architecture.png`](docs/architecture.png).

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | Flutter, Dart 3.11 |
| **State Management** | `flutter_bloc` |
| **Authentication** | Firebase Auth, Google Sign-In (plus Guest mode) |
| **Database** | Cloud Firestore |
| **AI / Chat** | Firebase AI, Gemini |
| **On-device ML** | `tflite_flutter` (TensorFlow Lite) |
| **Media** | `camera`, `image_picker`, `image` |
| **Security** | Firebase App Check |
| **Collaboration** | Git, GitHub (feature branches, pull requests) |

---

## 📂 Project Structure

```
lib/
├── core/
│   ├── models/        # Data models (e.g. auth user model)
│   ├── router/        # app_routes.dart, route_name.dart
│   ├── service/       # Recognition, AI chat, Firebase services
│   ├── theme/         # App theme (black & gold)
│   ├── utils/         # Helpers
│   └── widgets/       # Reusable widgets
├── data/              # Repositories (auth, dashboard, profile, settings, trips)
├── ui/
│   ├── auth/          # Welcome / Google / Guest sign-in
│   ├── home/          # Home dashboard
│   └── ...            # Onboarding, scanner, artifact info, AI chat, trips, profile, settings
├── firebase_options.dart
└── main.dart
assets/                # TFLite model, gallery embeddings, lookup.json, images
docs/                  # Architecture infographic & screenshots
```

> Adjust the tree above to match your exact folders if they differ.

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart 3.11 or newer)
- Android Studio or VS Code with the Flutter extension
- A Firebase project
- [Firebase CLI](https://firebase.google.com/docs/cli) and [FlutterFire CLI](https://firebase.flutter.dev/docs/cli)

### 1. Clone the repository

```bash
git clone https://github.com/Marwann255/Depi-final-Project.git
cd Depi-final-Project
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Configure Firebase

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Then in the Firebase console:

1. **Authentication:** enable the **Google** provider.
2. **Firestore:** create a database and deploy `firestore.rules`.
3. **Firebase AI Logic:** enable it for your project (Gemini).
4. **App Check:** register your app. For debug builds, add the debug token printed in the console.
5. **Google Sign-In on Android:** add your debug and release **SHA-1 / SHA-256** fingerprints to the Android app.

### 4. Run the app

```bash
flutter run
```

> ⚠️ **Debug App Check:** if you see `Failed to exchange debug token` in the logs, register the debug token shown in the console under *App Check → Apps → Manage debug tokens*.

---

## 🔀 Git Workflow

We worked as a team of four using feature branches and pull requests:

| Branch | Purpose |
|---|---|
| `main` | Stable, release-ready code |
| `development` | Integration branch for all features |
| `splash_screen` | Splash & onboarding |
| `home_screen` | Home dashboard |
| `chatbot_feature` | AI tour guide chat |
| `trip_tracker` | Trip tracking |

Each feature is developed in its own branch, reviewed through a pull request, and merged into `development`.

---

## ⚠️ Limitations

- Recognition returns the **top similarity match**. Results are **suggestions, not definitive archaeological verification**.
- The recognizer covers the artifacts in the local gallery only (currently **89 IDs**).
- The AI guide needs an internet connection and may make mistakes; always verify important facts.

---

## 👥 Team

| Name | Role | GitHub |
|---|---|---|
| Anas Sofy | Flutter Developer | [@your-username](https://github.com/your-username) |
| _Teammate 2_ | _Role_ | [@username](https://github.com/username) |
| _Teammate 3_ | _Role_ | [@username](https://github.com/username) |
| _Teammate 4_ | _Role_ | [@username](https://github.com/username) |

**Mentor / Instructor:** _name_

---

<div align="center">

Built with ❤️ for **DEPI, Digital Egypt Pioneers Initiative**

⭐ If you like this project, give it a star!

</div>
