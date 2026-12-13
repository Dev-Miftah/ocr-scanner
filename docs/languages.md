# Languages

<img src="images/languages.png" alt="The language manager" width="270" align="right">

OCR Scanner reads text with Tesseract's trained models. One model covers one language (like
`ben` for Bangla) or one script (like `script/Bengali`, which covers every language written in
it). The catalogue has **128 languages**, **37 scripts**, and two special models: OSD (orientation
and script detection) and Equations.

Only **English** and **OSD** ship with the app. Everything else is a download you start, which
keeps the app small.

<br clear="right">

## Downloading a language

1. On the home screen, tap the **globe** icon.
2. Pick a quality at the top (Fast, Standard or Best).
3. Find the language: search by its English or native name (`Bengali` or `বাংলা`), or use the
   **Installed**, **Scripts** and **Historical** filters.
4. Tap the size to download. Large models ask before downloading.

While it downloads you'll see the progress; tap ✕ to cancel. An interrupted download resumes
where it stopped. Every file is checked against a SHA-1 checksum before it's used, so a broken
download is never loaded.

To remove a model, tap the bin icon. English can't be removed because it's built in.

## Fast, standard or best?

| Quality | Typical size | Speed | Use it for |
|---|---|---|---|
| **Fast** | about 2 MB | Quickest | Clear printed text, most everyday documents |
| **Standard** | about 5 MB | Medium | When fast misses a few words |
| **Best** | about 10 MB | Slowest | Small print, old books, low-quality photos |

The models come from Tesseract's official repositories
([tessdata_fast](https://github.com/tesseract-ocr/tessdata_fast),
[tessdata](https://github.com/tesseract-ocr/tessdata) and
[tessdata_best](https://github.com/tesseract-ocr/tessdata_best)), pinned to a fixed commit so
they can't change underneath the app. You can install more than one quality of the same language.

## Using several languages

A page can contain more than one language: Bangla with English words, or a German letter with
a French address. When you recognise a page (or run **⟳ recognise again**), select every language
that appears. The first one is the main language.

Fewer languages means faster and usually better results, so pick only the ones on the page.

## Script detection

Before recognising, the app checks the page's orientation and script with the OSD model. If it
sees a script you haven't selected (say, Devanagari while only English is chosen), it tells you
which languages to add.

## Where models are stored

Models live in the app's private storage, so other apps can't read them and uninstalling removes
them. See [Privacy and security](privacy-and-security.md).
