import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings/device_prefs.dart';
import '../../../l10n/app_localizations.dart';

/// Language and colour, kept on this device only.
class DeviceSettings extends ConsumerWidget {
  const DeviceSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final prefs = ref.watch(devicePrefsProvider);
    final controller = ref.read(devicePrefsProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            l.settingsDeviceHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.translate),
          title: Text(l.languageLabel),
          subtitle: Text(_languageName(l, prefs.language)),
          trailing: const Icon(Icons.edit_outlined),
          onTap: () async {
            final choice = await showDialog<_LanguageChoice>(
              context: context,
              builder: (_) => _LanguageDialog(current: prefs.language),
            );
            if (choice != null) await controller.setLanguage(choice.language);
          },
        ),
        ListTile(
          leading: const Icon(Icons.palette_outlined),
          title: Text(l.colorLabel),
          subtitle: Text(_paletteName(l, prefs.palette)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(68, 0, 16, 8),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final p in AppPalette.values)
                _Swatch(
                  palette: p,
                  name: _paletteName(l, p),
                  selected: p == prefs.palette,
                  onTap: () => controller.setPalette(p),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Each language in its own language, so anyone can find theirs.
const _languageNames = {'en': 'English', 'de': 'Deutsch'};

String _languageName(AppLocalizations l, String? language) =>
    language == null ? l.languageDevice : _languageNames[language]!;

String _paletteName(AppLocalizations l, AppPalette p) => switch (p) {
  AppPalette.teal => l.paletteTeal,
  AppPalette.blue => l.paletteBlue,
  AppPalette.violet => l.paletteViolet,
  AppPalette.orange => l.paletteOrange,
};

/// A dialog result: null [language] means "follow the device".
class _LanguageChoice {
  const _LanguageChoice(this.language);

  final String? language;
}

class _LanguageDialog extends StatelessWidget {
  const _LanguageDialog({required this.current});

  final String? current;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final primary = Theme.of(context).colorScheme.primary;
    return SimpleDialog(
      title: Text(l.languageLabel),
      children: [
        for (final language in [null, ...appLanguages])
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            title: Text(_languageName(l, language)),
            trailing: language == current
                ? Icon(Icons.check, color: primary)
                : null,
            selected: language == current,
            onTap: () => Navigator.pop(context, _LanguageChoice(language)),
          ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.palette,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final AppPalette palette;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = ColorScheme.fromSeed(
      seedColor: palette.seed,
      brightness: theme.brightness,
    );
    return Tooltip(
      message: name,
      child: Semantics(
        button: true,
        selected: selected,
        label: name,
        child: InkResponse(
          key: ValueKey('palette-${palette.name}'),
          onTap: onTap,
          radius: 28,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.primary,
              border: Border.all(
                color: selected
                    ? theme.colorScheme.onSurface
                    : scheme.primaryContainer,
                width: selected ? 3 : 4,
              ),
            ),
            child: selected
                ? Icon(Icons.check, color: scheme.onPrimary, size: 22)
                : null,
          ),
        ),
      ),
    );
  }
}
