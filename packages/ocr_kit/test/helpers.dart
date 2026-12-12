import 'dart:io';

import 'package:ocr_kit/ocr_kit.dart';

final String tessdataPath = Directory('../../assets/tessdata').absolute.path;

OcrImage loadFixture(String name, {bool grayscale = false}) =>
    ImageCodec.decode(File('test/fixtures/$name').readAsBytesSync(), grayscale: grayscale);

String fixtureText(String name) => File('test/fixtures/$name').readAsStringSync();
