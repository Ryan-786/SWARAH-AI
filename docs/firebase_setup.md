# Firebase Setup

This web build does not hard-wire Firebase so it can remain portable in restricted environments, but the project is structured so Firebase can be added cleanly.

## Suggested Firebase Services

- Authentication
- Firestore or Realtime Database
- Cloud Storage
- Analytics
- Crashlytics
- Hosting

## Web Setup Flow

1. Create a Firebase project.
2. Register a web app in Firebase.
3. Enable the authentication providers you want, such as Google.
4. Add Firebase configuration to the Flutter app using the official FlutterFire workflow.
5. Replace the local login placeholder flow with real Firebase auth calls.
6. Optionally sync contacts and emergency history to Firestore for multi-device continuity.

## Suggested Integration Points

- `lib/screens/login_screen.dart`: replace demo sign-in actions
- `lib/repository/settings_repository.dart`: add remote profile sync if required
- `lib/features/history/history_controller.dart`: push emergency events to the backend
- `lib/services/emergency_service.dart`: add server-assisted notifications if you later support them
