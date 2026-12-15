import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../state/share_code.dart';
import '../widgets/groovy.dart';

// ---- Teilen -----------------------------------------------------------------

/// Zeigt den QR-Code einer eigenen Kategorie und bietet den Link an.
Future<void> showShareSheet(
  BuildContext context, {
  required String name,
  required List<String> words,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _ShareSheet(name: name, words: words),
  );
}

class _ShareSheet extends StatelessWidget {
  const _ShareSheet({required this.name, required this.words});

  final String name;
  final List<String> words;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final url = ShareCode.encode(name, words);
    final fitsQr = url.length <= ShareCode.qrLimit;
    final messenger = ScaffoldMessenger.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(name, textAlign: TextAlign.center, style: tt.headlineMedium),
            const SizedBox(height: 4),
            Text(
              l.t('nWords', {'n': words.length}),
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            if (fitsQr)
              _QrCard(data: url)
            else
              _Notice(icon: Icons.qr_code_2_rounded, text: l.t('qrTooBig')),
            const SizedBox(height: 16),
            Text(
              l.t('shareBody'),
              textAlign: TextAlign.center,
              style: tt.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            GroovyButton(
              label: l.t('shareLink'),
              icon: Icons.ios_share_rounded,
              onPressed: () => SharePlus.instance.share(
                ShareParams(
                  text: l.t('shareText', {
                    'name': name,
                    'n': words.length,
                    'url': url,
                  }),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
              icon: const Icon(Icons.link_rounded),
              label: Text(l.t('copyLink')),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: url));
                HapticFeedback.selectionClick();
                messenger
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      persist: false,
                      duration: const Duration(seconds: 2),
                      content: Text(l.t('linkCopied')),
                    ),
                  );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// QR-Code auf cremefarbener Karte: dunkle Module auf hellem Grund
/// liest jede Kamera, auch bei schummrigem Partylicht.
class _QrCard extends StatelessWidget {
  const _QrCard({required this.data});
  final String data;

  @override
  Widget build(BuildContext context) {
    final side = (MediaQuery.sizeOf(context).width - 96).clamp(180.0, 280.0);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Groovy.cream,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Semantics(
        image: true,
        label: 'QR',
        child: QrImageView(
          data: data,
          size: side,
          padding: EdgeInsets.zero,
          errorCorrectionLevel: QrErrorCorrectLevel.L,
          backgroundColor: Groovy.cream,
          eyeStyle: const QrEyeStyle(
            eyeShape: QrEyeShape.square,
            color: Groovy.plum,
          ),
          dataModuleStyle: const QrDataModuleStyle(
            dataModuleShape: QrDataModuleShape.square,
            color: Groovy.plum,
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, color: cs.tertiary),
          const SizedBox(width: 16),
          Expanded(
            child: Text(text, style: tt.bodyMedium?.copyWith(height: 1.4)),
          ),
        ],
      ),
    );
  }
}

// ---- Importieren ------------------------------------------------------------

/// Scannen oder Link einfügen, danach die Vorschau zum Übernehmen.
Future<void> showImportSheet(BuildContext context) async {
  final shared = await showModalBottomSheet<SharedCategory>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const _ImportSheet(),
  );
  if (shared != null && context.mounted) {
    await showImportPreview(context, shared);
  }
}

class _ImportSheet extends StatefulWidget {
  const _ImportSheet();

  @override
  State<_ImportSheet> createState() => _ImportSheetState();
}

class _ImportSheetState extends State<_ImportSheet> {
  final _link = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  void _submit([String? text]) {
    final shared = ShareCode.decode(text ?? _link.text);
    if (shared == null) {
      setState(() => _error = context.l.t('importInvalid'));
      return;
    }
    Navigator.pop(context, shared);
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text ?? '';
    if (!mounted) return;
    _link.text = text;
    _submit(text);
  }

  Future<void> _scan() async {
    final shared = await Navigator.of(context).push<SharedCategory>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const ScanScreen(),
      ),
    );
    if (shared != null && mounted) Navigator.pop(context, shared);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.t('importCategory'), style: tt.headlineMedium),
            const SizedBox(height: 8),
            Text(
              l.t('importBody'),
              style: tt.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            GroovyButton(
              label: l.t('scanCode'),
              icon: Icons.qr_code_scanner_rounded,
              onPressed: _scan,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    l.t('orPaste'),
                    style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _link,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l.t('linkLabel'),
                hintText: '${ShareCode.webUrl}#k=…',
                errorText: _error,
                errorMaxLines: 2,
                suffixIcon: IconButton(
                  tooltip: l.t('paste'),
                  icon: const Icon(Icons.content_paste_rounded),
                  onPressed: _paste,
                ),
              ),
              onChanged: (v) {
                if (_error != null) setState(() => _error = null);
                // Ein eingefügter, vollständiger Link reicht schon.
                if (ShareCode.decode(v) != null) _submit(v);
              },
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vollbild-Kamera, die beim ersten gültigen Imposter-Code zurückkehrt.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _done = false;
  bool _wrongCode = false;
  Timer? _wrongTimer;

  @override
  void dispose() {
    _wrongTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_done) return;
    for (final b in capture.barcodes) {
      final shared = ShareCode.decode(b.rawValue);
      if (shared != null) {
        _done = true;
        HapticFeedback.mediumImpact();
        Navigator.pop(context, shared);
        return;
      }
    }
    // Ein anderer QR-Code: kurz sagen, dass er nicht passt.
    setState(() => _wrongCode = true);
    _wrongTimer?.cancel();
    _wrongTimer = Timer(
      const Duration(seconds: 3),
      () => mounted ? setState(() => _wrongCode = false) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final tt = Theme.of(context).textTheme;
    final side = (MediaQuery.sizeOf(context).shortestSide * 0.7).clamp(
      200.0,
      320.0,
    );

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Groovy.cream,
        leading: IconButton(
          tooltip: l.t('close'),
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(l.t('scanCode')),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error) =>
                _CameraError(onBack: () => Navigator.pop(context)),
          ),
          IgnorePointer(
            child: CustomPaint(painter: _FramePainter(side: side)),
          ),
          Align(
            alignment: const Alignment(0, 0.72),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Container(
                  key: ValueKey(_wrongCode),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: _wrongCode
                        ? Groovy.pink
                        : Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    l.t(_wrongCode ? 'importInvalid' : 'scanHint'),
                    textAlign: TextAlign.center,
                    style: tt.bodyLarge?.copyWith(
                      color: Groovy.cream,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Abgedunkelter Rand mit einem runden Sucher in Regenbogenfarben.
class _FramePainter extends CustomPainter {
  _FramePainter({required this.side});
  final double side;

  @override
  void paint(Canvas canvas, Size size) {
    final hole = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: size.center(const Offset(0, -24)),
        width: side,
        height: side,
      ),
      const Radius.circular(32),
    );
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Offset.zero & size),
        Path()..addRRect(hole),
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.55),
    );
    canvas.drawRRect(
      hole,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..shader = Groovy.sunset.createShader(hole.outerRect),
    );
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.side != side;
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return ColoredBox(
      color: Groovy.petrol,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.no_photography_outlined,
                size: 48,
                color: Groovy.creamMuted,
              ),
              const SizedBox(height: 16),
              Text(
                context.l.t('cameraError'),
                textAlign: TextAlign.center,
                style: tt.bodyLarge?.copyWith(
                  color: Groovy.cream,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.tonal(
                onPressed: onBack,
                child: Text(context.l.t('close')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---- Vorschau ---------------------------------------------------------------

/// Zeigt, was ankommt, und übernimmt es auf Wunsch.
Future<void> showImportPreview(
  BuildContext context,
  SharedCategory shared,
) async {
  final s = AppScope.read(context);
  final messenger = ScaffoldMessenger.of(context);
  final l = context.l;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _PreviewSheet(shared: shared),
  );
  if (ok != true) return;
  final (_, merges) = s.previewImport(shared);
  final added = s.importCategory(shared);
  HapticFeedback.mediumImpact();
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        persist: false,
        duration: const Duration(seconds: 4),
        content: Text(
          merges
              ? l.t('importedMerge', {'n': added, 'name': shared.name})
              : l.t('imported', {'name': shared.name}),
        ),
      ),
    );
}

class _PreviewSheet extends StatelessWidget {
  const _PreviewSheet({required this.shared});
  final SharedCategory shared;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = context.l;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final (fresh, merges) = s.previewImport(shared);
    final nothingNew = merges && fresh == 0;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.62,
      maxChildSize: 0.92,
      builder: (ctx, sc) => Column(
        children: [
          Expanded(
            child: ListView(
              controller: sc,
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              children: [
                Text(
                  l.t('sharedWithYou').toUpperCase(),
                  style: tt.labelLarge?.copyWith(
                    color: cs.tertiary,
                    letterSpacing: context.ls(1.2),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(shared.name, style: tt.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  merges
                      ? l.t(nothingNew ? 'importNothingNew' : 'importMerge', {
                          'name': shared.name,
                          'n': fresh,
                        })
                      : l.t('nWords', {'n': shared.words.length}),
                  style: tt.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final w in shared.words)
                      Chip(
                        label: Text(w),
                        backgroundColor: cs.surfaceContainerHigh,
                        side: BorderSide.none,
                      ),
                  ],
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: nothingNew
                  ? SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonal(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 56),
                        ),
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(l.t('close')),
                      ),
                    )
                  : GroovyButton(
                      label: l.t('importAdd'),
                      icon: Icons.download_done_rounded,
                      onPressed: () => Navigator.pop(context, true),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Auf dem Web kann ein geteilter Link die App öffnen: dann gleich anbieten.
SharedCategory? sharedFromLaunchUrl() =>
    kIsWeb ? ShareCode.decode(Uri.base.toString()) : null;
