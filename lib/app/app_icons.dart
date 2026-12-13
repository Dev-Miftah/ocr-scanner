import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

// Every icon in the app, so the style lives in one place. Cupertino throughout; Material
// Rounded only where Cupertino has no glyph.
abstract final class AppIcons {
  // ── Navigation ──
  static const IconData back = CupertinoIcons.chevron_back;
  static const IconData forward = CupertinoIcons.chevron_forward;
  static const IconData close = CupertinoIcons.xmark;
  static const IconData clear = CupertinoIcons.xmark_circle_fill;
  static const IconData more = CupertinoIcons.ellipsis_vertical;
  static const IconData expand = CupertinoIcons.chevron_down;
  static const IconData add = CupertinoIcons.add;
  static const IconData settings = CupertinoIcons.gear_alt;
  static const IconData languages = CupertinoIcons.globe;

  // ── Search and filter ──
  static const IconData search = CupertinoIcons.search;
  static const IconData filter = CupertinoIcons.slider_horizontal_3;
  static const IconData calendar = CupertinoIcons.calendar;
  static const IconData time = CupertinoIcons.clock;

  // ── Sources ──
  static const IconData scan = CupertinoIcons.doc_text_viewfinder;
  static const IconData images = CupertinoIcons.photo_on_rectangle;
  static const IconData pdf = Icons.picture_as_pdf_rounded;

  // ── Documents ──
  static const IconData document = CupertinoIcons.doc_text;
  static const IconData text = CupertinoIcons.doc_plaintext;
  static const IconData image = CupertinoIcons.photo;
  static const IconData brokenImage = CupertinoIcons.exclamationmark_triangle;
  static const IconData words = CupertinoIcons.text_alignleft;
  static const IconData copy = CupertinoIcons.doc_on_doc;
  static const IconData edit = CupertinoIcons.pencil;
  static const IconData delete = CupertinoIcons.trash;
  static const IconData retry = CupertinoIcons.arrow_clockwise;
  static const IconData recognize = CupertinoIcons.doc_text_search;
  static const IconData addPage = CupertinoIcons.doc_append;
  static const IconData layout = Icons.view_agenda_rounded;

  // ── Editing ──
  static const IconData crop = CupertinoIcons.crop;
  static const IconData rotate = CupertinoIcons.rotate_right;
  static const IconData imageFilter = CupertinoIcons.color_filter;
  static const IconData magic = CupertinoIcons.wand_stars;
  static const IconData fullscreen = CupertinoIcons.fullscreen;
  static const IconData crosshair = CupertinoIcons.plus;

  // ── Camera ──
  static const IconData flashOff = CupertinoIcons.bolt_slash;
  static const IconData flashAuto = CupertinoIcons.bolt_badge_a;
  static const IconData flashOn = CupertinoIcons.bolt_fill;
  static const IconData torch = CupertinoIcons.lightbulb_fill;
  static const IconData autoCaptureOn = CupertinoIcons.camera_viewfinder;
  static const IconData autoCaptureOff = CupertinoIcons.timer;
  static const IconData check = CupertinoIcons.checkmark;

  // ── Status ──
  static const IconData error = CupertinoIcons.exclamationmark_circle;
  static const IconData info = CupertinoIcons.info_circle;
  static const IconData lock = CupertinoIcons.lock;
  static const IconData download = CupertinoIcons.arrow_down_circle;
  static const IconData installed = CupertinoIcons.checkmark_circle;
  static const IconData selected = CupertinoIcons.checkmark_circle_fill;
  static const IconData unselected = CupertinoIcons.circle;

  // ── Settings ──
  static const IconData theme = CupertinoIcons.circle_lefthalf_fill;
  static const IconData palette = CupertinoIcons.paintbrush;
  static const IconData code = CupertinoIcons.chevron_left_slash_chevron_right;
  static const IconData licence = CupertinoIcons.doc_checkmark;
}
