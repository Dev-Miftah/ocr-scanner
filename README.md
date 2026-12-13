<h1 align="center">
  <img src="assets/branding/icon.png" width="96" alt=""><br>
  OCR Scanner
</h1>

<p align="center">
  Scan documents and turn them into text on your phone, in 120+ languages, without sending a single page to the cloud.
</p>

<p align="center">
  <a href="https://github.com/Dev-Miftah/ocr-scanner/actions/workflows/ci.yml"><img src="https://github.com/Dev-Miftah/ocr-scanner/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="https://github.com/Dev-Miftah/ocr-scanner/releases/latest"><img src="https://img.shields.io/github/v/release/Dev-Miftah/ocr-scanner" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter" alt="Flutter 3.47">
  <img src="https://img.shields.io/badge/Tesseract-5.5-blue" alt="Tesseract 5.5">
  <img src="https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20desktop-lightgrey" alt="Android, iOS and desktop">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache--2.0-green" alt="Apache-2.0 licence"></a>
</p>

<p align="center">
  <img src="docs/images/hero.png" alt="OCR Scanner: adjusting the corners of a photographed page, the home screen with recognised documents, and a receipt with word boxes" width="900">
</p>

Most scanner apps upload your pages to a server to read the text, ask for an account, or lock
OCR behind a subscription. OCR Scanner does all of it on your device. Point the camera at a page
(or pick a photo or PDF), straighten it, and get editable, searchable text in seconds. It runs
[Tesseract 5](https://github.com/tesseract-ocr/tesseract), the open-source OCR engine, compiled
into the app, so it keeps working in airplane mode.

> Screenshots use demo documents made for this README ([credits](docs/CREDITS.md)).

## Features

- **Scan with the camera.** A live outline follows the page, and the app takes the picture by
  itself when the page holds still. Flash, torch and batch capture included (Android and iOS).
- **Import anything.** Photos (JPEG, PNG, HEIC), PDFs, or *Share → OCR Scanner* from another
  app on Android.
- **Straighten and clean up.** Drag the corners with a magnifier or let edge detection find
  them, then fix perspective, rotate, and pick a filter: Original, Grayscale, Black & white or
  Enhanced. Add, delete and reorder pages.
- **120+ languages and 37 scripts.** English is built in. Download any other language in fast,
  standard or best quality. Downloads show their size first, can be cancelled or resumed, and are
  checked against a checksum.
- **Smart recognition.** Sideways or upside-down pages are turned upright automatically, and the
  app suggests a language when it detects a script you haven't selected. Choose a layout mode
  for columns, single lines or sparse text.
- **See how sure it is.** Every result shows a confidence score. Turn on word boxes to see exactly
  what was read, with doubtful words highlighted in red.
- **Your history, searchable.** Every recognition is saved on the device. Search through titles
  and text, filter by date (today, last 7 days, last 30 days, this year, or any range), and swipe
  a card away to delete it, with undo.
- **Edit, copy, re-run.** Fix the text (it saves as you type), copy it, rename the document, or
  recognise it again with other languages.
- **Made to feel at home.** Light and dark themes, optional Material You colours, iOS-style
  icons, and a full Bangla translation of the interface.
- **Private by design.** No account, no ads, no analytics, no servers of ours. The only network
  request the app ever makes is a language download you start yourself.

<table>
  <tr>
    <td width="33%"><img src="docs/images/home.png" alt="Home screen with quick actions, search and the recognition history"></td>
    <td width="33%"><img src="docs/images/text-bangla.png" alt="Recognised Bangla text with confidence, word count and language"></td>
    <td width="33%"><img src="docs/images/word-boxes.png" alt="A receipt with a box drawn around every recognised word"></td>
  </tr>
  <tr>
    <td align="center">History on the home screen</td>
    <td align="center">Bangla text, recognised offline</td>
    <td align="center">Word boxes and confidence</td>
  </tr>
  <tr>
    <td width="33%"><img src="docs/images/crop.png" alt="Adjusting the four corners of a photographed page"></td>
    <td width="33%"><img src="docs/images/languages.png" alt="Language manager with Bangla installed and Amharic downloading"></td>
    <td width="33%"><img src="docs/images/search-results.png" alt="History filtered to the last 7 days, showing 4 results"></td>
  </tr>
  <tr>
    <td align="center">Edge detection and corner adjust</td>
    <td align="center">Download only the languages you need</td>
    <td align="center">Filter the history by date</td>
  </tr>
  <tr>
    <td width="33%"><img src="docs/images/dark-home.png" alt="Home screen in dark mode"></td>
    <td width="33%"><img src="docs/images/dark-text.png" alt="Recognised text page in dark mode"></td>
    <td width="33%"><img src="docs/images/bangla-ui.png" alt="The app interface in Bangla"></td>
  </tr>
  <tr>
    <td align="center">Dark mode</td>
    <td align="center">Editable text, copied in one tap</td>
    <td align="center">Interface in English and Bangla</td>
  </tr>
</table>

## Languages

OCR Scanner can read every language and script that Tesseract has a trained model for: 128
languages (from Afrikaans to Yoruba, including Arabic, Bangla, Chinese, Hindi, Japanese, Russian
and Urdu) and 37 script models such as Latin, Cyrillic, Devanagari and Bengali.

| Quality | Typical size | Best for |
|---|---|---|
| Fast | about 2 MB | Clear printed text; quickest and smallest. English ships with the app. |
| Standard | about 5 MB | A balance of speed and accuracy. |
| Best | about 10 MB | Small print, old books and difficult pages. |

You can keep different qualities side by side and mix languages on one page (for example
Bangla + English). See the [language guide](docs/languages.md).

## Download

1. On your Android phone, download
   **[ocr-scanner-arm64-v8a.apk](https://github.com/Dev-Miftah/ocr-scanner/releases/latest/download/ocr-scanner-arm64-v8a.apk)**
   from the [latest release](https://github.com/Dev-Miftah/ocr-scanner/releases/latest). It works
   on almost every phone from the last 8 years and needs Android 7.0 or newer.
2. Open the file. When Android asks, allow installing apps from your browser or file manager.
3. Open **OCR Scanner** and scan your first page.

Other builds on the release page: `armeabi-v7a` for older 32-bit phones and `x86_64` for
emulators and Chromebooks. `SHA256SUMS.txt` lets you check a download.

> The APKs are signed with a debug key, so a new version can't install over an old one.
> Uninstall the old version first; this deletes its history.

Prefer to build it yourself? See [Development](docs/development.md); the first build compiles
Tesseract, Leptonica and OpenCV from source, so give it a few minutes. iOS and desktop builds are
not packaged yet.

## Quick start

1. Tap **Scan** and hold the phone over a page (or tap **Images** or **PDF** to import a file).
2. Check the corners, rotate or apply a filter if you need to, then tap **Recognise text**.
3. Read, edit or copy the text. It's saved to your history, ready to search later.

The [getting started guide](docs/getting-started.md) walks through it with screenshots.

## Documentation

| | |
|---|---|
| **Using the app** | [Getting started](docs/getting-started.md) · [Languages](docs/languages.md) · [Tips for better results](docs/tips-for-better-results.md) · [Troubleshooting](docs/troubleshooting.md) |
| **About** | [Privacy and security](docs/privacy-and-security.md) · [Architecture](docs/architecture.md) · [Development](docs/development.md) · [Credits](docs/CREDITS.md) · [Third-party notices](THIRD_PARTY_NOTICES.md) · [Changelog](CHANGELOG.md) |

## How it's built

- **Flutter** app, feature-first clean architecture, **Riverpod** for state and **go_router**
  for navigation.
- **[`tesseract_ffi`](packages/tesseract_ffi)**: a Dart FFI binding to Tesseract 5.5, built
  from source with Leptonica by a Dart build hook. It supports progress, cancellation, word boxes
  and orientation detection, with no prebuilt binaries.
- **[`ocr_kit`](packages/ocr_kit)**: a pure-Dart OCR layer. A Tesseract engine runs on a
  background isolate, and OpenCV handles preprocessing (deskew, denoise, binarise), edge
  detection and perspective correction.
- **drift** (SQLite) stores the history; page images and thumbnails live in app storage.
- CI on every push: format, analyze, unit and widget tests, an Android build, and native package
  builds on Linux, macOS and Windows.

More in [architecture.md](docs/architecture.md).

## Roadmap

- A permanent signing key so new versions install as updates, then F-Droid
- Recognise every page of a multi-page scan into one document
- Export to PDF (including searchable PDF) and plain text, and share from the app
- Folders and tags for the history
- Desktop polish for macOS, Windows and Linux (import already works there; the camera is mobile-only)
- An accuracy benchmark per language

## FAQ

**Does it really work offline?** Yes. Recognition, editing, search and history all run on the
device. You only need a connection to download a new language, once.

**How accurate is it?** On clean, well-lit printed pages Tesseract gets nearly every word right,
and the confidence score on each result tells you how sure it was. Handwriting isn't supported;
Tesseract is built for printed text. The [tips](docs/tips-for-better-results.md) cover lighting,
layout modes and model quality.

**Where are my documents stored?** In the app's private storage on your device: a small SQLite
database for the text and a folder of page images. Uninstalling the app removes them. Nothing is
backed up to a server.

**Why is the app bigger than a typical scanner?** It carries a complete OCR engine, OpenCV and the
English model, so it doesn't need the internet or Google Play Services.

## Contributing

Bug reports, translations, OCR samples that come out badly, and pull requests are all welcome.
See [CONTRIBUTING.md](CONTRIBUTING.md) and the [Code of Conduct](CODE_OF_CONDUCT.md).

Please don't attach scans of personal documents (IDs, bank statements, medical letters) to
issues.

## License

[Apache-2.0](LICENSE) © 2026 Dev-Miftah. OCR by [Tesseract](https://github.com/tesseract-ocr/tesseract)
(Apache-2.0), with language models from the tessdata projects. Other components are listed in
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
