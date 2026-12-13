import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/app/design_tokens.dart';
import 'package:ocr_scanner/app/routes.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/core/widgets/app_logo.dart';
import 'package:ocr_scanner/core/widgets/empty_state.dart';
import 'package:ocr_scanner/features/library/domain/document.dart';
import 'package:ocr_scanner/features/library/domain/history_filter.dart';
import 'package:ocr_scanner/features/library/presentation/delete_document.dart';
import 'package:ocr_scanner/features/library/presentation/document_labels.dart';
import 'package:ocr_scanner/features/library/presentation/library_controller.dart';
import 'package:ocr_scanner/features/library/presentation/widgets/date_filter_sheet.dart';
import 'package:ocr_scanner/features/library/presentation/widgets/document_card.dart';
import 'package:ocr_scanner/features/library/presentation/widgets/quick_actions.dart';
import 'package:ocr_scanner/features/scanner/presentation/page_source_picker.dart';
import 'package:ocr_scanner/features/scanner/presentation/scan_session_controller.dart';
import 'package:ocr_scanner/features/settings/presentation/settings_controller.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const new({this.showCamera, super.key});

  // Overrides the platform camera check; for tests.
  final bool? showCamera;

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  static const _fabClearance = 96.0;
  static const _skeletonCount = 3;

  final _search = TextEditingController();

  // A dismissed card must leave the tree at once, before the database stream catches up.
  final _dismissed = <String>{};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final summaries = ref.watch(documentSummariesProvider);
    final filter = ref.watch(libraryFilterProvider);
    final visible = summaries.value == null
        ? null
        : [
            for (final s in summaries.value!)
              if (!_dismissed.contains(s.id)) s,
          ];
    final hasDocuments = filter.isActive || (visible?.isNotEmpty ?? true);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _newScan,
        icon: const Icon(AppIcons.add),
        label: Text(l10n.actionNewScan),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            centerTitle: false,
            titleSpacing: Insets.lg,
            title: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Insets.md,
              children: [
                const AppLogo(),
                Flexible(
                  child: Text(
                    l10n.appTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: l10n.actionLanguages,
                icon: const Icon(AppIcons.languages),
                onPressed: () => context.push(AppRoutes.languages),
              ),
              IconButton(
                tooltip: l10n.actionSettings,
                icon: const Icon(AppIcons.settings),
                onPressed: () => context.push(AppRoutes.settings),
              ),
              const SizedBox(width: Insets.xs),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
            sliver: SliverList.list(
              children: [
                // Collapses while filtering so results sit right under the search box, above
                // the keyboard, instead of below the fold.
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: filter.isActive
                      ? const SizedBox(width: double.infinity)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: Insets.xs),
                            Text(
                              l10n.librarySubtitle,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: Insets.xl),
                            QuickActions(onSelected: _start, showCamera: widget.showCamera),
                            if (hasDocuments) const SizedBox(height: Insets.xl),
                          ],
                        ),
                ),
                if (hasDocuments) ...[
                  Row(
                    spacing: Insets.sm,
                    children: [
                      Expanded(
                        child: SearchBar(
                          controller: _search,
                          hintText: l10n.librarySearchHint,
                          leading: const Icon(AppIcons.search),
                          trailing: [
                            if (filter.query.isNotEmpty)
                              IconButton(
                                tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                                icon: const Icon(AppIcons.clear),
                                onPressed: () {
                                  _search.clear();
                                  _setQuery('');
                                },
                              ),
                          ],
                          onChanged: _setQuery,
                        ),
                      ),
                      _FilterButton(active: filter.date.isActive, onPressed: _pickDate),
                    ],
                  ),
                  if (filter.date.isActive) ...[
                    const SizedBox(height: Insets.md),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: InputChip(
                        avatar: const Icon(AppIcons.calendar, size: 18),
                        label: Text(context.dateFilterLabel(filter.date)),
                        onPressed: _pickDate,
                        onDeleted: () =>
                            ref.read(libraryFilterProvider.notifier).setDate(DateFilter.anyTime),
                      ),
                    ),
                  ],
                  const SizedBox(height: Insets.xl),
                  Text(
                    filter.isActive && visible != null
                        ? l10n.libraryResults(visible.length)
                        : l10n.libraryRecent,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: Insets.md),
                ],
              ],
            ),
          ),
          ..._history(summaries, visible, filter),
          const SliverToBoxAdapter(child: SizedBox(height: _fabClearance)),
        ],
      ),
    );
  }

  List<Widget> _history(
    AsyncValue<List<DocumentSummary>> summaries,
    List<DocumentSummary>? visible,
    HistoryFilter filter,
  ) {
    final l10n = context.l10n;
    switch (summaries) {
      case AsyncValue(hasValue: true) when visible != null:
        if (visible.isEmpty && !filter.isActive) {
          return [
            SliverToBoxAdapter(
              child: EmptyState(
                icon: AppIcons.scan,
                title: l10n.libraryEmptyTitle,
                message: l10n.libraryEmptyBody,
              ),
            ),
          ];
        }
        if (visible.isEmpty) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(Insets.xl),
                child: Text(
                  filter.query.isEmpty
                      ? l10n.libraryFilterEmpty
                      : l10n.librarySearchEmpty(filter.query),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),
          ];
        }
        final lowThreshold = ref.watch(
          settingsControllerProvider.select((s) => s.lowConfidenceThreshold),
        );
        return [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
            sliver: SliverList.separated(
              itemCount: visible.length,
              separatorBuilder: (_, _) => const SizedBox(height: Insets.md),
              itemBuilder: (context, i) {
                final summary = visible[i];
                return Dismissible(
                  key: ValueKey(summary.id),
                  background: const _SwipeBackground(alignment: AlignmentDirectional.centerStart),
                  secondaryBackground: const _SwipeBackground(
                    alignment: AlignmentDirectional.centerEnd,
                  ),
                  onDismissed: (_) => _delete(summary.id),
                  child: DocumentCard(
                    summary: summary,
                    lowThreshold: lowThreshold,
                    onTap: () => context.push(AppRoutes.documentPath(summary.id)),
                    onDelete: () => _delete(summary.id),
                  ),
                );
              },
            ),
          ),
        ];
      case AsyncValue(:final error?):
        return [
          SliverToBoxAdapter(
            child: EmptyState(
              icon: AppIcons.error,
              title: l10n.libraryLoadFailed,
              message: AppFailure.from(error).message(l10n),
              action: FilledButton.tonal(
                onPressed: () => ref.invalidate(documentSummariesProvider),
                child: Text(l10n.actionRetry),
              ),
            ),
          ),
        ];
      default:
        return [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
            sliver: SliverList.separated(
              itemCount: _skeletonCount,
              separatorBuilder: (_, _) => const SizedBox(height: Insets.md),
              itemBuilder: (_, _) => const DocumentCardSkeleton(),
            ),
          ),
        ];
    }
  }

  void _setQuery(String query) => ref
      .read(libraryFilterProvider.notifier)
      .setQuery(query, untitledLabel: context.l10n.documentUntitled('').replaceAll('·', ''));

  Future<void> _pickDate() async {
    // Otherwise the sheet hands focus back to the search field and the keyboard pops up.
    FocusManager.instance.primaryFocus?.unfocus();
    final current = ref.read(libraryFilterProvider).date;
    final picked = await showDateFilterSheet(context, current);
    if (picked != null) ref.read(libraryFilterProvider.notifier).setDate(picked);
  }

  Future<void> _delete(String id) async {
    setState(() => _dismissed.add(id));
    final deleted = await deleteDocumentWithUndo(
      context,
      ref,
      id,
      onUndone: () {
        if (mounted) setState(() => _dismissed.remove(id));
      },
    );
    if (!deleted && mounted) setState(() => _dismissed.remove(id));
  }

  Future<void> _newScan() async {
    final source = await showPageSourceSheet(context);
    if (source != null) await _start(source);
  }

  Future<void> _start(PageSource source) async {
    final session = ref.read(scanSessionControllerProvider.notifier);
    if (source == PageSource.camera) {
      await session.clear();
      if (mounted) await context.push(AppRoutes.scan);
      return;
    }
    final paths = await pickPageFiles(source);
    if (paths.isEmpty || !mounted) return;
    await session.clear();
    unawaited(session.importFiles(paths));
    if (mounted) await context.push(AppRoutes.editor);
  }
}

class _FilterButton extends StatelessWidget {
  const new({required this.active, required this.onPressed});

  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Badge(
      isLabelVisible: active,
      smallSize: 10,
      backgroundColor: scheme.tertiary,
      child: IconButton.filledTonal(
        tooltip: context.l10n.filterByDate,
        iconSize: 22,
        constraints: const BoxConstraints.tightFor(width: 56, height: 56),
        style: IconButton.styleFrom(
          shape: const RoundedRectangleBorder(borderRadius: Radii.card),
          backgroundColor: active ? scheme.primaryContainer : scheme.surfaceContainerHigh,
          foregroundColor: active ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        ),
        icon: const Icon(AppIcons.filter),
        onPressed: onPressed,
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const new({required this.alignment});

  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: Radii.card),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Insets.xl),
        child: Align(
          alignment: alignment,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Insets.sm,
            children: [
              Icon(AppIcons.delete, color: scheme.onErrorContainer),
              Text(
                context.l10n.actionDelete,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: scheme.onErrorContainer),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
