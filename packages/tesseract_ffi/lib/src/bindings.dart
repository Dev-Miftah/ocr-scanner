@DefaultAsset('package:tesseract_ffi/tesseract_ffi.dart')
library;

import 'dart:ffi';

import 'package:ffi/ffi.dart';

// Mirrors src/shim/tffi.h.
const controlCancel = 0;
const controlProgress = 1;
const controlLength = 2;

@Native<Pointer<Utf8> Function()>(symbol: 'tffi_version', isLeaf: true)
external Pointer<Utf8> tffiVersion();

@Native<Pointer<Void> Function()>(symbol: 'tffi_create')
external Pointer<Void> tffiCreate();

@Native<Void Function(Pointer<Void>)>(symbol: 'tffi_destroy')
external void tffiDestroy(Pointer<Void> handle);

@Native<
  Int32 Function(
    Pointer<Void>,
    Pointer<Utf8>,
    Pointer<Utf8>,
    Int32,
    Pointer<Pointer<Utf8>>,
    Pointer<Pointer<Utf8>>,
    Int32,
  )
>(symbol: 'tffi_init')
external int tffiInit(
  Pointer<Void> handle,
  Pointer<Utf8> datapath,
  Pointer<Utf8> languages,
  int oem,
  Pointer<Pointer<Utf8>> varNames,
  Pointer<Pointer<Utf8>> varValues,
  int varCount,
);

@Native<Int32 Function(Pointer<Void>, Pointer<Utf8>, Pointer<Utf8>)>(symbol: 'tffi_set_variable')
external int tffiSetVariable(Pointer<Void> handle, Pointer<Utf8> name, Pointer<Utf8> value);

@Native<Void Function(Pointer<Void>, Int32)>(symbol: 'tffi_set_page_seg_mode')
external void tffiSetPageSegMode(Pointer<Void> handle, int mode);

@Native<Void Function(Pointer<Void>, Pointer<Uint8>, Int32, Int32, Int32, Int32)>(
  symbol: 'tffi_set_image',
)
external void tffiSetImage(
  Pointer<Void> handle,
  Pointer<Uint8> data,
  int width,
  int height,
  int bytesPerPixel,
  int bytesPerLine,
);

@Native<Void Function(Pointer<Void>, Int32)>(symbol: 'tffi_set_source_resolution')
external void tffiSetSourceResolution(Pointer<Void> handle, int ppi);

@Native<Int32 Function(Pointer<Void>, Pointer<Int32>)>(symbol: 'tffi_recognize')
external int tffiRecognize(Pointer<Void> handle, Pointer<Int32> control);

@Native<Pointer<Utf8> Function(Pointer<Void>)>(symbol: 'tffi_get_utf8_text')
external Pointer<Utf8> tffiGetUtf8Text(Pointer<Void> handle);

@Native<Pointer<Utf8> Function(Pointer<Void>)>(symbol: 'tffi_get_tsv_text')
external Pointer<Utf8> tffiGetTsvText(Pointer<Void> handle);

@Native<Pointer<Utf8> Function(Pointer<Void>)>(symbol: 'tffi_get_hocr_text')
external Pointer<Utf8> tffiGetHocrText(Pointer<Void> handle);

@Native<Int32 Function(Pointer<Void>)>(symbol: 'tffi_mean_text_conf')
external int tffiMeanTextConf(Pointer<Void> handle);

@Native<Void Function(Pointer<Utf8>)>(symbol: 'tffi_free_text')
external void tffiFreeText(Pointer<Utf8> text);

@Native<Void Function(Pointer<Void>)>(symbol: 'tffi_clear')
external void tffiClear(Pointer<Void> handle);

@Native<
  Int32 Function(
    Pointer<Void>,
    Pointer<Int32>,
    Pointer<Float>,
    Pointer<Utf8>,
    Int32,
    Pointer<Float>,
  )
>(symbol: 'tffi_detect_osd')
external int tffiDetectOsd(
  Pointer<Void> handle,
  Pointer<Int32> orientDeg,
  Pointer<Float> orientConf,
  Pointer<Utf8> scriptName,
  int scriptCapacity,
  Pointer<Float> scriptConf,
);
