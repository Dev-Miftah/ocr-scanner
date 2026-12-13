# OCR Scanner: Project Plan

Status: **draft, waiting for maintainer approval**
Last updated: 2026-12-13

This document covers the architecture, the dependency choices (with licence and reason), and the milestone plan for OCR Scanner: an offline, open-source, multi-language document scanner built with Flutter and Tesseract.

---

## 1. Environment (checked 2026-12-13)

| Item | Value |
|---|---|
| Flutter | 3.47.6 stable (2026-09-30) |
| Dart | 3.13.5 |
| Android | SDK 36 / platform android-37, build-tools 36.0.0, JDK 25 (Android Studio JBR), licences accepted |
| Android device | Emulator, Android 17 (API 37), arm64 |
| Xcode | 27.2, CocoaPods 1.17.0 |
| Host | macOS 27.2.1, Apple Silicon |
| Flutter feature flags | `enable-native-assets` is on (needed for build hooks, see §3) |
| `flutter doctor` | No issues |

**Limitation:** the dev machine is a Mac, so Android, macOS and iOS can be built and run locally. **Linux and Windows builds can only be checked in GitHub Actions.** Desktop-specific bugs on those two will be found through CI, not manual testing.

---

## 2. Findings that change the original brief

Rule 6 says to report these, so here they are, each with a proposed fix.

### 2.1 No usable Tesseract package on pub.dev → we write our own thin FFI binding

| Package | Latest | Verdict |
|---|---|---|
| `flutter_tesseract_ocr` | 0.4.32 | **Discontinued** on pub.dev. |
| `tesseract_ocr` | 0.6.0 | A different engine on each platform: Tesseract4Android (Android), the **Homebrew `tesseract` CLI** (macOS, so it cannot ship to end users), the system library (Linux), SwiftyTesseract (archived, Tesseract 4.0.1) on iOS, and **no Windows**. The API returns text only: no word boxes, no confidence, no OSD. |
| `flusseract` | 0.1.3 (2024-04) | Inactive, 50/160 pub points, no platform tags. |
| `flutter_ocr_native` | 0.3.8 | Uses ML Kit on Android, which breaks hard rule 1. |
| `emon_ocr_tesseract` | 0.3.0-preview | Preview release. Its build hook downloads prebuilt binaries from a third party. |
| `tesseract`, `tesseract_latest` | 2021–2022 | Abandoned. |

**Proposal:** a local pure-Dart package, `packages/tesseract_ffi`, that:

- Builds **Tesseract 5.5.5** (latest, 2026-11-26, Apache-2.0) and **Leptonica 1.87.0** (BSD-2-Clause) **from source** in a Dart build hook (`hook/build.dart`). The hook uses `native_toolchain_cmake`, which `opencv_dart` already uses in production. Source tarballs are pinned by SHA-256, and an environment variable can point the build at an already-downloaded source directory (for F-Droid offline builds and CI caching).
- Builds Leptonica **without image codecs**. We pass raw pixel buffers through `TessBaseAPISetImage`, so libpng, libjpeg, libtiff and the rest are not needed. That keeps the build small and the licence list short.
- Binds Tesseract's stable **C API** (`tesseract/capi.h`) with `ffigen`: init with config variables, page segmentation mode, set image and resolution, recognize with a monitor (progress and cancel), UTF-8 text, hOCR, TSV, a result iterator (word text, bounding box, confidence, language), and `DetectOrientationScript` for OSD.
- Uses the same engine and the same Dart code path on all 5 platforms, as the brief asks.
- Is pure Dart (no Flutter), so the benchmark CLI (`dart run`) can use it too.

This is the **biggest technical risk** in the project, so milestone 2 exists to prove it early. Fallback if the desktop CMake builds turn out to be unworkable: Tesseract4Android (Apache-2.0, last release 2025-06) on Android behind the same `OcrEngine` interface, and the FFI binding on desktop only. I'd only take that route with your approval.

### 2.2 Other package notes

| Item | Finding | Proposed action |
|---|---|---|
| `sqlite3_flutter_libs` | **End of life** (0.6.0+eol). `sqlite3` 3.x now bundles SQLite through a build hook. | Use `sqlite3` 3.x directly with `drift`. The default binaries are built by the maintainer in CI from upstream sources, checked by SHA-256, and include **FTS5**. A `source` hook mode compiles SQLite from source, which suits F-Droid. |
| `opencv_core` | Discontinued, merged back into `opencv_dart`. | Use `opencv_dart` 2.3.3, which **builds OpenCV from source** by default. Restrict modules to `core`, `imgproc` and `imgcodecs` to keep the APK small. |
| `google_fonts` | Downloads fonts from Google at runtime, which breaks the offline rule. | Not used. See §2.3. |
| `pdfrx` | MIT, very well maintained, all platforms. Bundles a **prebuilt PDFium** binary. PDFium itself is BSD-3/Apache-2.0, so the licence is fine. | Fine for GitHub releases. For an F-Droid build later, Android can use the system `PdfRenderer` behind a small `PdfRasterizer` interface. Not in v0.1.0 scope. |
| SQLite licence | SQLite is **public domain**, not an OSI licence. It is compatible with Apache-2.0 and used almost everywhere, including F-Droid. | I'll accept it and list it in `THIRD_PARTY_NOTICES.md`, unless you object. |
| OpenCV's bundled codecs | `imgcodecs` pulls in libjpeg-turbo, libpng, zlib and libwebp. | Audit at milestone 4, turn off unused codecs, and list each one in `THIRD_PARTY_NOTICES.md`. |
| `osd.traineddata` | OSD runs on Tesseract's **legacy** engine. | Build Tesseract **with** the legacy engine (the default). It adds about 1 MB per ABI. |

### 2.3 Fonts: needs your decision (see §9, decision D1)

Flutter's own text engine shapes text with HarfBuzz, so complex scripts and RTL render correctly **as long as a font for the script exists**. Android ships Noto fonts for practically every script, and macOS and Windows cover most of them. Minimal Linux installs often lack Indic and CJK fonts. Bundling the full Noto set (CJK alone is about 15–20 MB per weight) would roughly double the APK size, and downloading fonts at runtime is a second kind of network use that the hard rules don't allow.

**Recommendation:** bundle **Noto Sans Bengali** (needed anyway for the Bangla UI) and a few compact Noto fonts for scripts that Linux often lacks (Devanagari, Arabic, Hebrew, Thai, Tamil), about 1.5 MB in total. Rely on system fonts for CJK and everything else. The Linux build instructions will list the distro font packages to install (`fonts-noto-core`, `fonts-noto-cjk`). The searchable-PDF text layer needs no fonts at all (see §5.6).

---

## 3. Architecture

### 3.1 Repository layout

```
ocr_scanner/
├── lib/
│   ├── main.dart
│   ├── app/                    # MaterialApp, router, theme, l10n wiring
│   ├── core/                   # config (app name), errors, storage paths, isolate helpers,
│   │                           # result types, shared widgets, text utils (bidi, NFC)
│   ├── features/
│   │   ├── scanner/            # camera, live edge overlay, auto-capture, import, share intent
│   │   ├── editor/             # corner editing + magnifier, rotate/crop, filters, page order
│   │   ├── ocr/                # OCR run screen, result view, word-box overlay, settings
│   │   ├── languages/          # language catalogue, downloads, model quality, OSD suggestions
│   │   ├── library/            # documents, folders, tags, FTS5 search
│   │   ├── export/             # searchable PDF, TXT/MD, images, ZIP, share/clipboard
│   │   └── settings/           # theme, defaults, storage, about/licences
│   └── l10n/                   # app_en.arb, app_bn.arb
├── packages/
│   ├── tesseract_ffi/          # pure Dart: build hook + ffigen bindings + a minimal safe wrapper
│   └── ocr_kit/                # pure Dart: OcrEngine interface, TesseractOcrEngine,
│                               # preprocessing pipeline (dartcv4), CER/WER metrics
├── assets/
│   ├── languages.json          # generated language catalogue
│   ├── tessdata/               # eng.traineddata (fast) + osd.traineddata
│   └── fonts/
├── tools/
│   ├── gen_languages/          # Dart CLI: regenerate assets/languages.json
│   └── benchmark/              # Dart CLI: CER/WER per language and preprocessing setting
├── benchmark/<lang>/           # sample images + ground-truth .txt
├── test/  integration_test/
├── docs/                       # PLAN.md, ARCHITECTURE.md, RELEASING.md
└── .github/                    # CI, release, issue/PR templates, labels
```

Each feature folder uses the same layers: `data/` (repositories, DAOs, file I/O), `domain/` (immutable models, plain Dart services) and `presentation/` (screens, widgets, Riverpod providers). Small features may skip `domain/`.

Why `ocr_kit` is a separate pure-Dart package: the app **and** the `tools/benchmark` CLI must run exactly the same preprocessing and OCR code. If the benchmark used separate code, its numbers wouldn't describe the app.

### 3.2 The `OcrEngine` interface (in `ocr_kit`)

```dart
abstract interface class OcrEngine {
  String get id;                                   // 'tesseract'
  Future<void> prepare(OcrModelSet models);        // load languages; reused across pages
  Future<OcrPageResult> recognize(OcrImage image, OcrOptions options,
      {OcrProgress? onProgress, CancelToken? cancel});
  Future<OsdResult?> detectOrientationScript(OcrImage image);
  Future<void> dispose();
}
```

`OcrPageResult` carries the full text plus blocks, lines and words, each with a bounding box, confidence and language. The UI, export and search only see these types, so a PaddleOCR or TFLite engine could be added later without changing them.

### 3.3 Threading

| Work | Where it runs |
|---|---|
| Tesseract | **One long-lived worker isolate** that owns the `TessBaseAPI` handle, so loaded models stay in memory across pages. Requests and responses go over `SendPort`. Progress and cancel use a small native memory block shared with the main isolate: Tesseract's monitor callback reads the cancel flag and writes progress into it, so a native callback never has to cross isolates. |
| OpenCV (live edge detection) | A dedicated isolate fed with throttled camera frames (about 8 fps, Y plane only, downscaled). A new frame is dropped while the previous one is still being processed. |
| OpenCV (editing, preprocessing), PDF and ZIP export, thumbnails | `Isolate.run` per job. |
| Model downloads | The main isolate with streamed `http`. This is I/O-bound, and a chunked SHA-1 hash keeps the CPU use low. |

### 3.4 State, navigation, errors

- **Riverpod 3** with code generation (`riverpod_annotation` and `riverpod_generator`). It's well suited to async state such as downloads, OCR progress and the DB streams that drift emits, and it makes widget tests easy through provider overrides. I see no reason to choose something else.
- **go_router** for navigation, including deep links from the share intent.
- Errors use a sealed `AppFailure` hierarchy (`ModelMissing`, `DiskFull`, `CameraPermissionDenied`, `NetworkFailure`, `ChecksumMismatch`, `UnsupportedFormat`, `OcrCancelled`, …). Each one maps to a localised message and, where it makes sense, an action button (Download language, Open settings, Free space).

### 3.5 Storage

```
<app support dir>/
├── tessdata/
│   ├── osd.traineddata, eng.traineddata   (copied from assets on first run)
│   ├── fast/<lang>.traineddata
│   ├── standard/<lang>.traineddata
│   └── best/<lang>.traineddata
├── documents/<docId>/pages/<pageId>/{original.jpg, processed.png, thumb.jpg, ocr.json}
└── ocr_scanner.sqlite
```

Model quality is chosen **per language**, and models are loaded with datapath-relative names such as `fast/eng+best/ben`. Tesseract already resolves subpaths this way (that's how `script/Latin` works). An early check in milestone 3 confirms it. If it doesn't work, each run uses a single quality tier instead.

**Database (drift):** `folders`, `documents` (title, folder, timestamps, languages), `pages` (doc, index, paths, OCR text, mean confidence, settings JSON), `tags`, `document_tags`, and an FTS5 table `page_fts` indexing page text and document title. `page_fts` is an external-content table over `pages`, kept in sync by triggers.

**FTS5 tokenizer:** `trigram`. The default `unicode61` tokenizer treats a CJK or Thai run (scripts without spaces) as one token, so searching for part of it fails. `trigram` does substring matching in every script and supports `highlight()` and `snippet()`. The costs are a larger index and a 3-character minimum query, so 1–2 character queries (common in CJK) fall back to `LIKE`. All text is **NFC-normalised** (`unorm_dart`) before it's indexed or queried, so differently encoded Bengali or Devanagari matches.

---

## 4. Dependencies (versions checked on pub.dev on 2026-12-13)

All are OSI-approved and compatible with Apache-2.0 (SQLite is public domain, see §2.2). None needs Google Play Services or Firebase, and none sends analytics.

### Runtime

| Package | Version | Licence | Why |
|---|---|---|---|
| `flutter_riverpod`, `riverpod_annotation` | 3.5.0 / 4.0.8 | MIT | State management |
| `go_router` | 18.2.0 | BSD-3 | Navigation, share-intent deep links |
| `opencv_dart` (wraps `dartcv4`) | 2.3.3 | Apache-2.0 | Edge detection, perspective warp, deskew, denoise, threshold. Builds OpenCV from source, all 5 platforms. `ocr_kit` uses `dartcv4` directly so it stays pure Dart. |
| `camera` | 0.12.2 | BSD-3 | Live preview and image stream (CameraX on Android, no GMS) |
| `image_picker` | 1.2.4 | Apache-2.0 / BSD-3 | Gallery import through the system photo picker |
| `file_picker` | 13.6.1 | MIT | File and PDF import on every platform, save dialogs on desktop |
| `receive_sharing_intent` | 1.9.0 (2026-06) | Apache-2.0 | Android/iOS share-to-app. The alternative `share_handler` has had no release since 2025-07. |
| `pdfrx` | 3.7.0 | MIT (PDFium BSD-3/Apache-2.0) | Render imported PDF pages for OCR |
| `pdf` | 3.13.1 | Apache-2.0 | Build searchable PDFs |
| `drift`, `drift_flutter` | 2.36.0 / 0.3.1 | MIT | Typed SQLite, migrations, streams |
| `sqlite3` | 3.9.3 | MIT (SQLite: public domain) | Bundled SQLite with FTS5 |
| `http` | 1.7.0 | BSD-3 | Streamed model downloads with cancel. Chosen over `dio` and `background_downloader` because it needs no native code. |
| `crypto` | 3.0.8 | BSD-3 | Checksum verification of downloaded models |
| `archive` | 4.7.1 | MIT | ZIP export |
| `share_plus` | 13.3.1 | BSD-3 | System share sheet |
| `path_provider` | 2.1.6 | BSD-3 | App storage paths |
| `shared_preferences` | 2.5.6 | BSD-3 | Settings |
| `dynamic_color` | 2.1.0 | Apache-2.0 | Material You colours on Android 12+ |
| `permission_handler` | 13.1.1 | MIT | Detect permanently denied camera permission and deep-link to system settings |
| `package_info_plus` | 10.2.2 | BSD-3 | Version on the About screen |
| `url_launcher` | 6.3.3 | BSD-3 | GitHub link |
| `intl`, `flutter_localizations` | 0.20.3 / SDK | BSD-3 | ARB localisation, bidi helpers |
| `unorm_dart` | 0.3.4 | MIT | Unicode NFC normalisation for search |

### Native (built from source by our hooks)

| Component | Version | Licence |
|---|---|---|
| Tesseract | 5.5.5 | Apache-2.0 |
| Leptonica | 1.87.0 | BSD-2-Clause |
| OpenCV (through dartcv4) | pinned by dartcv4 | Apache-2.0 (bundled codecs audited at milestone 4) |

### Build / dev

| Package | Version | Licence | Why |
|---|---|---|---|
| `hooks`, `code_assets` | 2.2.0 | BSD-3 | Dart build hooks |
| `native_toolchain_cmake` | 0.3.4 | Apache-2.0 | CMake builds inside hooks (from the opencv_dart maintainer) |
| `ffi`, `ffigen` | 2.2.0 / 23.0.0 | BSD-3 | Tesseract bindings |
| `build_runner`, `drift_dev`, `riverpod_generator` | 2.17.1 / 2.36.0 / 4.0.10 | BSD-3 / MIT | Code generation |
| `very_good_analysis` | 11.1.0 | MIT | Strict lints. `public_member_api_docs` is turned off because this is an app, not a library. |
| `riverpod_lint` | 3.2.0 | MIT | Riverpod-specific lints |
| `mocktail` | 1.0.5 | MIT | Mocks in tests |
| `integration_test`, `flutter_test` | SDK | BSD-3 | Tests |

### Data and assets

| Asset | Licence |
|---|---|
| tessdata_fast / tessdata / tessdata_best models | Apache-2.0 |
| Noto fonts | SIL OFL-1.1 |
| Language native names, from Unicode CLDR | Unicode-3.0 |

---

## 5. Feature design notes

### 5.1 Languages catalogue

- From the tessdata repository trees: 126 root models and 37 `script/` models in `tessdata_fast`. Total sizes: fast about 0.7 GB, standard about 1.4 GB, best about 1.8 GB.
- `tools/gen_languages` reads the GitHub tree API for all three repos at a **pinned commit**. For each model it records the size and git blob SHA-1, then merges this with a hand-curated `tools/gen_languages/metadata.yaml` (English name, native name from CLDR, script, RTL flag, OSD script mapping). The result is written to `assets/languages.json` with a schema version.
- Downloads use `raw.githubusercontent.com/tesseract-ocr/<repo>/<pinned-commit>/<path>`. The size is shown before download, the file is written to `*.part` and resumed with HTTP Range on retry, then verified by size and **git-blob SHA-1** (`sha1("blob <size>\0" + bytes)`), then moved into place atomically.
- Bundled: `eng` (fast, 4.1 MB) and `osd` (10.6 MB).
- OSD returns orientation and script, for example `Bengali`. The app rotates the page automatically and suggests the languages for that script that aren't installed yet.

### 5.2 Capture

Live edge detection pipeline: downscale, blur, Canny, dilate, contours, `approxPolyDP`, then pick the largest convex quad covering more than 20% of the frame. Corners are smoothed over time. **Auto-capture** fires when the detected corners move less than a threshold for about 800 ms. Desktop has no camera: import only.

HEIC is decoded through Flutter's image codec, which uses platform decoders (Apple platforms, and Android where available). If decoding fails, the app shows a clear "format not supported on this platform" message. An early check in milestone 4 decides whether `flutter_image_compress` is needed as well.

### 5.3 Editor

Corner editing has a magnifier loupe. Then perspective warp, rotate in 90° steps, crop, and filters: Original, Grayscale, B&W (adaptive Gaussian threshold), Enhanced colour (CLAHE on the L channel plus mild unsharp mask). The original image is always kept, so every edit can be redone.

### 5.4 OCR preprocessing (each step can be turned off; the benchmark measures each)

Grayscale, deskew (from the minimum-area rectangle of text pixels, ±45°), denoise (`fastNlMeansDenoising` or median), binarise (Otsu or adaptive), upscale small text to about 30 px x-height (estimated from connected components). The DPI is passed to Tesseract.

### 5.5 Results, RTL and complex scripts

- The text editor sets its direction from the dominant script, using `intl`'s Bidi helpers. Each paragraph in the overlay and in exports also gets its own direction.
- Word-box overlay: each word is a tappable box. Words with confidence below a threshold (default 60, configurable) are highlighted.
- Tesseract returns logical-order Unicode for RTL text. We never reverse strings ourselves; Flutter's bidi handling displays them. Bengali conjuncts and Devanagari are shaped by Flutter's text engine, so the bundled fonts (§2.3) matter here.

### 5.6 Searchable PDF

The Tesseract C API's PDF renderer needs Leptonica with image codecs, and it can only render an image file on disk. Instead we build the PDF with the `pdf` package: the page image, then each word as **invisible text** (render mode 3) stretched to its bounding box. For the text font we port Tesseract's own **"glyphless font"** approach: a tiny Type0 / Identity-H font whose ToUnicode CMap maps CID to Unicode. Search and copy then work in every script without embedding any Noto font, and the PDF stays small. Fallback if the `pdf` package's low-level API can't express that font: embed the matching Noto font, Tesseract's own approach for Latin-only documents.

### 5.7 Benchmark

- `benchmark/<lang>/` holds images plus `.txt` ground truth. Sources are public-domain texts only (for example Tagore and Premchand from Wikisource, both in the public domain) and images we make ourselves.
- **Two sources of samples:** (a) a generator (run with `flutter test`, so complex scripts are shaped correctly) renders the text with Noto fonts and degrades it with OpenCV (rotation, blur, noise, perspective, uneven lighting); (b) real photos contributed by people.
- `tools/benchmark` runs every combination of language × preprocessing preset through `ocr_kit`, computes **CER** and **WER** (Levenshtein distance on NFC-normalised graphemes and words) and writes `benchmark/REPORT.md`. The README embeds a summary table.

---

## 6. Quality gates (every milestone)

1. `dart format --set-exit-if-changed .` passes
2. `flutter analyze` reports **0 issues** (very_good_analysis + riverpod_lint)
3. `flutter test` is green, and so is `dart test` in each package
4. The app builds and runs on the Android emulator, and on macOS where the milestone involves desktop
5. A git commit with a conventional message (`feat:`, `fix:`, `chore:`, `docs:`, …), then I report back to you

---

## 7. Milestones

Each milestone ends with the quality gates above and a check-in with you.

### M1: Scaffold and repo foundations
- `flutter create .` (command as given in the brief), `git init`, `.gitignore`
- Folder skeleton, `AppConfig` (app name in one place), go_router, Material 3 theme shell, l10n wiring (en + bn ARB stubs)
- `analysis_options.yaml` (very_good_analysis), `LICENSE` (Apache-2.0), `NOTICE`, `THIRD_PARTY_NOTICES.md` skeleton
- `README.md` skeleton, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md` (Contributor Covenant 2.1), `SECURITY.md`, `CHANGELOG.md`
- `.github/`: CI workflow (format, analyze, test on Ubuntu), issue templates (bug, feature, OCR accuracy report), PR template, `labels.yml` plus a label-sync workflow
- Android: `minSdk 24`, package id `io.github.devmiftah.ocr_scanner`
- **Done when:** the empty app runs on the emulator and on macOS, and CI goes green on GitHub (if the repository exists by then, see D3)

### M2: Tesseract binding and first OCR (riskiest milestone)
- `packages/tesseract_ffi`: CMake build hook (Leptonica without codecs, then Tesseract), ffigen bindings, a safe Dart wrapper, unit tests on the host
- `packages/ocr_kit`: `OcrEngine`, `TesseractOcrEngine` running in the worker isolate, progress and cancel
- Bundled `eng` + `osd`, copied to `tessdata/` on first run
- App: import an image, run OCR in English, show editable text with low-confidence highlights and the word-box overlay
- Integration test: OCR a sample image and check the text
- **Done when:** it works on the Android emulator and macOS, and the **Linux and Windows hook builds pass in CI** (a build matrix job added in this milestone)

### M3: Language manager and OSD
- `tools/gen_languages` and `assets/languages.json` covering all tessdata root and `script/` models in 3 quality tiers
- Language manager screen: search, native/English name, script, size per tier, download (progress, cancel, retry, resume, checksum), delete
- Several languages at once, per-language quality, `MissingModel` errors with a download action
- OSD: auto-rotate and suggest languages. PSM selector.
- Unit tests: catalogue parsing, checksum, download state machine (mocked HTTP)

### M4: Camera, edge detection, editing, multi-page
- Camera screen: live quad overlay, flash, auto-capture, batch capture
- Import from gallery, files (JPG/PNG/WebP/HEIC) and PDF (pdfrx render at 300 DPI)
- Android share intent
- Editor: corners with magnifier, perspective, rotate, crop, 4 filters, reorder/delete/add pages
- Preprocessing pipeline with per-step settings
- Unit tests for preprocessing (synthetic images with known skew and threshold results)
- OpenCV codec licence audit

### M5: Library and search
- drift schema and migrations, FTS5 `trigram` table with triggers
- Library screen: grid/list, thumbnails, page count, date, languages, folders, tags, sort
- Rename, duplicate, merge, split, delete (including files on disk)
- Full-text search with highlighted snippets, a `LIKE` fallback for short queries, NFC normalisation
- Unit tests for search (multi-script, RTL, CJK substring), widget tests for the library

### M6: Export and share
- Searchable PDF (image plus invisible glyphless-font text layer), TXT, Markdown, JPG/PNG, ZIP
- Copy to clipboard, share sheet, save dialog on desktop
- Unit tests: generated PDF contains the extractable text (checked by re-reading it with pdfrx), ZIP contents, Markdown output

### M7: Settings, theming, localisation
- Theme (light/dark/system), dynamic colour, default languages and quality, preprocessing and filter defaults
- Storage usage and cleanup (models, orphaned files, cache)
- About screen with `showLicensePage` (including native and model licences registered through `LicenseRegistry`) and a GitHub link
- Complete English and Bangla translations, plus widget tests for the main screens in both locales

### M8: Benchmark, polish, release
- Sample generator, `tools/benchmark` CLI, `benchmark/REPORT.md`, results table in the README
- Release workflow on tag `v*`: Android APKs per ABI (arm64-v8a, armeabi-v7a, x86_64) plus a universal APK; macOS `.app` zip; Linux `tar.gz`; Windows zip, all attached to a GitHub Release
- `docs/RELEASING.md`: keystore setup, the required GitHub Secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`). Without the secrets, the workflow still builds and labels the artifacts as debug-signed.
- Fastlane-style metadata folder (`fastlane/metadata/android/`) to prepare for F-Droid
- README polish, `CHANGELOG.md` for 0.1.0, tag `v0.1.0`

---

## 7a. Deviations found during implementation

- **No pub workspace.** `package:test` and `flutter_test` pin different versions of shared
  packages, so one resolution fails. The packages use plain `path:` dependencies instead.
- **Hand-written bindings, no ffigen.** The C surface is 16 small `tffi_*` functions. Writing the
  `@Native` declarations by hand is shorter than an ffigen setup and has no LLVM dependency.
- **`package:material_ui`.** Flutter 3.47 moved the Material widgets to `material_ui`. The app
  imports it instead of `flutter/material.dart`.
- **Model checksums are git blob SHA-1s.** The tessdata repos publish no checksum file. The git
  blob hash comes from the pinned commit's tree, so it is tamper-evident through the commit id.
- **Leptonica builds without codecs.** All decoding goes through OpenCV, so Leptonica never
  parses untrusted files.
- **Database tables live in `core/database`.** Drift needs every table listed on the database
  class, so the tables sit next to it rather than in the library feature. That keeps `core` from
  importing a feature.
- **Prebuilt SQLite by default.** The sqlite3 3.x build hook downloads a hash-checked SQLite
  binary, the same model as PDFium. It can compile the amalgamation from source instead, which
  is the setting to use for F-Droid.
- **Brand colours by default.** Material You colours are opt-in, so the Ink Blue palette shows
  unless the user turns dynamic colour on.

## 8. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Tesseract/Leptonica CMake builds fail on one platform (Windows MSVC and armeabi-v7a are the usual suspects) | Blocks M2 | Prove all targets in M2 before building features on top. Fallback in §2.1. |
| Native build time (OpenCV plus Tesseract, per ABI) slows down CI | Slow PRs | Cache the hook outputs and source downloads in Actions. CI tests on Linux only. Full platform builds only in the release workflow and a weekly check. |
| APK size | User download size | Rough estimate: about 30–40 MB per-ABI APK, about 80 MB universal (OpenCV modules trimmed, Leptonica without codecs, 15 MB of bundled models). Measured and reported at M2 and M4. |
| `fast/eng+best/ben` mixed-tier loading doesn't work | Small UX change | One quality tier per run (decided in M3). |
| Glyphless-font text layer not possible with `pdf` | Bigger PDFs | Fall back to an embedded Noto font (§5.6). |
| Linux/Windows can't be tested by hand | Platform bugs | CI build plus integration test on GitHub runners. Contributors on those platforms are invited to test. |

---

## 9. Decisions for you

- **D1. Fonts:** approve the recommendation in §2.3 (bundle Bengali plus a few compact Indic/Arabic/Hebrew/Thai fonts, about 1.5 MB, and rely on system fonts for CJK)? Or bundle everything (about +25 MB)?
- **D2. Tesseract binding:** approve writing our own FFI binding (`packages/tesseract_ffi`, built from source) as described in §2.1?
- **D3. GitHub repo:** should I create `Dev-Miftah/ocr-scanner` as a **public** repository with `gh` and push at the end of M1, so CI starts running? Or will you create it and give me the go-ahead? Until then, all commits stay local.
- **D4. Licence nuances:** OK with SQLite (public domain) and PDFium-prebuilt-in-pdfrx for v0.1.0 (§2.2)?
