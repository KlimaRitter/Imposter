import 'package:material_ui/material_ui.dart';

/// Gefüllte Karte mit optionaler Überschrift – der Grundbaustein der Startseite.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.title,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final String? title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Card(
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
                      Expanded(child: Text(title!, style: tt.titleMedium)),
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
