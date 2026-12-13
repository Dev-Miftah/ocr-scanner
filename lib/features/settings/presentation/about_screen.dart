import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/core/config/app_config.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'about_screen.g.dart';

@riverpod
Future<PackageInfo> packageInfo(Ref ref) => PackageInfo.fromPlatform();

class AboutScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final version = ref.watch(packageInfoProvider).value?.version ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsAbout)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        children: [
          Icon(AppIcons.scan, size: 72, color: theme.colorScheme.primary),
          const SizedBox(height: 12),
          Text(l10n.appTitle, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
          if (version.isNotEmpty)
            Text(
              l10n.aboutVersion(version),
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.aboutDescription, textAlign: TextAlign.center),
          ),
          ListTile(
            leading: const Icon(AppIcons.code),
            title: Text(l10n.aboutSourceCode),
            subtitle: const Text(AppConfig.repositoryUrl),
            onTap: () =>
                launchUrl(Uri.parse(AppConfig.repositoryUrl), mode: LaunchMode.externalApplication),
          ),
          ListTile(
            leading: const Icon(AppIcons.licence),
            title: Text(l10n.aboutLicences),
            subtitle: const Text(AppConfig.licenseName),
            onTap: () => showLicensePage(
              context: context,
              applicationName: l10n.appTitle,
              applicationVersion: version,
            ),
          ),
        ],
      ),
    );
  }
}
