import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';

class FailureView extends StatelessWidget {
  const new({required this.failure, this.onRetry, this.actions = const [], super.key});

  final AppFailure failure;
  final VoidCallback? onRetry;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    // Scrolls so long technical messages never overflow on small screens.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.error, size: 56, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              failure.message(l10n),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ...actions,
                if (onRetry != null)
                  FilledButton.tonal(onPressed: onRetry, child: Text(l10n.actionRetry)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

extension AppFailureSnackBar on BuildContext {
  void showFailure(Object error) {
    final failure = AppFailure.from(error);
    if (failure is CancelledFailure) return;
    ScaffoldMessenger.of(this).showSnackBar(SnackBar(content: Text(failure.message(l10n))));
  }
}
