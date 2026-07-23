
# Swarah AI

Swarah AI is a premium Flutter Web women safety application with a polished glassmorphism interface, voice-first safety workflows, emergency dispatch preparation, live location support, timers, fake calls, safety history, and a lightweight local AI guidance assistant.

## What This Build Includes

- Premium Flutter Web UI with gradient lighting, rounded glass panels, and responsive layouts
- Onboarding, login, permissions, voice registration, voice verification, dashboard, contacts, history, assistant, settings, profile, about, and privacy screens
- Riverpod-driven state management
- Clean separation across `core`, `features`, `services`, `models`, `repository`, `widgets`, `screens`, and `utils`
- Local persistence with Hive for app state, contacts, emergency history, and voice profile placeholders
- Speech recognition service wiring for keyword listening
- Emergency dispatch planning with prepared call, SMS, and Google Maps actions
- No-response AI call escalation through a local Twilio-ready backend
- Voice biometrics placeholder architecture using deterministic embeddings and cosine similarity
- Safety timer and fake call flows

## Web Adaptation Notes

This project is intentionally built as a web application. Because browsers do not offer the same capabilities as native Android services, some mobile-first emergency behaviors are adapted into web-safe fallbacks:

- Calls and SMS are prepared as `tel:` and `sms:` actions instead of silently executed
- AI call escalation can place real outbound calls when the included backend is configured with Twilio credentials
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
3. Start the call backend with `node backend/server.js`.
4. Start the app with `flutter run -d chrome --dart-define=SWARAH_API_BASE_URL=http://127.0.0.1:8787`.

## Emergency SMS And AI Call Backend

The backend keeps private Twilio credentials out of the browser. Copy `backend/.env.example` to `backend/.env`, add your Twilio values, and set `TWILIO_DRY_RUN=false` when you are ready to send real SMS messages and place real calls.

Required values:

- `TWILIO_ACCOUNT_SID`
- `TWILIO_AUTH_TOKEN`
- `TWILIO_FROM_NUMBER`
- Optional: `TWILIO_MESSAGING_SERVICE_SID`

The local health check is available at `http://127.0.0.1:8787/health`.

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


