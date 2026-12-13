import 'package:material_ui/material_ui.dart';

/// Gefüllte Karte mit optionaler Überschrift – der Grundbaustein der Startseite.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.title,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.gradient,
    this.color,
  });

  /// Optionaler Verlauf statt der Kartenfarbe (z. B. Kategorien).
  final Gradient? gradient;
  final Color? color;

  final String? title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: gradient == null
            ? (color ?? Theme.of(context).cardTheme.color)
            : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  height: 32,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title!,
                          style: tt.titleMedium?.copyWith(fontSize: 17),
                        ),
                      ),
                      ?trailing,
                    ],
                  ),
                ),
              ),
            child,
          ],
        ),
      ),
    );
  }
}
