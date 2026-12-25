# FixMyCity — UI Demo

This branch contains a front-end-only demo of the FixMyCity Flutter application.
It uses local sample data from `test_data/` and in-memory demo repositories; it does not connect to an API or database.

## Run

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Demo behavior

- Any credentials that pass the existing form validation open the demo portals.
- The demo login exposes the Citizen, Organization Manager, and System Admin portals.
- Reports, notifications, organization settings, and report actions use local sample data.
- Changes made during a session are in memory and reset when the app restarts.
- Image selection and location selection remain device-side UI interactions; submitting a report only adds it to the local in-memory list.
