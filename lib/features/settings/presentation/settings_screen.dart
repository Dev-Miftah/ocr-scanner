import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/app/design_tokens.dart';
import 'package:ocr_scanner/app/routes.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/core/widgets/section_header.dart';
import 'package:ocr_scanner/features/settings/presentation/settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Insets.xl),
        children: [
          SectionHeader(l10n.settingsSectionAppearance),
          _Group(
            children: [
              ListTile(
                leading: const Icon(AppIcons.theme),
                title: Text(l10n.settingsTheme),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: ThemeMode.system, label: Text(l10n.themeSystem)),
                      ButtonSegment(value: ThemeMode.light, label: Text(l10n.themeLight)),
                      ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark)),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (s) => controller.setThemeMode(s.first),
                  ),
                ),
              ),
              SwitchListTile(
                secondary: const Icon(AppIcons.palette),
                title: Text(l10n.settingsDynamicColor),
                subtitle: Text(l10n.settingsDynamicColorSubtitle),
                value: settings.dynamicColor,
                onChanged: (v) => controller.setDynamicColor(enabled: v),
              ),
              ListTile(
                leading: const Icon(AppIcons.languages),
                title: Text(l10n.settingsAppLanguage),
                trailing: DropdownButton<String?>(
                  value: settings.localeCode,
                  underline: const SizedBox.shrink(),
                  icon: const Padding(
                    padding: EdgeInsetsDirectional.only(start: Insets.xs),
                    child: Icon(AppIcons.expand, size: 16),
                  ),
                  items: [
                    DropdownMenuItem(child: Text(l10n.appLanguageSystem)),
                    const DropdownMenuItem(value: 'en', child: Text('English')),
                    const DropdownMenuItem(value: 'bn', child: Text('বাংলা')),
                  ],
                  onChanged: controller.setLocaleCode,
                ),
              ),
            ],
          ),
          const SizedBox(height: Insets.lg),
          _Group(
            children: [
              ListTile(
                leading: const Icon(AppIcons.info),
                title: Text(l10n.settingsAbout),
                trailing: const Icon(AppIcons.forward),
                onTap: () => context.push(AppRoutes.about),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
      child: Card(
        child: Column(
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0) const Divider(indent: Insets.lg, endIndent: Insets.lg),
              child,
            ],
          ],
        ),
      ),
    );
  }
}
