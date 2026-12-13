import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme.dart';

Future<void> showSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = context.l;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final bright = Theme.of(context).brightness;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.t('settings'),
              style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),

            // ---- Sprache ----------------------------------------------------
            Text(l.t('language'), style: tt.titleSmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  avatar: const Icon(Icons.language_rounded, size: 18),
                  label: Text(
                    '${l.t('systemLang')} · ${languageNames[s.systemLanguage]}',
                  ),
                  selected: s.languageOverride == null,
                  showCheckmark: false,
                  onSelected: (_) => s.setLanguage(null),
                ),
                for (final code in supportedLanguages)
                  ChoiceChip(
                    label: Text(
                      languageNames[code]!,
                      // Name immer in der eigenen Schreibrichtung zeigen.
                      textDirection: code == 'ar'
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                    ),
                    selected: s.languageOverride == code,
                    onSelected: (_) => s.setLanguage(code),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l.t('langInfo'),
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 24),

            // ---- Modus ------------------------------------------------------
            Text(l.t('mode'), style: tt.titleSmall),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: const Icon(Icons.brightness_auto_outlined),
                    label: Text(l.t('auto')),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: const Icon(Icons.light_mode_outlined),
                    label: Text(l.t('light')),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: const Icon(Icons.dark_mode_outlined),
                    label: Text(l.t('dark')),
                  ),
                ],
                showSelectedIcon: false,
                selected: {s.themeMode},
                onSelectionChanged: (v) => s.setThemeMode(v.first),
              ),
            ),
            const SizedBox(height: 24),

            // ---- Farbe ------------------------------------------------------
            Text(l.t('color'), style: tt.titleSmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                if (s.dynamicAvailable)
                  _Swatch(
                    label: l.t('wallpaper'),
                    selected: s.accentIndex < 0,
                    onTap: () => s.setAccent(-1),
                    color: cs.primaryContainer,
                    onColor: cs.onPrimaryContainer,
                    child: Icon(
                      Icons.wallpaper_rounded,
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                for (var i = 0; i < accentSeeds.length; i++)
                  Builder(
                    builder: (_) {
                      final sc = buildTheme(
                        null,
                        accentSeeds[i].$2,
                        bright,
                      ).colorScheme;
                      return _Swatch(
                        label: l.t(accentSeeds[i].$1),
                        selected:
                            s.accentIndex == i ||
                            (!s.dynamicAvailable &&
                                s.accentIndex < 0 &&
                                i == 0),
                        onTap: () => s.setAccent(i),
                        color: sc.primary,
                        onColor: sc.onPrimary,
                      );
                    },
                  ),
              ],
            ),
            if (s.dynamicAvailable) ...[
              const SizedBox(height: 16),
              Text(
                l.t('wallpaperInfo'),
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.color,
    required this.onColor,
    this.child,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color color;
  final Color onColor;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: context.l.t('colorLabel', {'name': label}),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 52,
            height: 52,
            padding: EdgeInsets.all(selected ? 4 : 0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? cs.onSurface : Colors.transparent,
                width: 2,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              alignment: Alignment.center,
              child:
                  child ??
                  (selected
                      ? Icon(Icons.check_rounded, color: onColor, size: 22)
                      : null),
            ),
          ),
        ),
      ),
    );
  }
}
