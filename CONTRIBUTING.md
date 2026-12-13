# Contributing to OCR Scanner

Thanks for helping! This project lives on contributions of code, translations, OCR samples and bug
reports. Please read the [Code of Conduct](CODE_OF_CONDUCT.md) first.

## Ground rules

- **Offline and open source only.** No cloud APIs, analytics, Firebase, Google ML Kit or Play
  Services. Every new dependency needs an OSI-approved licence compatible with Apache-2.0 and an
  entry in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
- The only network access allowed is the user-initiated download of Tesseract language models.
- Keep pull requests focused: one feature or fix per PR.

## Development setup

Requirements, build commands, code generation and tests are in
[docs/development.md](docs/development.md). In short:

```sh
git clone https://github.com/Dev-Miftah/ocr-scanner.git
cd ocr-scanner
flutter pub get
flutter run
```

## Before you open a pull request

```sh
dart format .
flutter analyze          # must report "No issues found!"
flutter test
(cd packages/ocr_kit && dart test)
```

CI runs the same checks and fails on formatting or analyzer issues.

## Architecture in one minute

```
lib/
  app/        MaterialApp, router, theme
  core/       shared config, errors, storage, widgets, utilities
  features/<feature>/
    data/          repositories, database access, files, platform APIs
    domain/        immutable models and pure business logic
    presentation/  screens, widgets and Riverpod providers/controllers
packages/
  tesseract_ffi/   Tesseract + Leptonica built from source, Dart FFI bindings
  ocr_kit/         OcrEngine interface, Tesseract engine, preprocessing, CER/WER metrics
```

- State management is **Riverpod** with code generation (`@riverpod`).
- Widgets never call repositories or native code directly: they go through a provider.
- Heavy work (OCR, OpenCV, PDF generation) never runs on the UI isolate.
- See [docs/architecture.md](docs/architecture.md) for the full design.

### Code style

- Follow the analyzer (`very_good_analysis`) and `dart format` (page width 100).
- Comments explain *why*, not *what*. No comment blocks restating the code.
- User-visible strings always come from the ARB files, never hard-coded.

## How to add a UI translation

1. Copy `lib/l10n/app_en.arb` to `lib/l10n/app_<code>.arb`, where `<code>` is the
   [BCP-47 language code](https://www.iana.org/assignments/language-subtag-registry), for example
   `app_hi.arb` for Hindi.
2. Change `"@@locale"` to your code and translate every value. Keep the `{placeholders}` as they
   are. You don't need to copy the `"@key"` metadata entries.
3. Run `flutter gen-l10n`.
4. Add the language to the app-language picker in
   `lib/features/settings/presentation/settings_screen.dart` (use the language's own name, for
   example `हिन्दी`).
5. If your script needs a font that is often missing on Linux, mention it in the PR.
6. Run the app with the new locale, check that nothing overflows, and open a PR titled
   `i18n: add <language> translation`.

## How to improve OCR for a language

OCR quality should be measured, not guessed. `ocr_kit` includes **character error rate (CER)**
and **word error rate (WER)** metrics for comparing results against ground truth.

1. **Collect samples.** Images and the exact text on them (UTF-8, NFC). Use only images you made
   yourself or public-domain material, and note the source and licence.
2. **Measure before and after** your change with the CER/WER helpers in
   `packages/ocr_kit/lib/src/metrics/`, for example in a test under `packages/ocr_kit/test/`.
3. **Improve something**, for example:
   - preprocessing defaults (`packages/ocr_kit/lib/src/imaging/preprocessor.dart`)
   - page segmentation mode or Tesseract variables for that script
   - language metadata in `tools/gen_languages/metadata.yaml` (native name, script, RTL)
4. Open a PR with the before/after numbers. A change that improves one language should not make
   the others worse.

A benchmark tool that runs this across every language is on the [roadmap](README.md#roadmap).

To report bad OCR results without writing code, use the **OCR accuracy report** issue template and
attach a sample image you're allowed to share.

## Regenerating the language list

```sh
cd tools/gen_languages
dart run bin/gen_languages.dart   # needs network; uses a GITHUB_TOKEN if set
```

This updates `assets/languages.json` from the official `tesseract-ocr/tessdata_fast`, `tessdata`
and `tessdata_best` repositories, pinned to a commit.

## Commit messages

Use [Conventional Commits](https://www.conventionalcommits.org/): `feat:`, `fix:`, `docs:`,
`refactor:`, `test:`, `chore:`, `ci:`, `i18n:`.

## Good first issues

Look for the [`good first issue`](https://github.com/Dev-Miftah/ocr-scanner/labels/good%20first%20issue)
label. Translations and benchmark samples are great first contributions.
