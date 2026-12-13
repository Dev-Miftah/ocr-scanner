// Regenerates assets/branding/*.png from LogoPainter. Not part of the test suite:
//   flutter test test/brand/render_brand_assets.dart
//   dart run flutter_launcher_icons && dart run flutter_native_splash:create
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/theme.dart';
import 'package:ocr_scanner/core/widgets/app_logo.dart';

// Keeps the glyph inside the circle Android masks adaptive icons and the 12+ splash icon with.
const _maskedGlyphScale = 0.68;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('render brand assets', () async {
    final out = Directory('assets/branding')..createSync(recursive: true);

    Future<void> render(String name, int px, LogoPainter painter, {double padding = 0}) async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..translate(px * padding, px * padding);
      final inner = px * (1 - padding * 2);
      painter.paint(canvas, Size.square(inner));
      final image = await recorder.endRecording().toImage(px, px);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('${out.path}/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    }

    await render('icon', 1024, const LogoPainter());
    await render(
      'icon_background',
      1024,
      const LogoPainter(background: LogoBackground.square, glyphScale: 0),
    );
    await render(
      'icon_foreground',
      1024,
      const LogoPainter(background: LogoBackground.none, glyphScale: _maskedGlyphScale),
    );
    await render(
      'icon_monochrome',
      1024,
      const LogoPainter(
        background: LogoBackground.none,
        glyphScale: _maskedGlyphScale,
        monochrome: true,
      ),
    );
    // macOS icons keep a margin inside the 1024 canvas, like the system apps.
    await render('icon_macos', 1024, const LogoPainter(), padding: 100 / 1024);
    await render('splash', 384, const LogoPainter());
    await render(
      'splash_android12',
      1152,
      const LogoPainter(background: LogoBackground.circle, glyphScale: _maskedGlyphScale),
      padding: 1 / 6,
    );

    String hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    // ignore: avoid_print
    print(
      'splash light ${hex(AppTheme.brandScheme(Brightness.light).surface)} '
      'dark ${hex(AppTheme.brandScheme(Brightness.dark).surface)}',
    );
  });
}
