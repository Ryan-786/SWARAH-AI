# Zyora AI

Zyora AI is a premium Flutter Web women safety application with a polished glassmorphism interface, voice-first safety workflows, emergency dispatch preparation, live location support, timers, fake calls, safety history, and a lightweight local AI guidance assistant.

## What This Build Includes

- Premium Flutter Web UI with gradient lighting, rounded glass panels, and responsive layouts
- Onboarding, login, permissions, voice registration, voice verification, dashboard, contacts, history, assistant, settings, profile, about, and privacy screens
- Riverpod-driven state management
- Clean separation across `core`, `features`, `services`, `models`, `repository`, `widgets`, `screens`, and `utils`
- Local persistence with Hive for app state, contacts, emergency history, and voice profile placeholders
- Speech recognition service wiring for keyword listening
- Emergency dispatch planning with prepared call, SMS, and Google Maps actions
- Voice biometrics placeholder architecture using deterministic embeddings and cosine similarity
- Safety timer and fake call flows

## Web Adaptation Notes

This project is intentionally built as a web application. Because browsers do not offer the same capabilities as native Android services, some mobile-first emergency behaviors are adapted into web-safe fallbacks:

- Calls and SMS are prepared as `tel:` and `sms:` actions instead of silently executed
- Background monitoring is browser-limited and documented in the permissions flow
- Shake detection and power-button flows are represented as simulated triggers in the dashboard
- The speaker verification path is a placeholder architecture ready for a real TFLite model integration

## Tech Stack

- Flutter Web
- Riverpod
- GoRouter
- Hive
- Geolocator
- Speech to Text
- Flutter TTS
- Url Launcher
- Lottie

## Folder Structure

```text
lib/
  core/
  features/
  models/
  repository/
  screens/
  services/
  utils/
  widgets/
```

## Getting Started

1. Install Flutter stable with web support enabled.
2. From the project root, run `flutter pub get`.
3. Start the app with `flutter run -d chrome`.

If you want a production bundle:

1. Run `flutter build web`.
2. Deploy the generated `build/web` folder to your preferred hosting provider.

## Recommended Next Steps

- Replace the placeholder voice embedding flow with a production TFLite speaker verification pipeline
- Add real Firebase auth, hosting, analytics, and optional backend sync
- Integrate browser notifications and PWA install prompts
- Add robust form validation, automated tests, and CI

## Supporting Docs

- [Installation Guide](docs/installation_guide.md)
- [Firebase Setup](docs/firebase_setup.md)
- [Platform Notes](docs/platform_notes.md)
