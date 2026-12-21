# Sita Travels — Flutter Android & Web

Branded Flutter companion for [Sita Travels](https://sitatravels.com/).

This is a **new** application for a new Google Play Console account, not an update to the removed Sita Go listing. Proposed Android application ID: `com.sitatravels.mobile`. Confirm it is available before your first Play submission. Your previous `com.sitago` package was not reused.

## Features

- Flutter home screen, popular routes and on-device saved route shortcuts
- Live bus booking, tour packages, customer login, contact and privacy links
- Android first-party WebView with loading, retry and back navigation
- Flutter Web opens bookings via the live website, preserving its checkout backend
- GitHub Actions debug Android APK and production Web build
- Separate signed Android App Bundle workflow, requiring your own upload-key secrets

## Local setup

Install Flutter stable, Android Studio, JDK, Python 3 and Pillow:

```bash
python3 -m pip install Pillow
python3 tools/bootstrap.py
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
flutter run
```

The bootstrap generates `android/` and `web/` using the installed Flutter SDK, applies Android package ID `com.sitatravels.mobile`, targets Android API 36, adds Internet permission and branded icons. Commit generated platform directories after a successful local build if you wish to keep them tracked.

## Automated builds

Pushes to `main` trigger [Flutter CI](.github/workflows/ci.yml), which analyzes and tests the project and produces an Android debug APK and Web build as downloadable artifacts.

For Google Play, generate a **new** upload keystore locally, then configure four GitHub Actions repository secrets:
`ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS`.
Use the [Signed Android App Bundle workflow](.github/workflows/release.yml) and download its signed `.aab` artifact. Never post upload keys or passwords in chat or commit them into Git.

## Important checks

Bookings, login/OTP, external payment redirects, ticket PDFs, and first-party website routes still require physical-device testing. Google Play requires a real store listing, privacy/Data Safety disclosures, signing, testing and approval. A new personal developer account may require 12 closed testers continuously opted in for 14 days before production access. See [Play Store checklist](store/play-store.md).

This repository was prepared from source but has not yet been approved or published to Google Play.
