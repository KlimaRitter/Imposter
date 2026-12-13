import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'discussion_screen.dart';

/// Das Handy wird herumgereicht. Jede Person hält die Karte gedrückt,
/// um ihre Rolle zu sehen – loslassen versteckt sie sofort wieder.
class PassScreen extends StatefulWidget {
  const PassScreen({super.key});

  @override
  State<PassScreen> createState() => _PassScreenState();
}

class _PassScreenState extends State<PassScreen> {
  int _index = 0;
  bool _holding = false;
  bool _seen = false;

  Round get _round => AppScope.read(context).round!;

  void _down() {
    HapticFeedback.lightImpact();
    setState(() {
      _holding = true;
      _seen = true;
    });
  }

  void _up() {
    if (!_holding) return;
    setState(() => _holding = false);
  }

  void _next() {
    HapticFeedback.selectionClick();
    if (_index < _round.players.length - 1) {
      setState(() {
        _index++;
        _seen = false;
        _holding = false;
      });
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DiscussionScreen()),
      );
    }
  }

  Future<bool> _confirmAbort() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.logout_rounded),
        title: Text(context.l.t('abortQ')),
        content: Text(context.l.t('abortBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l.t('keepPlaying')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l.t('quit')),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final r = _round;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final n = r.players.length;
    final name = r.players[_index];
    final isLast = _index == n - 1;
    final imp = r.isImposter(_index);

    // Farben der Karte: neutral → Rolle.
    final cardColor = !_holding
        ? cs.surfaceContainerHigh
        : (imp ? cs.errorContainer : cs.primary);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (await _confirmAbort()) nav.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: context.l.t('cancelRound'),
            icon: const Icon(Icons.close_rounded),
            onPressed: () async {
              final nav = Navigator.of(context);
              if (await _confirmAbort()) nav.pop();
            },
          ),
          titleSpacing: 0,
          title: Padding(
            padding: const EdgeInsets.only(right: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l.t('playerXofN', {'i': _index + 1, 'n': n}),
                  style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: (_index + (_seen ? 1 : 0)) / n),
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, _) => LinearProgressIndicator(
                    value: v,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                Expanded(
                  child: Semantics(
                    button: true,
                    label: context.l.t('holdLabel'),
                    child: Listener(
                      onPointerDown: (_) => _down(),
                      onPointerUp: (_) => _up(),
                      onPointerCancel: (_) => _up(),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(
                            _holding ? 40 : 32,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          switchInCurve: Curves.easeOutCubic,
                          transitionBuilder: (c, a) => FadeTransition(
                            opacity: a,
                            child: ScaleTransition(
                              scale: Tween(begin: 0.94, end: 1.0).animate(a),
                              child: c,
                            ),
                          ),
                          child: _holding
                              ? _RoleFace(
                                  key: ValueKey('role$_index'),
                                  round: r,
                                  imposter: imp,
                                )
                              : _PassFace(
                                  key: ValueKey('pass$_index'),
                                  name: name,
                                  seen: _seen,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _seen
                      ? SizedBox(
                          key: const ValueKey('next'),
                          width: double.infinity,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(64, 60),
                            ),
                            onPressed: _holding ? null : _next,
                            icon: Icon(
                              isLast
                                  ? Icons.forum_rounded
                                  : Icons.arrow_forward_rounded,
                            ),
                            label: Text(
                              isLast
                                  ? context.l.t('allReady')
                                  : context.l.t('passTo', {
                                      'name': r.players[_index + 1],
                                    }),
                            ),
                          ),
                        )
                      : SizedBox(
                          key: const ValueKey('hint'),
                          height: 60,
                          child: Center(
                            child: Text(
                              context.l.t('onlyLook', {'name': name}),
                              style: tt.bodyLarge?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PassFace extends StatelessWidget {
  const _PassFace({super.key, required this.name, required this.seen});

  final String name;
  final bool seen;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final (bg, fg) = avatarColors(name, cs);

    return LayoutBuilder(
      builder: (context, c) {
        final compact = c.maxHeight < 460;
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Transform.rotate(
                angle: -0.1,
                child: Container(
                  width: compact ? 84 : 112,
                  height: compact ? 84 : 112,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(compact ? 30 : 40),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    context.initial(name),
                    style: TextStyle(
                      fontSize: compact ? 36 : 48,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ),
              ),
              SizedBox(height: compact ? 20 : 32),
              Text(
                seen ? context.l.t('seenQ') : context.l.t('giveTo'),
                style: tt.titleMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  name,
                  style: tt.displayMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: context.ls(-1.5),
                    color: cs.onSurface,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: cs.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.fingerprint_rounded,
                  size: 40,
                  color: cs.onPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                seen ? context.l.t('holdAgain') : context.l.t('holdToReveal'),
                textAlign: TextAlign.center,
                style: tt.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                context.l.t('releaseHides'),
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              SizedBox(height: compact ? 4 : 12),
            ],
          ),
        );
      },
    );
  }
}

class _RoleFace extends StatelessWidget {
  const _RoleFace({super.key, required this.round, required this.imposter});

  final Round round;
  final bool imposter;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final fg = imposter ? cs.onErrorContainer : cs.onPrimary;
    final deco = imposter
        ? cs.error.withValues(alpha: 0.07)
        : cs.onPrimary.withValues(alpha: 0.07);

    return Stack(
      children: [
        Positioned(
          top: -140,
          right: -150,
          child: _Blob(size: 360, color: deco, angle: 0.3),
        ),
        Positioned(
          bottom: -110,
          left: -90,
          child: _Blob(size: 240, color: deco, angle: -0.2),
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: imposter
                  ? [
                      Transform.rotate(
                        angle: 0.14,
                        child: Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            color: cs.error,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Icon(
                            Icons.theater_comedy_rounded,
                            size: 46,
                            color: cs.onError,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        context.l.t('pssst'),
                        style: tt.labelLarge?.copyWith(
                          letterSpacing: context.ls(1.6),
                          color: cs.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.l.t('youAreImposter'),
                        textAlign: TextAlign.center,
                        style: tt.displaySmall?.copyWith(
                          color: fg,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (round.showHint)
                        _Pill(
                          icon: Icons.lightbulb_outline_rounded,
                          text: context.l.t('hintLabel', {
                            'cat': round.category.name,
                          }),
                          bg: cs.surface,
                          fg: cs.error,
                        )
                      else
                        Text(
                          context.l.t('noHint'),
                          style: tt.bodyLarge?.copyWith(color: fg),
                        ),
                      const SizedBox(height: 20),
                      Text(
                        context.l.t('impTip'),
                        textAlign: TextAlign.center,
                        style: tt.bodyLarge?.copyWith(
                          color: fg.withValues(alpha: 0.85),
                          height: 1.4,
                        ),
                      ),
                    ]
                  : [
                      Text(
                        context.l.t('yourWord'),
                        style: tt.labelLarge?.copyWith(
                          letterSpacing: context.ls(1.6),
                          color: fg.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          round.word,
                          style: tt.displayLarge?.copyWith(
                            color: fg,
                            fontWeight: FontWeight.w800,
                            letterSpacing: context.ls(-2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _Pill(
                        icon: Icons.sell_outlined,
                        text: round.category.name,
                        bg: fg.withValues(alpha: 0.18),
                        fg: fg,
                      ),
                      const SizedBox(height: 28),
                      Text(
                        context.l.t('keepSecret'),
                        textAlign: TextAlign.center,
                        style: tt.bodyLarge?.copyWith(
                          color: fg.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.text,
    required this.bg,
    required this.fg,
  });
  final IconData icon;
  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: fg, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color, required this.angle});
  final double size;
  final Color color;
  final double angle;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: angle,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size / 3),
      ),
    ),
  );
}
