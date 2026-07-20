# Installation Guide

## Prerequisites

- Flutter stable installed
- Web support enabled in Flutter
- Chrome or another supported Flutter web browser target

## Setup

1. Open the project folder.
2. Run `flutter pub get`.
3. Run `flutter run -d chrome`.

## Production Build

1. Run `flutter build web`.
2. Deploy the generated `build/web` output.

## Optional Hardening

- Add environment-specific API configuration
- Add HTTPS hosting for microphone and geolocation permissions
- Replace placeholder voice verification with a real speaker model
