# RemoteWard User Feedback Application

A production-oriented Flutter application for authenticated device owners to collect structured user feedback (reporter details, bug descriptions, auto-captured device telemetry, and screenshots/videos) offline, persist everything in a normalized SQLite database, store media/exports in Android Scoped Storage via `MediaStore`, and export CSV reports behind biometric authentication.

---

## Demo Video & Screenshots

### Walkthrough Video
> Watch the full 5-screen flow + biometric CSV export demo: **[`docs/demo/demo.mp4`](docs/demo/demo.mp4)**

<video src="https://github.com/inderjeet20/remoteward-assignment/raw/main/docs/demo/demo.mp4" controls width="320"></video>

### App Screenshots

| 1. Google Login | 2. User Details | 3. Bug Description |
| :---: | :---: | :---: |
| ![Google Login](docs/screenshots/01_google_login.png) | ![User Details](docs/screenshots/02_user_details.png) | ![Bug Description](docs/screenshots/03_bug_description.png) |

| 4. Media Collection | 5. Thank You (Auto-Redirect) | 6. History & Biometric Export |
| :---: | :---: | :---: |
| ![Media Collection](docs/screenshots/04_media_collection.png) | ![Thank You](docs/screenshots/05_thank_you.png) | ![History & Export](docs/screenshots/06_history_export.png) |

---

## Key Features & Architecture

### 1. Clean 5-Screen Flow (Mobbin-Inspired Animated UI)
1. **Google Login Screen**: Firebase Google Sign-In (`AuthBloc`) with animated hero and security overview. Only the authenticated device owner can access the app.
2. **User Details Screen**: Collects reporter name, email, and contact number with validation, plus an owner header bar for viewing collected feedback history, triggering biometric CSV export, and signing out.
3. **Bug Description Screen**: Severity & category chips, issue title, detailed description, and auto-captured device metadata (`DeviceInfoService`).
4. **Media Collection Screen**: Capture photos/videos or pick from gallery; persists attachments into Android Scoped Storage (`Downloads/RemoteWardFeedback/Media`) via a custom Kotlin `MediaStore` `MethodChannel`.
5. **Thank You Screen**: Animated confirmation with a 4-second countdown progress bar that automatically redirects back to **User Details Screen** and resets the form for the next submission.

### 2. State Management & Dependency Injection
- **BLoC (`flutter_bloc`)**: Separate `AuthBloc`, `FeedbackFormBloc`, and `ExportBloc` so every UI state transition is deterministic, testable, and decoupled from widgets.
- **Dependency Injection (`get_it`)**: `setupServiceLocator()` registers all services (`DatabaseService`, `AuthService`, `BiometricService`, `DeviceInfoService`, `MediaStoreService`, `CsvExportService`) as lazy singletons and BLoCs as factories.

### 3. Data Persistence & Scoped Storage
- **Normalized SQLite (`sqflite`)**: Dedicated `DatabaseService` with `feedback_entries` and `feedback_media` tables, `ON DELETE CASCADE` foreign keys, indexes on `created_at`, `device_owner_uid`, and `feedback_id`, and atomic transactions.
- **Android Scoped Storage (`MediaStore`)**: Custom Kotlin `MethodChannel` (`com.remoteward.feedback/mediastore`) in `MainActivity.kt` writes both media and exported CSVs to `Downloads/RemoteWardFeedback/` using `MediaStore.Downloads` with `IS_PENDING` atomic writes on Android 10+ (API 29+) and `MediaScannerConnection` fallback on older versions—avoiding broad `MANAGE_EXTERNAL_STORAGE` permissions.

### 4. Security, Production Readiness & Scalability
- **Biometric-Gated Export**: `BiometricService` (`local_auth` with `biometricOnly: false`) requires fingerprint, face, or device PIN/password before `CsvExportService` runs.
- **CSV Formula Injection Protection**: `CsvSanitizer` neutralizes cells starting with `=`, `+`, `-`, `@`, `\t`, or `\r` before RFC 4180 CSV encoding.
- **Owner-Scoped Queries**: SQLite queries filter by `device_owner_uid`, preventing cross-account data leakage if multiple owners sign in on the same device.
- **Scalability & Infrastructure Readiness**: The repository/service layer can seamlessly sync unsynced SQLite rows to a backend (e.g., Firestore + Cloud Storage or REST API with WorkManager background sync) without changing any UI or BLoC contracts.

---

## CSV Export Format

Exports are saved to `Downloads/RemoteWardFeedback/Exports/remoteward_feedback_<timestamp>.csv` with the exact columns:

| Device Owner | User Details | Bug/Issue | User Device | Description and Media Links |
| --- | --- | --- | --- | --- |

---

## Firebase Setup

Configured with Firebase project **`remoteward-fb-2026`** (`inderjeet20057@gmail.com`):
- `lib/firebase_options.dart` and `android/app/google-services.json` are pre-configured for `com.remoteward.remoteward_feedback`.
- Google Sign-In is enabled in Firebase Authentication with the Android debug SHA-1 fingerprint registered.

---

## Challenges & Future Improvements

- **Challenges**: Handling Android Scoped Storage cleanly across API levels without `MANAGE_EXTERNAL_STORAGE` required writing a native Kotlin `MediaStore.Downloads` channel with `IS_PENDING` lifecycle management, and `local_auth` required migrating `MainActivity` to `FlutterFragmentActivity`.
- **Future Improvements**:
  - Background offline-to-cloud sync queue (`WorkManager` + Firestore/S3 signed URLs).
  - SQLCipher (`sqflite_sqlcipher`) for at-rest database encryption.
  - Automated screenshot annotation / redaction tool on the Media Collection screen.
