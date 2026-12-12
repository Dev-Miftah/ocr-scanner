import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/core/utils/text_direction.dart';

// Editable OCR text; direction follows the content so RTL scripts lay out correctly.
class OcrTextEditor extends StatefulWidget {
  const new({required this.initialText, this.onChanged, this.readOnly = false, super.key});

  final String initialText;
  final ValueChanged<String>? onChanged;
  final bool readOnly;

  @override
  State<OcrTextEditor> createState() => _OcrTextEditorState();
}

class _OcrTextEditorState extends State<OcrTextEditor> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialText);
  late TextDirection _direction = detectTextDirection(widget.initialText);

  @override
  void didUpdateWidget(OcrTextEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialText != widget.initialText && widget.initialText != _controller.text) {
      _controller.text = widget.initialText;
      _direction = detectTextDirection(widget.initialText);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      readOnly: widget.readOnly,
      maxLines: null,
      expands: true,
      textAlignVertical: TextAlignVertical.top,
      textDirection: _direction,
      keyboardType: TextInputType.multiline,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
      decoration: const InputDecoration(
        border: InputBorder.none,
        contentPadding: EdgeInsets.all(16),
      ),
      onChanged: (text) {
        final direction = detectTextDirection(text);
        if (direction != _direction) setState(() => _direction = direction);
        widget.onChanged?.call(text);
      },
    );
  }
}
