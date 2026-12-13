# Third-party notices

OCR Scanner is licensed under the Apache License 2.0. It includes or depends on the third-party
components below. Each one keeps its own licence. The full licence texts of the Dart and Flutter
packages are also shown in the app under **Settings → About → Open-source licences**.

## Dart and Flutter packages

| Package | Licence | Used for |
|---|---|---|
| [flutter](https://github.com/flutter/flutter), flutter_localizations | BSD-3-Clause | UI framework |
| [material_ui](https://pub.dev/packages/material_ui) | BSD-3-Clause | Material Design widgets |
| [cupertino_ui](https://pub.dev/packages/cupertino_ui) | BSD-3-Clause | Cupertino icon definitions |
| [cupertino_icons](https://pub.dev/packages/cupertino_icons) | MIT | iOS-style icon font |
| [dynamic_color](https://pub.dev/packages/dynamic_color) | Apache-2.0 | Material You colours |
| [flutter_riverpod](https://pub.dev/packages/flutter_riverpod), riverpod_annotation | MIT | State management |
| [go_router](https://pub.dev/packages/go_router) | BSD-3-Clause | Navigation |
| [intl](https://pub.dev/packages/intl) | BSD-3-Clause | Localisation |
| [package_info_plus](https://pub.dev/packages/package_info_plus) | BSD-3-Clause | App version |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | BSD-3-Clause | Settings storage |
| [url_launcher](https://pub.dev/packages/url_launcher) | BSD-3-Clause | Open links |
| [file_picker](https://pub.dev/packages/file_picker) | MIT | Pick images and files |
| [http](https://pub.dev/packages/http) | BSD-3-Clause | Language model downloads |
| [crypto](https://pub.dev/packages/crypto) | BSD-3-Clause | Model checksum verification |
| [path](https://pub.dev/packages/path), [path_provider](https://pub.dev/packages/path_provider) | BSD-3-Clause | File locations |
| [dartcv4](https://pub.dev/packages/dartcv4) | Apache-2.0 | OpenCV bindings (image processing) |
| [characters](https://pub.dev/packages/characters), [meta](https://pub.dev/packages/meta) | BSD-3-Clause | Grapheme handling, annotations |
| [unorm_dart](https://pub.dev/packages/unorm_dart) | MIT | Unicode normalisation |
| [ffi](https://pub.dev/packages/ffi), [logging](https://pub.dev/packages/logging) | BSD-3-Clause | Native interop |
| [hooks](https://pub.dev/packages/hooks), [code_assets](https://pub.dev/packages/code_assets) | BSD-3-Clause | Native build hooks |
| [native_toolchain_cmake](https://pub.dev/packages/native_toolchain_cmake) | Apache-2.0 | Build native code with CMake |
| [camera](https://pub.dev/packages/camera) (CameraX on Android) | BSD-3-Clause | Document capture |
| [receive_sharing_intent](https://pub.dev/packages/receive_sharing_intent) | Apache-2.0 | Receive images and PDFs shared from other apps |
| [pdfrx](https://pub.dev/packages/pdfrx), pdfrx_engine, pdfium_flutter, pdfium_dart | MIT | Render PDF pages for import |
| [rxdart](https://pub.dev/packages/rxdart) | Apache-2.0 | pdfrx dependency |
| [synchronized](https://pub.dev/packages/synchronized), [archive](https://pub.dev/packages/archive), [posix](https://pub.dev/packages/posix), [image](https://pub.dev/packages/image) | MIT | pdfrx dependencies |
| [native_toolchain_c](https://pub.dev/packages/native_toolchain_c) | BSD-3-Clause | pdfium_dart and sqlite3 build hooks |
| [drift](https://pub.dev/packages/drift), [drift_flutter](https://pub.dev/packages/drift_flutter) | MIT | Local database for recognition history |
| [sqlite3](https://pub.dev/packages/sqlite3), sqlite3_flutter_libs, sqlcipher_flutter_libs (empty compatibility stubs) | MIT | SQLite bindings |

## Native libraries (built from source at build time)

| Library | Version | Licence | Used for |
|---|---|---|---|
| [Tesseract](https://github.com/tesseract-ocr/tesseract) | 5.5.5 | Apache-2.0 | OCR engine |
| [Leptonica](https://github.com/DanBloomberg/leptonica) | 1.87.0 | BSD-2-Clause | Image library used by Tesseract |
| [cpu_features](https://github.com/google/cpu_features) | 0.11.0 | Apache-2.0 | CPU detection on Android (Tesseract dependency) |
| [OpenCV](https://github.com/opencv/opencv) (via dartcv4) | 4.x | Apache-2.0 | Edge detection, perspective correction, filters |

## Prebuilt native libraries

| Library | Licence | Notes |
|---|---|---|
| [PDFium](https://pdfium.googlesource.com/pdfium/) from [pdfium-binaries](https://github.com/bblanchon/pdfium-binaries) | BSD-3-Clause (PDFium), Apache-2.0 / MIT for bundled parts | Downloaded by the pdfium_dart build hook and verified with SHA-256. F-Droid builds may need to build PDFium from source instead. |
| [SQLite](https://sqlite.org) from [sqlite3.dart releases](https://github.com/simolus3/sqlite3.dart/releases) | Public domain | Downloaded by the sqlite3 build hook and verified with SHA-256. Can be compiled from the amalgamation instead (`hooks.user_defines.sqlite3`), which F-Droid builds should use. |
| [AndroidX CameraX](https://developer.android.com/jetpack/androidx/releases/camera), [Guava](https://github.com/google/guava) | Apache-2.0 | Maven dependencies of the camera plugin; no Google Play Services |

Leptonica is built with every image codec disabled; images reach it as raw pixels.
OpenCV is built with only the `core`, `imgproc`, `imgcodecs` and `photo` modules.

## Data

| Data | Licence | Notes |
|---|---|---|
| [tessdata_fast](https://github.com/tesseract-ocr/tessdata_fast) `eng`, `osd` | Apache-2.0 | Bundled in the app |
| [tessdata_fast](https://github.com/tesseract-ocr/tessdata_fast), [tessdata](https://github.com/tesseract-ocr/tessdata), [tessdata_best](https://github.com/tesseract-ocr/tessdata_best) | Apache-2.0 | Downloaded only when the user asks, from pinned commits |
| [Inter](https://github.com/rsms/inter) 4.1 (Regular, Medium, SemiBold, Bold) | SIL OFL 1.1 | App interface font, bundled; licence in `assets/fonts/Inter-OFL.txt` |
| [Noto Sans Bengali](https://github.com/notofonts/bengali) (Regular, Medium, SemiBold, Bold) | SIL OFL 1.1 | Bangla interface font, bundled; licence in `assets/fonts/OFL.txt` |
| [Noto fonts](https://github.com/notofonts) (Sans, Devanagari, Naskh Arabic, Hebrew, Thai, Tamil) | SIL OFL 1.1 | Rendering text in exports; licence in `assets/fonts/OFL.txt` |

The app logo, launcher icon and splash artwork are original to this project (Apache-2.0).

## Development-only packages (not shipped in the app)

| Package | Licence |
|---|---|
| build_runner, riverpod_generator | BSD-3-Clause / MIT |
| drift_dev, sqlparser, recase, charcode | MIT / BSD |
| very_good_analysis | MIT |
| mocktail | MIT |
| test, image (test fixtures) | BSD-3-Clause / MIT |
| args, yaml (tools) | BSD-3-Clause / MIT |
| flutter_launcher_icons, flutter_native_splash (generate the launcher icon and splash files) | MIT |
