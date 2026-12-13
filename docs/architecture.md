# Architecture

OCR Scanner is a Flutter app with two local Dart packages that do the heavy lifting. This page
explains how the pieces fit and why they're split the way they are.

```mermaid
flowchart LR
  UI[Flutter UI<br/>screens and widgets] --> P[Riverpod providers]
  P --> R[Repositories<br/>documents, languages, settings]
  P --> K[ocr_kit<br/>OcrEngine, preprocessing]
  R --> DB[(drift / SQLite)]
  R --> FS[(App storage<br/>images, models)]
  K --> T[tesseract_ffi<br/>Dart FFI]
  K --> CV[OpenCV<br/>dartcv4]
  T --> TE[Tesseract 5.5 + Leptonica<br/>built from source]
```

## Repository layout

```
ocr-scanner/
├── lib/
│   ├── app/                 # app shell: theme, router, icons, design tokens, bootstrap
│   ├── core/                # shared: database, storage paths, errors, l10n, widgets
│   └── features/
│       ├── scanner/         # camera, live edge detection, import, scan session
│       ├── editor/          # crop, rotate, filters, page strip
│       ├── ocr/             # recognition flow and progress
│       ├── library/         # history, search, date filter, document page
│       ├── languages/       # model catalogue, downloads, installed models
│       └── settings/        # theme, app language, about
├── packages/
│   ├── tesseract_ffi/       # FFI binding + build hook that compiles Tesseract and Leptonica
│   └── ocr_kit/             # pure-Dart OCR layer: engine interface, preprocessing, metrics
├── assets/                  # languages.json, bundled eng/osd models, fonts, brand images
├── tools/gen_languages/     # regenerates assets/languages.json from pinned tessdata commits
├── test/  integration_test/
└── docs/
```

Each feature uses the same layers:

| Layer | Holds | Rules |
|---|---|---|
| `domain/` | Immutable models and pure functions (`DateFilter`, `RecognisedDocument`) | No Flutter, no I/O |
| `data/` | Repositories and services (`DocumentRepository`, `ImageRecognizer`) | Talks to the database, files and native code |
| `presentation/` | Screens, widgets and Riverpod notifiers | Widgets never call repositories or native code directly; they go through a provider |

## The OCR stack

### `tesseract_ffi`

No Tesseract package on pub.dev met the project's needs: the same engine on every platform, word
boxes and confidence, orientation detection, and no binaries downloaded from third parties. So the
app has its own binding:

- A **Dart build hook** (`hook/build.dart`) runs CMake, which downloads the Tesseract 5.5 and
  Leptonica sources (pinned by SHA-256) and compiles them for the target platform. Leptonica is
  built without image codecs, because the app passes raw pixels, which keeps the build and
  licence list small.
- A small C++ shim (`src/shim`) wraps Tesseract's API, and the Dart bindings load it as a native
  asset. It covers initialisation, page segmentation, recognition with a progress and cancel
  monitor, text, TSV and hOCR output, word boxes with confidence, and orientation and script
  detection.

### `ocr_kit`

A pure-Dart package (no Flutter) on top of the binding, so the same code can also run in
command-line tools.

- **`OcrEngine`** is the interface the app uses. `TesseractEngine` implements it, and another
  engine could be added without touching the UI.
- **A long-lived worker isolate** owns the Tesseract handle, so loaded models stay in memory
  between pages. Progress and cancellation go through a small block of shared native memory, so
  no native callback ever crosses isolates.
- **Preprocessing** with OpenCV: deskew, denoise, binarise and upscale before recognition.
- **Imaging**: document edge detection, perspective warp and the page filters.
- **Metrics**: character and word error rates (CER/WER) for measuring accuracy.

## Threading

| Work | Runs on |
|---|---|
| Tesseract recognition | One long-lived worker isolate |
| Live edge detection on camera frames | A dedicated isolate fed with throttled, downscaled frames; a new frame is dropped while the last one is still being processed |
| Image decode and encode, filters, thumbnails | `Isolate.run` per job |
| Model downloads | Main isolate with streamed HTTP, then a SHA-1 check of the file |

The UI isolate never does image or OCR work.

## State, navigation, errors

- **Riverpod 3** with code generation. Async state (downloads, OCR progress, database streams)
  maps naturally onto providers, and tests swap in fakes with provider overrides.
- **go_router** for navigation, including the share intent and `/document/:id` pages.
- **Errors** are a sealed `AppFailure` hierarchy (`ModelMissingFailure`, `NetworkFailure`,
  `ChecksumFailure`, `DiskFullFailure`, `CameraPermissionFailure`, …). Each maps to a localised
  message that tells the user what to do next.

## Storage

```
<app support directory>/
├── tessdata/
│   ├── eng.traineddata, osd.traineddata     (copied from assets on first run)
│   └── fast/ | standard/ | best/<lang>.traineddata
├── documents/<documentId>/page_<id>.jpg, thumb_<id>.jpg
└── ocr_scanner.sqlite
```

- **drift** over SQLite, with two tables: `documents` (title, created and updated time) and
  `pages` (image paths, text, word boxes as JSON, languages, mean confidence, word count).
  Deleting a document cascades to its pages.
- Paths are stored relative to the documents folder, so the data survives the app's storage path
  changing between installs and OS updates.
- Image files get a fresh name whenever they're rewritten, because Flutter caches images by path.
- A cleanup at startup removes image folders that no longer belong to a document.
- Models are loaded with relative names such as `fast/eng+best/ben`, so different qualities can
  be mixed in one recognition.

## Quality gates

Every change must pass, locally and in CI:

- `dart format` with page width 100
- `flutter analyze` with `very_good_analysis` and zero issues
- unit and widget tests, plus integration tests on a device or emulator
- generated code (Riverpod, drift, l10n) up to date
- native builds of the packages on Linux, macOS and Windows, and an Android build
