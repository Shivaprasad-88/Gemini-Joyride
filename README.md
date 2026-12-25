# Gemini-Joyride

An unofficial Gemini Live adaptation of the Joyride Android assistant.

## Get the Android project

This repository pins the original Joyride source revision that matches the project archive and stores the complete Gemini migration patch in base64-compressed parts.

**Windows (PowerShell):**
```powershell
git clone https://github.com/Shivaprasad-88/Gemini-Joyride.git
cd Gemini-Joyride
.\apply-gemini-migration.ps1
```

**macOS / Linux:**
```bash
git clone https://github.com/Shivaprasad-88/Gemini-Joyride.git
cd Gemini-Joyride
chmod +x apply-gemini-migration.sh
./apply-gemini-migration.sh
```

The script initializes the pinned upstream submodule, copies the original project into the repository root, reconstructs and verifies the migration patch, and applies it. Open the repository root in Android Studio afterward.

## Gemini edition

- Replaces the previous ChatGPT / private Skydive authentication and session transport with Google Gemini Live (`gemini-live-1`).
- Adds encrypted Gemini API-key storage backed by Android Keystore.
- Sends screen frames and optional microphone audio to Gemini Live and plays the model's audio responses locally.
- Declares explicit tool calls for supported local device actions, including taps, swipes, scrolling, ordinary text entry, and navigation keys.
- Updates onboarding, app metadata, and setup/privacy documentation.

The migration uses Gemini Live's real-time WebSocket protocol. Consult Google's current Live API reference for model availability, protocol updates, quotas, and charges.

## Privacy and safety

During an active session, screen images are sent to Google; microphone audio is sent while microphone sharing is enabled. The API key is stored encrypted on-device but is used by the app to authenticate directly to Google. Do not dictate passwords, one-time codes, payment details, or other secrets. Review device actions and stop the session when finished.

## Upstream and license

The original Joyride project is by [fun.inc](https://fun.inc/) and is licensed under MIT. This adaptation is independent and is not affiliated with Google.
