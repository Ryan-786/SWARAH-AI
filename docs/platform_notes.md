# Platform Notes

## Why This Is a Web Adaptation

The original product concept is mobile-native. This project is intentionally adapted to Flutter Web because the requested deliverable is a web application.

## Browser Limitations

- Web apps cannot guarantee background microphone monitoring the way Android foreground services can.
- Web apps cannot silently place calls or send SMS.
- Browser permission behavior varies across devices and hosting contexts.
- Power-button triggers and real shake detection are not reliable browser features.

## Current Strategy

- Prepare emergency actions immediately instead of silently executing them
- Use browser geolocation and Google Maps links for live location sharing
- Provide simulated dashboard triggers for behaviors that are mobile-only
- Keep architecture ready for a future mobile companion build

## Recommended Future Expansion

- Build a native Android companion using the same domain logic
- Share repositories and models across Flutter mobile and web targets
- Add a real audio pipeline for speaker verification
