import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings/device_prefs.dart';
import '../../../l10n/app_localizations.dart';
import '../../cleaning/application/cleaning_notifications.dart';

/// Language, colour and notifications, kept on this device only.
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
          subtitle: Text(switch (prefs.language) {
            final String language => _languageName(language),
            null => l.languageDevice(_languageName(deviceLanguage())),
          }),
          trailing: const Icon(Icons.edit_outlined),
          onTap: () async {
            final choice = await showDialog<(String?,)>(
              context: context,
              builder: (_) => _LanguageDialog(current: prefs.language),
            );
            if (choice != null) await controller.setLanguage(choice.$1);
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
        const NotificationsTile(),
      ],
    );
  }
}

/// Putzplan notifications on or off. Turning them on asks the OS or the
/// browser; a no shows a hint right below (no snackbar).
class NotificationsTile extends ConsumerStatefulWidget {
  const NotificationsTile({super.key});

  @override
  ConsumerState<NotificationsTile> createState() => _NotificationsTileState();
}

class _NotificationsTileState extends ConsumerState<NotificationsTile> {
  bool _busy = false;
  bool _denied = false;

  Future<void> _toggle(bool on) async {
    setState(() {
      _busy = true;
      _denied = false;
    });
    final service = ref.read(cleaningNotificationsProvider);
    var allowed = true;
    try {
      if (on) {
        allowed = await service.enable();
      } else {
        await service.disable();
      }
    } on Object {
      allowed = !on;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _denied = !allowed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final on = ref.watch(devicePrefsProvider.select((p) => p.notifications));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: const ValueKey('notifications-switch'),
          secondary: const Icon(Icons.notifications_outlined),
          title: Text(l.notifySetting),
          subtitle: Text(kIsWeb ? l.notifySettingHintWeb : l.notifySettingHint),
          value: on,
          onChanged: _busy ? null : _toggle,
        ),
        if (_denied)
          Padding(
            padding: const EdgeInsets.fromLTRB(72, 0, 16, 8),
            child: Text(
              l.notifyDenied,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }
}

/// Each language in its own language, so anyone can find theirs.
const _languageNames = {'en': 'English', 'de': 'Deutsch'};

String _languageName(String language) => _languageNames[language]!;

String _paletteName(AppLocalizations l, AppPalette p) => switch (p) {
  AppPalette.teal => l.paletteTeal,
  AppPalette.blue => l.paletteBlue,
  AppPalette.violet => l.paletteViolet,
  AppPalette.pink => l.palettePink,
  AppPalette.coral => l.paletteCoral,
};

class _LanguageDialog extends StatelessWidget {
  const _LanguageDialog({required this.current});

  /// Null: the device's language.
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
            title: Text(
              language == null
                  ? l.languageDevice(_languageName(deviceLanguage()))
                  : _languageName(language),
            ),
            trailing: language == current
                ? Icon(Icons.check, color: primary)
                : null,
            selected: language == current,
            onTap: () => Navigator.pop(context, (language,)),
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
