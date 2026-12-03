# Emergency Preparedness App (MVP)

Mobile-first Flutter app that turns a short, tap-only questionnaire into a personalised
emergency preparedness checklist, based on `Emergency Preparedness App MVP PRD.pdf`.

## Stack

- Flutter + Riverpod (state management)
- Hive (offline storage, plain JSON maps — no codegen)
- Firebase Cloud Messaging (remote push) + flutter_local_notifications (offline weekly reminder)
- Configurable JSON rules engine (`assets/rules/gb.json`) — no hard-coded checklist logic

## Structure

```
lib/
  core/          models, local storage, notifications, theme
  rules/         rule/condition model, rules engine, rules repository
  features/
    onboarding/  one-question-per-screen questionnaire
    checklist/   generated, persisted, progress-tracked checklist
    settings/    reminder toggle, redo questionnaire
  main.dart
assets/rules/    JSON rule sets, keyed by country code, for multi-country expansion
test/            rules engine + onboarding controller unit tests
```

## Getting started

Flutter/Dart were not available in the environment that generated this scaffold, so the
platform projects (`android/`, `ios/`) have not been generated yet.

```sh
cd emergency_prep_app
flutter create . --platforms=ios,android --org com.stepchange
flutter pub get
flutter test
flutter run
```

### Push notifications (optional for MVP)

The app runs and schedules its offline weekly reminder without any Firebase setup. To enable
remote push notifications, run `flutterfire configure` to generate `firebase_options.dart`,
`android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist` (all gitignored),
then call `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` in `main.dart`.

## Rules engine

Checklist items live in `assets/rules/<country>.json`. Each rule has an `id`, `category`,
`title`, `description` (supports `{{householdSize}}` / `{{waterLitres}}` placeholders), `source`,
and an optional `when` block of `all`/`any` conditions evaluated against the user's profile
(e.g. pet ownership, infants, medical needs, disaster concerns). Add a new country by adding
`assets/rules/<code>.json` and registering it in `pubspec.yaml` assets (already globbed via
`assets/rules/`).

## Out of scope (per PRD)

Real-time emergency alerts, weather integrations, AI chat assistant, community reporting,
family location tracking, digital document storage. See PRD "Future Roadmap" for V2+.
