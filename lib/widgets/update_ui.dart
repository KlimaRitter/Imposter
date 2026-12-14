import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../state/updater.dart';
import 'groovy.dart';

/// Öffnet den APK-Download im Browser; Android installiert danach
/// die neue Version über die alte.
Future<void> openUpdate(BuildContext context, UpdateInfo info) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.l.t('openFailed');
  final hint = context.l.t('updHowTo');
  var ok = false;
  try {
    ok = await launchUrl(
      Uri.parse(info.apkUrl),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {}
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(ok ? hint : failed)));
}

/// Hinweis oben auf der Startseite, sobald eine neue Version da ist.
class UpdateBanner extends StatelessWidget {
  const UpdateBanner({super.key});

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return const SizedBox.shrink();
    final s = AppScope.of(context);
    final info = s.updater.available;
    final show = s.updater.showBanner && info != null;
    final tt = Theme.of(context).textTheme;

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: !show
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: Groovy.cream,
                  borderRadius: BorderRadius.circular(28),
                ),
                padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 8, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            gradient: Groovy.sunset,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.system_update_alt_rounded,
                            color: Groovy.plum,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l.t('updAvailable'),
                                style: tt.titleMedium?.copyWith(
                                  color: Groovy.plum,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.l.t('updBody', {'v': info.build}),
                                style: tt.bodyMedium?.copyWith(
                                  color: Groovy.plum.withValues(alpha: 0.75),
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: Groovy.night,
                          ),
                          onPressed: s.dismissUpdate,
                          child: Text(context.l.t('later')),
                        ),
                        const SizedBox(width: 4),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Groovy.night,
                            foregroundColor: Groovy.cream,
                            minimumSize: const Size(64, 44),
                          ),
                          onPressed: () => openUpdate(context, info),
                          icon: const Icon(Icons.download_rounded, size: 20),
                          label: Text(context.l.t('updDownload')),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Abschnitt „App“ in den Einstellungen: Version und Update-Suche.
class UpdateSection extends StatelessWidget {
  const UpdateSection({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final u = s.updater;
    final l = context.l;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final version = u.isDevBuild
        ? l.t('devBuild')
        : l.t('versionLabel', {'v': u.currentBuild});

    final (IconData icon, Color color, String text)? line = switch (u.status) {
      UpdateStatus.upToDate => (
        Icons.check_circle_rounded,
        Groovy.teal,
        l.t('upToDate'),
      ),
      UpdateStatus.failed => (
        Icons.wifi_off_rounded,
        cs.error,
        l.t('updFailed'),
      ),
      UpdateStatus.available => (
        Icons.new_releases_rounded,
        Groovy.yellow,
        '${l.t('updAvailable')} · ${l.t('versionLabel', {'v': u.available!.build})}',
      ),
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.t('appSection'), style: tt.titleSmall),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Groovy.petrolHigh,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.info_outline_rounded, size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: Text(version, style: tt.titleMedium)),
                  if (u.status == UpdateStatus.available)
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(64, 40),
                      ),
                      onPressed: () => openUpdate(context, u.available!),
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: Text(l.t('updDownload')),
                    )
                  else
                    TextButton(
                      onPressed: u.status == UpdateStatus.checking
                          ? null
                          : () => u.check(),
                      child: u.status == UpdateStatus.checking
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(l.t('checking')),
                              ],
                            )
                          : Text(l.t('checkUpdates')),
                    ),
                ],
              ),
              if (line != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(line.$1, size: 18, color: line.$2),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        line.$3,
                        style: tt.bodyMedium?.copyWith(color: line.$2),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
