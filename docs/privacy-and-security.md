# Privacy and security

OCR Scanner is built so your documents never leave your device.

## What the app does not do

- No account and no sign-in.
- No analytics, crash reporting, ads or tracking SDKs.
- No Google Play Services, Firebase or ML Kit. Recognition is Tesseract running inside the app.
- No server of ours. There is nothing to upload to.

## The only network access

The app connects to the internet in one situation: **when you download a language model**. It
then fetches the model file from Tesseract's official repository on GitHub
(`raw.githubusercontent.com/tesseract-ocr/…`), pinned to a fixed commit, and checks its SHA-1
checksum before using it. No information about you or your documents is sent.

Everything else (scanning, recognition, editing, search, history) works in airplane mode.

## What is stored, and where

All data lives in the app's private storage, which other apps can't read:

| Data | Stored as |
|---|---|
| Page images and thumbnails | JPEG files, one folder per document |
| Recognised text, word boxes, titles, dates | A local SQLite database |
| Downloaded language models | `.traineddata` files |
| Settings (theme, app language, OCR languages) | The platform's preferences store |

## Deleting your data

- **One document:** swipe it away on the home screen, or use **⋮ → Delete** on its page. Its
  images are removed from storage as soon as the undo window closes.
- **A language model:** tap the bin icon in Languages.
- **Everything:** clear the app's storage in your phone's settings, or uninstall the app.

## Permissions

| Permission | Why |
|---|---|
| Camera | Scanning pages. Only asked when you tap **Scan**. |
| Photos | Android asks for none: the system picker hands over only the photos you choose. iOS asks for photo-library access to import images. |
| Internet | Downloading language models when you ask. |

## Reporting a security issue

Please don't open a public issue. See [SECURITY.md](../SECURITY.md) for how to report it privately.
