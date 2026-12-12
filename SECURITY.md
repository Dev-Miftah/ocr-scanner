# Security Policy

## Supported versions

Only the latest release receives security fixes.

## Reporting a vulnerability

Please **do not** open a public issue for security problems.

Report privately through GitHub's
[private vulnerability reporting](https://github.com/Dev-Miftah/ocr-scanner/security/advisories/new).
Include the affected version, platform, steps to reproduce and, if possible, a proof of concept.

You can expect an acknowledgement within 7 days. Once a fix is released, the advisory is published
and you are credited unless you prefer otherwise.

## Scope

OCR Scanner works fully offline. The only network traffic is the download of Tesseract language
models from `raw.githubusercontent.com/tesseract-ocr/*`, started by the user. Every download is
verified against the size and SHA-1 recorded in `assets/languages.json` before it is used.
Issues of particular interest:

- Bypassing model checksum verification
- Path traversal through imported files, shared files or ZIP export
- Crashes in the native OCR or image pipeline triggered by crafted images or PDFs
