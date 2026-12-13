import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/features/editor/data/page_render_service.dart';
import 'package:ocr_scanner/features/scanner/domain/scan_page.dart';

// Keeps showing the previous render while an edit is re-rendered, so rotating or switching
// filters never flashes an empty frame.
class PagePreview extends ConsumerStatefulWidget {
  const new({required this.page, required this.maxDimension, this.fit = BoxFit.contain, super.key});

  final ScanPage page;
  final int maxDimension;
  final BoxFit fit;

  @override
  ConsumerState<PagePreview> createState() => _PagePreviewState();
}

class _PagePreviewState extends ConsumerState<PagePreview> {
  Uint8List? _shown;

  @override
  Widget build(BuildContext context) {
    final preview = ref.watch(pagePreviewProvider(widget.page, widget.maxDimension));
    if (preview.value case final bytes?) _shown = bytes;
    final shown = _shown;

    return Stack(
      fit: StackFit.passthrough,
      alignment: Alignment.center,
      children: [
        if (shown != null)
          Image.memory(shown, fit: widget.fit, gaplessPlayback: true)
        else if (preview.hasError)
          const Center(child: Icon(AppIcons.brokenImage))
        else
          const SizedBox.shrink(),
        if (preview.isLoading)
          const Center(
            child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
          ),
      ],
    );
  }
}
