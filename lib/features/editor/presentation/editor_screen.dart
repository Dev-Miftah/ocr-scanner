import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/app/routes.dart';
import 'package:ocr_scanner/core/errors/error_reporter.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/core/widgets/empty_state.dart';
import 'package:ocr_scanner/core/widgets/failure_view.dart';
import 'package:ocr_scanner/features/editor/data/page_render_service.dart';
import 'package:ocr_scanner/features/editor/presentation/widgets/filter_sheet.dart';
import 'package:ocr_scanner/features/editor/presentation/widgets/page_preview.dart';
import 'package:ocr_scanner/features/editor/presentation/widgets/page_strip.dart';
import 'package:ocr_scanner/features/scanner/domain/scan_page.dart';
import 'package:ocr_scanner/features/scanner/presentation/page_source_picker.dart';
import 'package:ocr_scanner/features/scanner/presentation/scan_session_controller.dart';

class EditorScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  final _pageController = PageController();
  var _index = 0;
  var _rendering = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  ScanSessionController get _session => ref.read(scanSessionControllerProvider.notifier);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(scanSessionControllerProvider);
    final pages = session.pages;
    ref.listen(scanSessionControllerProvider.select((s) => s.failure), (_, failure) {
      if (failure == null) return;
      context.showFailure(failure);
      _session.clearFailure();
    });

    final index = pages.isEmpty ? 0 : _index.clamp(0, pages.length - 1);
    final current = pages.isEmpty ? null : pages[index];

    return PopScope(
      canPop: pages.isEmpty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) {
          unawaited(_session.clear());
        } else if (await _confirmDiscard() && context.mounted) {
          await _session.clear();
          if (context.mounted) Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.editorTitle(pages.length)),
          bottom: session.isBusy
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(4),
                  child: LinearProgressIndicator(),
                )
              : null,
          actions: [
            if (current != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: FilledButton.icon(
                  onPressed: _rendering ? null : () => _recognize(current),
                  icon: _rendering
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(AppIcons.recognize),
                  label: Text(l10n.editorRecognize),
                ),
              ),
          ],
        ),
        body: pages.isEmpty
            ? _EmptyBody(busy: session.isBusy, onAdd: _addPages)
            : Column(
                children: [
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: pages.length,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.all(16),
                        child: Semantics(
                          label: l10n.editorPageLabel(i + 1),
                          image: true,
                          child: PagePreview(
                            key: ValueKey(pages[i].id),
                            page: pages[i],
                            maxDimension: 1600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  PageStrip(
                    pages: pages,
                    selectedIndex: index,
                    busy: session.isBusy,
                    onSelect: _jumpTo,
                    onAdd: _addPages,
                    onReorder: (from, to) {
                      _session.reorder(from, to);
                      if (from == index) _jumpTo(to);
                    },
                  ),
                ],
              ),
        bottomNavigationBar: current == null
            ? null
            : _Toolbar(
                onCrop: () => context.push(AppRoutes.crop, extra: current.id),
                onRotate: () => _session.rotate(current.id),
                onFilter: () => showFilterSheet(context, current),
                onDelete: () => _delete(current),
              ),
      ),
    );
  }

  void _jumpTo(int index) {
    setState(() => _index = index);
    if (_pageController.hasClients) _pageController.jumpToPage(index);
  }

  Future<void> _addPages() async {
    final source = await showPageSourceSheet(context);
    if (source == null || !mounted) return;
    if (source == PageSource.camera) {
      await context.push(AppRoutes.scan, extra: true);
      return;
    }
    final paths = await pickPageFiles(source);
    if (paths.isNotEmpty) unawaited(_session.importFiles(paths));
  }

  Future<void> _recognize(ScanPage page) async {
    setState(() => _rendering = true);
    try {
      final path = await ref.read(pageRenderServiceProvider).renderToFile(page);
      if (mounted) await context.push(AppRoutes.quickOcr, extra: path);
    } on Object catch (e, stack) {
      reportError(e, stack, context: 'while rendering page ${page.id} for OCR');
      if (mounted) context.showFailure(e);
    } finally {
      if (mounted) setState(() => _rendering = false);
    }
  }

  Future<void> _delete(ScanPage page) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.editorDeletePageTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await _session.remove(page.id);
  }

  Future<bool> _confirmDiscard() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.editorDiscardTitle),
        content: Text(l10n.editorDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.actionDiscard),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }
}

class _EmptyBody extends StatelessWidget {
  const new({required this.busy, required this.onAdd});

  final bool busy;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (busy) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(l10n.editorProcessing),
          ],
        ),
      );
    }
    return EmptyState(
      icon: AppIcons.addPage,
      title: l10n.editorEmptyTitle,
      message: l10n.editorEmptyBody,
      action: FilledButton.icon(
        onPressed: onAdd,
        icon: const Icon(AppIcons.add),
        label: Text(l10n.editorAddPage),
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const new({
    required this.onCrop,
    required this.onRotate,
    required this.onFilter,
    required this.onDelete,
  });

  final VoidCallback onCrop;
  final VoidCallback onRotate;
  final VoidCallback onFilter;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget action(IconData icon, String label, VoidCallback onPressed) => Expanded(
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon),
              const SizedBox(height: 4),
              Text(label, style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
        ),
      ),
    );

    return BottomAppBar(
      height: 72,
      padding: EdgeInsets.zero,
      child: Row(
        children: [
          action(AppIcons.crop, l10n.editorCrop, onCrop),
          action(AppIcons.rotate, l10n.editorRotate, onRotate),
          action(AppIcons.imageFilter, l10n.editorFilter, onFilter),
          action(AppIcons.delete, l10n.actionDelete, onDelete),
        ],
      ),
    );
  }
}
