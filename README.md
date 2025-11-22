# PartTimePal

A Flutter-based mobile application connecting students with part-time job opportunities and service providers with talented individuals. The app facilitates job postings, talent profiles, real-time chat, and activity tracking.

## 🚀 Features

- **Authentication**: Secure email/password authentication with Firebase
- **Job Management**: Post and browse part-time job opportunities
- **Talent Profiles**: Create and discover talent profiles for service providers
- **Activity Center**: Centralized hub for tracking applications, hirers, applicants, and hires
- **Real-time Chat**: Messaging between job providers and applicants
- **Location Services**: GPS-based location tracking and Google Maps integration
- **Push Notifications**: FCM-based notifications for job applications, hires, and messages
- **Profile Management**: User profile customization and management

## 📋 Prerequisites

- Flutter SDK 3.10.0 or higher
- Dart SDK 3.10.0 or higher
- Node.js 18.x or higher (for backend)
- Firebase project with:
  - Authentication enabled
  - Cloud Firestore enabled
  - Firebase Cloud Messaging (FCM) enabled
  - Firebase Storage enabled
- Google Maps API key
- Android Studio / Xcode (for mobile development)

## 🛠️ Setup Instructions

### 1. Clone the Repository

```bash
git clone <repository-url>
cd part_time_pal_2
```

### 2. Install Flutter Dependencies

```bash
flutter pub get
```

### 3. Configure Secrets

⚠️ **IMPORTANT**: Before running the app, you need to configure your secrets. All sensitive files have been moved to the `secrets/` folder and should not be committed to version control.

#### For Android:

1. Copy Firebase configuration:
   ```bash
   cp secrets/android/google-services.json android/app/google-services.json
   ```

2. Update AndroidManifest.xml with your Google Maps API key:
   - Open `android/app/src/main/AndroidManifest.xml`
   - Replace `YOUR_GOOGLE_MAPS_API_KEY` with your actual Google Maps API key
   - Or copy from `secrets/android/AndroidManifest.xml` and merge the API key section

3. Create local.properties:
   ```bash
   cp secrets/android/local.properties.example android/local.properties
   ```
   Then edit `android/local.properties` with your local paths:
   ```properties
   sdk.dir=C:\\Users\\YourUsername\\AppData\\Local\\Android\\sdk
   flutter.sdk=C:\\path\\to\\flutter
   ```

#### For Flutter:

1. Copy Firebase options:
   ```bash
   cp secrets/flutter/firebase_options.dart lib/firebase_options.dart
   ```

   Or regenerate using FlutterFire CLI:
   ```bash
   flutterfire configure
   ```

#### For Backend:

1. Copy service account key:
   ```bash
   cp secrets/backend/serviceAccountKey.json backend/serviceAccountKey.json
   ```

   Or use environment variables (recommended for production):
   - Create `backend/.env` file
   - See `backend/README.md` for detailed instructions

### 4. Generate Code

Run code generation for dependency injection and JSON serialization:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 5. Run the Application

```bash
# For Android
flutter run

# For iOS
flutter run -d ios

# For a specific device
flutter devices
flutter run -d <device-id>
```

## 📁 Project Structure

```
part_time_pal_2/
├── lib/
│   ├── config/           # App configuration, DI, routing
│   ├── core/             # Core utilities and error handling
│   ├── features/         # Feature modules (Clean Architecture)
│   │   ├── auth/         # Authentication
│   │   ├── jobs/         # Job management
│   │   ├── talent/       # Talent profiles
│   │   ├── activity/     # Activity center
│   │   ├── chat/         # Real-time messaging
│   │   ├── location/     # Location services
│   │   ├── notifications/# Push notifications
│   │   └── profile/      # User profile
│   └── main.dart         # App entry point
├── backend/              # Node.js notification server
│   ├── src/
│   │   ├── config/       # Firebase configuration
│   │   ├── controllers/  # Request handlers
│   │   ├── services/     # Business logic
│   │   └── routes/       # API routes
│   └── server.js         # Server entry point
├── android/              # Android-specific files
├── ios/                  # iOS-specific files
├── secrets/              # Sensitive configuration files (NOT in git)
└── test/                 # Unit and widget tests
```

## 🏗️ Architecture

The project follows **Clean Architecture** principles with feature-first organization:

- **Domain Layer**: Business logic, entities, and repository interfaces
- **Data Layer**: External data sources (Firebase), models, and repository implementations
- **Presentation Layer**: UI components, BLoC state management, and pages

### State Management

- **BLoC Pattern**: Used for all state management
- **Dependency Injection**: `get_it` + `injectable` for DI

### Key Technologies

- **Flutter**: Cross-platform mobile framework
- **Firebase**: Backend services (Auth, Firestore, Storage, FCM)
- **BLoC**: State management
- **GoRouter**: Navigation
- **Node.js/Express**: Backend notification server

## 🔐 Security

### Secrets Management

All sensitive files are stored in the `secrets/` folder and are excluded from version control via `.gitignore`. Never commit:

- Firebase service account keys
- API keys
- `google-services.json`
- `firebase_options.dart` (with real keys)
- `local.properties`

### Environment Variables

For production deployments, use environment variables instead of files:

- Backend: Set `FIREBASE_SERVICE_ACCOUNT` environment variable
- See `backend/README.md` and `backend/DEPLOYMENT.md` for details

## 🧪 Testing

Run tests with:

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/features/auth/presentation/bloc/auth_bloc_test.dart
```

## 📱 Backend Server

The backend notification server handles FCM push notifications. See `backend/README.md` for:

- Setup instructions
- API documentation
- Deployment guide (Render, etc.)

## 🚢 Deployment

### Android

1. Build release APK:
   ```bash
   flutter build apk --release
   ```

2. Build app bundle:
   ```bash
   flutter build appbundle --release
   ```

### iOS

1. Build for iOS:
   ```bash
   flutter build ios --release
   ```

### Backend

See `backend/DEPLOYMENT.md` for deployment instructions to Render or other platforms.

## 📚 Documentation

- [Architecture Rules](rules.md)
- [Backend README](backend/README.md)
- [Backend Deployment Guide](backend/DEPLOYMENT.md)
- [Firestore Setup](FIRESTORE_SETUP.md)
- [Firestore Security Rules](FIRESTORE_SECURITY_RULES.md)
- [Testing and Deployment Guide](TESTING_AND_DEPLOYMENT_GUIDE.md)
- [Secrets Setup](secrets/README.md)

## 🤝 Contributing

1. Follow the architecture rules in `rules.md`
2. Use feature-first Clean Architecture
3. Write tests for new features
4. Follow commit message conventions:
   - `feat(feature): description`
   - `fix(feature): description`
   - `refactor(feature): description`

## 📝 License

[Add your license here]

## 👥 Authors

[Add author information here]

## 🙏 Acknowledgments

[Add acknowledgments if any]

---

**Note**: Remember to configure all secrets before running the application. See `secrets/README.md` for detailed setup instructions.
