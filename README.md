# final_project

# Daily Journal App

A Flutter-based Daily Journal mobile application developed as part of the **Mobile Application Development Final Exam – Fall 2025**.

The app allows users to securely log in, create and manage journal entries, and enjoy a clean, modern UI with light and dark theme support.

---

## Features

-  Firebase Authentication (Email & Password)
-  Create, Read, Update, Delete (CRUD) journal entries
-  Real-time synchronization using Cloud Firestore
-  Light & Dark Mode with Material Design 3
-  Search and sort journal entries
-  Export journal entries to JSON
-  Import journal entries from JSON
-  Clean and responsive UI

---

## Technologies Used

- **Flutter** (Material Design 3)
- **Firebase Authentication**
- **Cloud Firestore**
- **Provider-style State Management**
- **Google Fonts**
- **Shared Preferences**

---

## Project Structure

lib/
├── data/
│   └── journal_firestore_service.dart
├── models/
│   └── journal_entry.dart
├── screens/
│   ├── login_screen.dart
│   ├── journal_list_screen.dart
│   └── add_entry_screen.dart
├── theme/
│   ├── app_theme.dart
│   └── theme_controller.dart
├── widgets/
│   ├── journal_entry_card.dart
│   └── empty_state.dart
└── main.dart

---

## Setup Instructions

1. Clone the repository
2. Run `flutter pub get`
3. Configure Firebase:
   - Create a Firebase project
   - Enable Email/Password Authentication
   - Enable Cloud Firestore
4. Add Firebase configuration files:
   - `google-services.json` (Android)
   - `GoogleService-Info.plist` (iOS)
5. Run the app:

---

## Authentication

- Users must log in using email and password
- Each user has isolated journal data stored using their UID in Firestore

---

## AI Usage

This project utilized AI tools (ChatGPT) to assist with:
- Understanding Flutter concepts
- Designing UI components
- Structuring Firebase integration
- Debugging runtime and layout issues

Full details are documented in **AI_INTEGRATION_LOG.md**.

---

## Academic Integrity

All code was written, reviewed, and fully understood by the student.  
AI tools were used strictly as learning and assistance aids.

---