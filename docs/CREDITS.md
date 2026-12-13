# Credits

## Screenshots and demo documents

The documents in the screenshots were made for this README and recognised by the app itself:

| Document | Source |
|---|---|
| Universal Declaration of Human Rights, Articles 1–3 (English) | United Nations, 1948 |
| Universal Declaration of Human Rights, Articles 1 and 3 (Bangla) | United Nations translation |
| *Alice's Adventures in Wonderland*, opening of Chapter I | Lewis Carroll, 1865 (public domain) |
| Café receipt, meeting notes | Invented for the demo; the shop and the people don't exist |

The pages were typeset in Inter and Noto Sans Bengali. The angled "photo" in the editor screenshot
is one of those pages composited onto a generated background.

## Software and data

- [Tesseract OCR](https://github.com/tesseract-ocr/tesseract) and [Leptonica](http://www.leptonica.org/):
  the OCR engine and its image library.
- [tessdata_fast](https://github.com/tesseract-ocr/tessdata_fast),
  [tessdata](https://github.com/tesseract-ocr/tessdata) and
  [tessdata_best](https://github.com/tesseract-ocr/tessdata_best): the trained language models.
- [OpenCV](https://opencv.org/) through [opencv_dart](https://github.com/rainyl/opencv_dart):
  edge detection, perspective correction and preprocessing.
- [Inter](https://github.com/rsms/inter) by Rasmus Andersson and
  [Noto Sans Bengali](https://github.com/notofonts/bengali): the interface fonts.
- Flutter, Riverpod, go_router, drift and the other packages listed in
  [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md).

## Logo

The app logo, launcher icon and splash artwork are original to this project and licensed under
Apache-2.0 like the rest of the code.
