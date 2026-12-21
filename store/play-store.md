# Sita Travels — Google Play release checklist

This repository targets a NEW app listing in a NEW Play Console account.
Proposed application ID: com.sitatravels.mobile (verify availability first).

Google's documentation says an app deleted with lifetime installs cannot have
its package name reused. Do not use the old com.sitago package by default.
If removal was an account policy enforcement, verify eligibility with Google:
a new account does not automatically undo a suspension.

For a new personal developer account, check whether Google requires at least
12 continuously opted-in closed testers for 14 days.

Before uploading:
1. Confirm rights to sitatravels.com, privacy policy and app assets.
2. Run Flutter analysis, tests, debug APK and Web build in GitHub Actions.
3. Test login/OTP, bookings, checkout, external payment redirects and PDF tickets.
4. Confirm package ID, API level and app signing in the new Play Console account.
5. Configure a new Android upload signing key. Never commit passwords or .jks files.
6. Prepare 512x512 icon, 1024x500 feature graphic, real screenshots, app listing,
   content rating, Data Safety and account deletion disclosures where applicable.
7. Build a signed release AAB, use internal/closed testing, resolve issues,
   and submit to production when Play requirements are met.

No signed release or Google Play submission has been completed automatically.
