# Troubleshooting

## Using the app

**The text is garbled or full of wrong letters.**
Usually the wrong language is selected. Open the document, tap **⟳**, and pick the languages
that are actually on the page. Bangla text recognised as English (or the other way round) always
comes out as nonsense. See [Tips for better results](tips-for-better-results.md).

**Lines are missing or in the wrong order.**
Check the crop in the editor first: the outline may cut through the text. Then try another layout
with **⟳**: *Sparse text* for receipts and forms, *Single column* for letters and book pages.

**"No text was found on this page."**
The page is probably too dark, too blurred or too small in the photo. Retake it closer, with even
light, and try the **Enhanced** filter. Handwriting is not supported.

**A language download fails or stops.**
Check your connection and tap the download again; it resumes where it stopped. If the app says
the checksum didn't match, the file was damaged on the way, so download it again. If your phone
is low on storage, the app says so; free some space first.

**The app says a language model is missing.**
A language selected for recognition isn't installed (or was deleted). The message names it:
download it in Languages (the globe icon on the home screen), or pick a different language.

**The camera doesn't open.**
Allow camera access for OCR Scanner in your phone's settings. On desktop the camera isn't
available; use **Images** or **PDF** instead.

**Edge detection picks the wrong outline.**
Put the page on a darker, plain surface, or drag the corners yourself in **Crop**. **Whole image**
skips detection entirely.

## Building from source

**The first build takes a long time.**
That's expected: Tesseract, Leptonica and OpenCV are compiled from source. Later builds are fast
because the build hooks cache their output.

**CMake or Ninja not found.**
Install both and make sure they're on your `PATH` (see [Development](development.md)). On
Android, the NDK must also be installed.

**Generated files are out of date in CI.**
Run `dart run build_runner build -d` and `flutter gen-l10n`, then commit the result.

## Still stuck?

Open an [issue](https://github.com/Dev-Miftah/ocr-scanner/issues/new/choose). For bad OCR results,
the **OCR accuracy report** template asks for exactly what's needed. Please only attach images
you're allowed to share, and never personal documents.
