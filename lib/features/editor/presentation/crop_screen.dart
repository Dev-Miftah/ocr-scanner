import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/core/errors/error_reporter.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/core/widgets/failure_view.dart';
import 'package:ocr_scanner/core/widgets/quad_overlay_painter.dart';
import 'package:ocr_scanner/features/editor/data/page_render_service.dart';
import 'package:ocr_scanner/features/scanner/domain/scan_page.dart';
import 'package:ocr_scanner/features/scanner/presentation/scan_session_controller.dart';

class CropScreen extends ConsumerStatefulWidget {
  const new({required this.pageId, super.key});

  final String pageId;

  @override
  ConsumerState<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends ConsumerState<CropScreen> {
  Quad? _quad;
  var _detecting = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final page = ref.watch(
      scanSessionControllerProvider.select(
        (s) => s.pages.where((p) => p.id == widget.pageId).firstOrNull,
      ),
    );
    if (page == null) return const Scaffold();
    final quad = _quad ?? page.quad;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cropTitle),
        actions: [
          TextButton(
            onPressed: () {
              ref
                  .read(scanSessionControllerProvider.notifier)
                  .replacePage(page.copyWith(quad: quad));
              context.pop();
            },
            child: Text(l10n.actionDone),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: page.sourceAspectRatio,
                    child: _CornerEditor(
                      page: page,
                      quad: quad,
                      onChanged: (q) => setState(() => _quad = q),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Wrap(
                spacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: _detecting ? null : () => _detect(page),
                    icon: _detecting
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(AppIcons.magic),
                    label: Text(l10n.cropDetect),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => setState(() => _quad = Quad.full),
                    icon: const Icon(AppIcons.fullscreen),
                    label: Text(l10n.cropWholeImage),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _detect(ScanPage page) async {
    final l10n = context.l10n;
    setState(() => _detecting = true);
    try {
      final detected = await ref.read(pageRenderServiceProvider).detectEdges(page);
      if (!mounted) return;
      if (detected == null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.cropNoEdges)));
      } else {
        setState(() => _quad = detected);
      }
    } on Object catch (e, stack) {
      reportError(e, stack, context: 'while detecting page edges');
      if (mounted) context.showFailure(e);
    } finally {
      if (mounted) setState(() => _detecting = false);
    }
  }
}

class _CornerEditor extends StatefulWidget {
  const new({required this.page, required this.quad, required this.onChanged});

  final ScanPage page;
  final Quad quad;
  final ValueChanged<Quad> onChanged;

  @override
  State<_CornerEditor> createState() => _CornerEditorState();
}

class _CornerEditorState extends State<_CornerEditor> {
  static const _touchRadius = 48.0;
  static const _magnifierSize = Size.square(110);
  static const _magnifierLift = 90.0;

  int? _active;
  Offset? _finger;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final finger = _finger;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Image.file(
                File(widget.page.sourcePath),
                fit: BoxFit.fill,
                cacheWidth: (size.width * pixelRatio * 1.5).round(),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: QuadOverlayPainter(
                  quad: widget.quad,
                  color: scheme.primary,
                  handleRadius: 14,
                  activeHandle: _active,
                ),
              ),
            ),
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: (d) => _start(d.localPosition, size),
                onPanUpdate: (d) => _move(d.localPosition, size),
                onPanEnd: (_) => _end(),
                onPanCancel: _end,
              ),
            ),
            if (finger != null)
              Positioned(
                left: finger.dx - _magnifierSize.width / 2,
                top: finger.dy - _magnifierLift - _magnifierSize.height / 2,
                child: IgnorePointer(
                  child: RawMagnifier(
                    size: _magnifierSize,
                    magnificationScale: 2,
                    focalPointOffset: const Offset(0, _magnifierLift),
                    decoration: MagnifierDecoration(
                      shape: CircleBorder(side: BorderSide(color: scheme.primary, width: 3)),
                    ),
                    child: Center(child: Icon(AppIcons.crosshair, size: 18, color: scheme.primary)),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _start(Offset position, Size size) {
    int? nearest;
    var best = _touchRadius;
    final points = widget.quad.points;
    for (var i = 0; i < points.length; i++) {
      final corner = Offset(points[i].x * size.width, points[i].y * size.height);
      final distance = (corner - position).distance;
      if (distance < best) {
        best = distance;
        nearest = i;
      }
    }
    if (nearest == null) return;
    setState(() {
      _active = nearest;
      _finger = position;
    });
  }

  void _move(Offset position, Size size) {
    final active = _active;
    if (active == null) return;
    final clamped = Offset(position.dx.clamp(0, size.width), position.dy.clamp(0, size.height));
    setState(() => _finger = clamped);
    widget.onChanged(
      widget.quad.copyWithPoint(
        active,
        NormalizedPoint(clamped.dx / size.width, clamped.dy / size.height),
      ),
    );
  }

  // Dragging a corner past its neighbour would mirror the page; restore clockwise order.
  void _end() {
    if (_active == null) return;
    setState(() {
      _active = null;
      _finger = null;
    });
    widget.onChanged(Quad.fromPoints(widget.quad.points));
  }
}
