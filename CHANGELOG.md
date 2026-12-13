# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project
uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.1.0] - 2026-12-14

### Added
- Project scaffold: feature-first architecture, Riverpod, go_router, Material 3 with dynamic colour,
  English and Bangla localisation, strict lints, CI.
- `tesseract_ffi`: our own FFI binding to Tesseract 5.5.5, built from source with Leptonica by
  a Dart build hook. Supports progress, cancellation, TSV/hOCR output and OSD.
- `ocr_kit`: a pure-Dart OCR layer with an `OcrEngine` interface, a Tesseract engine running in
  a background isolate, OpenCV preprocessing (deskew, denoise, binarise, upscale), document edge
  detection, perspective warp, filters, and CER/WER metrics.
- Quick OCR from an imported image: auto-rotate with OSD, language and layout choice, editable
  text, and word boxes that highlight low-confidence words.
- Language manager covering every tessdata language and script model in fast, standard and best
  quality. Shows the size before download, then gives progress, cancel, resumable retry,
  checksum verification and delete. Only `eng` and `osd` are bundled.
- `tools/gen_languages` regenerates `assets/languages.json` from pinned tessdata commits.
- Camera scanning on Android and iOS: live document outline, auto-capture when the page is
  steady, flash and torch, batch capture.
- Import from images (including HEIC on Android 9+, iOS and macOS) and PDFs. On Android, images
  and PDFs can also be shared to the app.
- Page editor: drag corners with a magnifier, detect edges again, perspective correction,
  rotation, filters (Original, Grayscale, Black & white, Enhanced) per page or for all pages,
  and adding, deleting and reordering pages.
- Design system: an Ink Blue palette with an amber accent, the Inter typeface (Noto Sans Bengali
  for Bangla) bundled with the app, and consistent shapes, spacing and component styles.
  Material You colours are now opt-in in Settings. iOS-style (Cupertino) icons throughout,
  including the back button.
- Local recognition history stored in SQLite (drift): page image, thumbnail, text and word boxes
  for each recognised page.
- Recognised-text page: every recognition is saved and opens on its own page. Shows confidence,
  word count and languages; the text can be edited (saved automatically), copied, renamed,
  recognised again with other languages, or deleted with undo.
- Home screen: quick actions for scanning and importing, search, and the recognition history.
  Swipe a card left or right to delete it (with undo); tap it to open the recognised text.
- App logo (a scan frame around a page of text), used as the launcher icon (adaptive and
  themed on Android, plus iOS, macOS and Windows) and on the splash screen in light and dark mode.
- History filter by date (today, last 7 days, last 30 days, this year or a custom range) next to
  the search box. While searching or filtering, the quick actions fold away and the list shows a
  result count. Untitled scans can be found by searching for "Scan".
- Android APKs (arm64-v8a, armeabi-v7a, x86_64) published on GitHub Releases for every version tag.
- README with screenshots, and user guides in `docs/`: getting started, languages, tips, privacy,
  architecture, development and troubleshooting.

### Fixed
- "Object is unsendable" error on every image when recognising text.
- Text inside a closed outline (a ring, box or table border) was skipped by Tesseract. Such
  frames are now removed from the OCR input; documents without frames are unaffected.

[Unreleased]: https://github.com/Dev-Miftah/ocr-scanner/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/Dev-Miftah/ocr-scanner/releases/tag/v0.1.0
