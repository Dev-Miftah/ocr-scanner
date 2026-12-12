import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

// Direction by the dominant strong characters, so Arabic or Hebrew OCR text reads right-to-left.
TextDirection detectTextDirection(String text) =>
    intl.Bidi.estimateDirectionOfText(text) == intl.TextDirection.RTL
    ? TextDirection.rtl
    : TextDirection.ltr;
