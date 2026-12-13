import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'result_screen.dart';

class DiscussionScreen extends StatefulWidget {
  const DiscussionScreen({super.key});

  @override
  State<DiscussionScreen> createState() => _DiscussionScreenState();
}

class _DiscussionScreenState extends State<DiscussionScreen>
    with SingleTickerProviderStateMixin {
  AnimationController? _timer;
  int _total = 0;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable().catchError((_) {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timer != null || _total != 0) return;
    _total = AppScope.read(context).timerSeconds;
    if (_total > 0) {
      _timer =
          AnimationController(
              vsync: this,
              duration: Duration(seconds: _total),
            )
            ..addStatusListener((st) {
              if (st == AnimationStatus.completed) {
                HapticFeedback.heavyImpact();
                setState(() => _done = true);
              }
            })
            ..forward();
    }
  }

  @override
  void dispose() {
    _timer?.dispose();
    WakelockPlus.disable().catchError((_) {});
    super.dispose();
  }

  void _togglePause() {
    final t = _timer;
    if (t == null) return;
    HapticFeedback.selectionClick();
    setState(() => t.isAnimating ? t.stop() : t.forward());
  }

  void _restart() {
    HapticFeedback.selectionClick();
    setState(() => _done = false);
    _timer?.forward(from: 0);
  }

  void _reveal() {
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const ResultScreen()));
  }

  Future<void> _close() async {
    final nav = Navigator.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.logout_rounded),
        title: Text(context.l.t('endQ')),
        content: Text(context.l.t('endBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l.t('keepPlaying')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l.t('end')),
          ),
        ],
      ),
    );
    if (ok ?? false) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final r = AppScope.read(context).round!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final starter = r.players[r.starter];
    final (sbg, sfg) = avatarColors(starter, cs);
    final order = r.speakingOrder;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: context.l.t('endRound'),
            icon: const Icon(Icons.close_rounded),
            onPressed: _close,
          ),
          centerTitle: true,
          title: Text(context.l.t('discussion')),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    Center(child: _timerView(cs, tt)),
                    const SizedBox(height: 20),
                    Center(
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.fromLTRB(6, 0, 16, 0),
                        decoration: BoxDecoration(
                          color: sbg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: cs.surface,
                              child: Text(
                                context.initial(starter),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: sfg,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                context.l.t('starts', {'name': starter}),
                                overflow: TextOverflow.ellipsis,
                                style: tt.titleSmall?.copyWith(
                                  color: sfg,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l.t('order'),
                              style: tt.titleSmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 6),
                            LayoutBuilder(
                              builder: (context, c) {
                                final w = (c.maxWidth - 12) / 2;
                                return Wrap(
                                  spacing: 12,
                                  children: [
                                    for (var i = 0; i < order.length; i++)
                                      SizedBox(
                                        width: w,
                                        height: 40,
                                        child: Row(
                                          children: [
                                            SizedBox(
                                              width: 28,
                                              child: Text(
                                                '${i + 1}',
                                                style: tt.labelLarge?.copyWith(
                                                  color: cs.primary,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                order[i],
                                                overflow: TextOverflow.ellipsis,
                                                style: tt.bodyLarge?.copyWith(
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        context.l.t('discussTip'),
                        textAlign: TextAlign.center,
                        style: tt.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    if (_timer != null) ...[
                      SizedBox(
                        width: 60,
                        height: 60,
                        child: IconButton.filledTonal(
                          tooltip: _done
                              ? context.l.t('restartTimer')
                              : (_timer!.isAnimating
                                    ? context.l.t('pause')
                                    : context.l.t('resume')),
                          style: IconButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onPressed: _done ? _restart : _togglePause,
                          icon: Icon(
                            _done
                                ? Icons.replay_rounded
                                : (_timer!.isAnimating
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded),
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(64, 60),
                        ),
                        onPressed: _reveal,
                        icon: const Icon(Icons.visibility_rounded),
                        label: Text(context.l.t('revealImposter')),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _timerView(ColorScheme cs, TextTheme tt) {
    final t = _timer;
    const size = 232.0;

    if (t == null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.forum_rounded, size: 56, color: cs.onPrimaryContainer),
            const SizedBox(height: 8),
            Text(
              context.l.t('noLimit'),
              style: tt.titleMedium?.copyWith(color: cs.onPrimaryContainer),
            ),
          ],
        ),
      );
    }

    return AnimatedBuilder(
      animation: t,
      builder: (context, _) {
        final left = (_total * (1 - t.value)).ceil();
        final mm = left ~/ 60;
        final ss = (left % 60).toString().padLeft(2, '0');
        final warn = left <= 10 && !_done;
        final ringColor = _done || warn ? cs.error : cs.primary;

        return Semantics(
          label: _done
              ? context.l.t('timeUpLabel')
              : context.l.t('timeLeftLabel', {'m': mm, 's': ss}),
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: 1 - t.value,
                    strokeWidth: 14,
                    strokeCap: StrokeCap.round,
                    color: ringColor,
                    backgroundColor: _done
                        ? cs.errorContainer
                        : cs.primaryContainer,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _done ? context.l.t('timeUp') : '$mm:$ss',
                      style: tt.displayMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: context.ls(-2),
                        color: _done ? cs.error : cs.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      _done
                          ? context.l.t('voteNow')
                          : (t.isAnimating
                                ? context.l.t('ofTotal', {
                                    't': '${_total ~/ 60}:00',
                                  })
                                : context.l.t('paused')),
                      style: tt.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
