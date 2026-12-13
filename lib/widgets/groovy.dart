import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Farbpalette „Groovy Seventies“.
abstract final class Groovy {
  static const petrol = Color(0xFF0B3D40); // Grund
  static const petrolCard = Color(0xFF0F5457); // Karten
  static const petrolHigh = Color(0xFF156264);
  static const cream = Color(0xFFFFF1DC); // Schrift auf Dunkel
  static const creamMuted = Color(0xFFBFDCD8);
  static const plum = Color(0xFF2A1236); // Schrift auf Hell
  static const night = Color(0xFF3B1F6B);
  static const yellow = Color(0xFFF9C74F);
  static const orange = Color(0xFFF3722C);
  static const pink = Color(0xFFE0457B);
  static const purple = Color(0xFF8E44D6);
  static const teal = Color(0xFF2EC4B6);
  static const lilac = Color(0xFFB892FF);
  static const grape = Color(0xFF6A2FB8);
  static const magenta = Color(0xFFB5288F);

  /// Regenbogen von innen nach außen.
  static const rainbow = [yellow, orange, pink, purple, teal];

  /// Verlauf der Haupt-Buttons.
  static const sunset = LinearGradient(colors: [yellow, orange, pink]);

  /// Verlauf der Kategorien-Karte.
  static const berry = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [grape, magenta],
  );

  /// Avatarfarben: stabil je Name.
  static Color avatar(String name) {
    const c = [yellow, orange, pink, teal, lilac];
    final h = name.codeUnits.fold<int>(0, (a, x) => (a * 31 + x) & 0x7fffffff);
    return c[h % c.length];
  }
}

/// Konzentrische Regenbogen-Bögen um eine Ecke – oben rechts auf der Startseite.
class RainbowArcs extends StatelessWidget {
  const RainbowArcs({super.key, this.size = 210, this.band = 34});

  final double size;
  final double band;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return IgnorePointer(
      child: CustomPaint(
        size: Size.square(size),
        painter: _ArcsPainter(band: band, fromLeft: rtl),
      ),
    );
  }
}

class _ArcsPainter extends CustomPainter {
  _ArcsPainter({required this.band, required this.fromLeft});
  final double band;
  final bool fromLeft;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(fromLeft ? 0 : size.width, 0);
    // Von außen nach innen malen, damit die inneren Bänder oben liegen.
    for (var i = Groovy.rainbow.length - 1; i >= 0; i--) {
      final r = band * (i + 2);
      canvas.drawCircle(center, r, Paint()..color = Groovy.rainbow[i]);
    }
    canvas.drawCircle(center, band, Paint()..color = Groovy.yellow);
  }

  @override
  bool shouldRepaint(_ArcsPainter old) =>
      old.band != band || old.fromLeft != fromLeft;
}

/// Retro-Sonne mit horizontalen Streifen in der unteren Hälfte.
class StripedSun extends StatelessWidget {
  const StripedSun({super.key, this.size = 260});
  final double size;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(size: Size.square(size), painter: _SunPainter()),
  );
}

class _SunPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final circle = Path()..addOval(rect);
    // Lücken: wachsen nach unten, wie bei klassischen 70er-Sonnen.
    final gaps = Path();
    const bands = [(0.52, 0.05), (0.62, 0.06), (0.73, 0.07), (0.85, 0.08)];
    for (final (top, h) in bands) {
      gaps.addRect(
        Rect.fromLTWH(0, size.height * top, size.width, size.height * h),
      );
    }
    final sun = Path.combine(PathOperation.difference, circle, gaps);
    canvas.drawPath(
      sun,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Groovy.yellow, Groovy.orange, Groovy.pink],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_SunPainter old) => false;
}

/// Regenbogen-Ringe, die von einem Punkt unterhalb der Mitte ausstrahlen.
class RainbowRings extends StatelessWidget {
  const RainbowRings({super.key, this.band = 26});
  final double band;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(painter: _RingsPainter(band), size: Size.infinite),
  );
}

class _RingsPainter extends CustomPainter {
  _RingsPainter(this.band);
  final double band;

  @override
  void paint(Canvas canvas, Size size) {
    const colors = [Groovy.pink, Groovy.purple, Groovy.teal, Groovy.orange];
    final center = Offset(size.width / 2, size.height * 1.18);
    final maxR = math.sqrt(math.pow(size.width, 2) + math.pow(center.dy, 2));
    final n = (maxR / band).ceil();
    for (var i = n; i >= 0; i--) {
      canvas.drawCircle(
        center,
        band * (i + 1),
        Paint()..color = colors[i % colors.length],
      );
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.band != band;
}

/// Horizontale Streifen am unteren Rand (Wasserspiegelung unter der Sonne).
class HorizonStripes extends StatelessWidget {
  const HorizonStripes({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(painter: _StripesPainter(), size: Size.infinite),
  );
}

class _StripesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Groovy.teal.withValues(alpha: 0.5);
    for (double y = 0; y < size.height; y += 22) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 10), p);
    }
  }

  @override
  bool shouldRepaint(_StripesPainter old) => false;
}

/// Pillen-Button mit Sonnenuntergangs-Verlauf, dem Markenzeichen des Looks.
/// Drückt sich beim Antippen leicht ein.
class GroovyButton extends StatefulWidget {
  const GroovyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon = false,
    this.gradient = Groovy.sunset,
    this.solid,
    this.foreground = Groovy.plum,
    this.outline,
  });

  final String label;
  final IconData? icon;
  final bool trailingIcon;
  final VoidCallback? onPressed;
  final Gradient gradient;
  final Color? solid;
  final Color foreground;
  final Color? outline;

  @override
  State<GroovyButton> createState() => _GroovyButtonState();
}

class _GroovyButtonState extends State<GroovyButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final fg = enabled
        ? widget.foreground
        : Groovy.cream.withValues(alpha: 0.45);
    final icon = widget.icon == null
        ? null
        : Icon(widget.icon, size: 24, color: fg);
    final text = Flexible(
      child: Text(
        widget.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontSize: 18, fontWeight: FontWeight.w800, color: fg),
      ),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: enabled && widget.solid == null ? widget.gradient : null,
            color: !enabled
                ? Groovy.cream.withValues(alpha: 0.1)
                : widget.solid,
            border: widget.outline == null
                ? null
                : Border.all(color: widget.outline!, width: 3),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: widget.onPressed,
              onHighlightChanged: (v) => setState(() => _down = v),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null && !widget.trailingIcon) ...[
                      icon,
                      const SizedBox(width: 10),
                    ],
                    text,
                    if (icon != null && widget.trailingIcon) ...[
                      const SizedBox(width: 10),
                      icon,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
