# Sita Travels — Flutter

Flutter Android and web app for [Sita Travels](https://sitatravels.com/).

- Android package ID: `com.sitatravels.mobile` (proposed for a **new** Play listing; verify availability before your first release).
- Android runs native Flutter navigation with first-party web booking; Flutter Web opens the booking site in a new browser tab.
- The live website remains the source of truth for fares, bookings, accounts, and payments.
- CI builds a web release and Android debug APK; release signing and publishing require the owner's credentials.

## Setup

Install Flutter stable, Android Studio, Python 3 and Java. From the repository root:

```bash
python3 tools/bootstrap.py
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
flutter run
```

Build a release bundle **after** setting up Android upload-key signing and confirming your Play package ID:

```bash
flutter build appbundle --release
```

Review [the release checklist](store/play-store.md) before publishing. Never commit signing keys, passwords, or production API secrets.

This repository is the new Flutter project; the previous React Native `sitago` repository has not been modified.
