# Gemini-Joyride

A Gemini Live adaptation of the Joyride Android app.

## Materialize the Android project

This repository pins the original Joyride source revision that matches the uploaded archive and includes the complete Gemini migration patch. On Windows, run:

```powershell
.\apply-gemini-migration.ps1
```

The script checks out the pinned upstream submodule, copies the original Android project into this repository, then applies the Gemini migration. Open the repository root in Android Studio after the script completes.

On macOS/Linux, initialize the submodule, copy its contents (excluding the submodule's internal `.git` directory) into this repository root, decompress `Gemini-Joyride.patch.gz`, then run `git apply Gemini-Joyride.patch`.

## What the Gemini edition changes

- Replaces ChatGPT/Skydive authentication and session signalling with Google Gemini Live (`gemini-live-1`).
- Adds encrypted Gemini API-key storage using Android Keystore.
- Streams screen images and optional microphone audio to Gemini Live, and plays model audio on the device.
- Adds local function calls for taps, swipes, scrolling, safe text entry, and navigation keys.
- Updates onboarding, app metadata, and privacy/setup documentation.

## Important

The app sends screen images and, while unmuted, microphone audio to Google's Gemini Live API during an active session. The Gemini API key is stored encrypted on-device but is still used by the app to authenticate directly to Google. Keep the device and key private. Do not dictate passwords, verification codes, payment details, or other secrets. Review actions on screen and tap **Stop** to end a session.

The Live API model and account availability, quotas, and charges are controlled by Google and can change. Check Google's current Gemini Live API documentation before use.

## Upstream and license

The original Joyride project is by [fun.inc](https://fun.inc/) and is licensed under MIT. This Gemini adaptation is independent and is not affiliated with Google.
