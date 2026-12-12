# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project
uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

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
