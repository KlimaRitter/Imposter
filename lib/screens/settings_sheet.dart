import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../widgets/update_ui.dart';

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

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.t('settings'), style: tt.headlineMedium),
            const SizedBox(height: 20),

            // ---- Sprache ----------------------------------------------------
            Text(l.t('language'), style: tt.titleSmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  avatar: Icon(
                    Icons.language_rounded,
                    size: 18,
                    color: s.languageOverride == null
                        ? const Color(0xFF5A1F8F)
                        : null,
                  ),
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
            if (!kIsWeb) ...[
              const SizedBox(height: 28),
              const UpdateSection(),
            ],
          ],
        ),
      ),
    );
  }
}
