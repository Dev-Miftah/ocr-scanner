// Values mirror tesseract::PageSegMode and tesseract::OcrEngineMode.
enum PageSegMode {
  osdOnly(0),
  autoOsd(1),
  autoOnly(2),
  auto(3),
  singleColumn(4),
  singleBlockVerticalText(5),
  singleBlock(6),
  singleLine(7),
  singleWord(8),
  circleWord(9),
  singleChar(10),
  sparseText(11),
  sparseTextOsd(12),
  rawLine(13);

  new(this.value);
  final int value;
}

enum OcrEngineMode {
  legacyOnly(0),
  lstmOnly(1),
  legacyAndLstm(2),
  automatic(3);

  new(this.value);
  final int value;
}
