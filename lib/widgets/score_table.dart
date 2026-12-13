import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import 'groovy.dart';

/// Eine Zeile im Punktestand nach der Auflösung.
class StandingRow {
  const StandingRow({
    required this.name,
    required this.total,
    this.delta,
    this.imposter = false,
  });

  final String name;
  final int total;

  /// Punkte dieser Runde; null, solange kein Ergebnis gewählt ist.
  final int? delta;
  final bool imposter;
}

/// Kompakte Tabelle: Platz · Spieler · Runde · Gesamt.
class StandingsTable extends StatelessWidget {
  const StandingsTable({super.key, required this.rows});

  final List<StandingRow> rows;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final head = tt.labelMedium?.copyWith(
      color: Groovy.creamMuted,
      fontWeight: FontWeight.w700,
      letterSpacing: context.ls(0.6),
    );
    final sorted = [...rows]
      ..sort(
        (a, b) => b.total != a.total
            ? b.total.compareTo(a.total)
            : a.name.compareTo(b.name),
      );
    final top = sorted.isEmpty ? 0 : sorted.first.total;

    return Container(
      decoration: BoxDecoration(
        color: Groovy.petrolCard,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                SizedBox(width: 30, child: Text('#', style: head)),
                Expanded(child: Text(context.l.t('colPlayer'), style: head)),
                SizedBox(
                  width: 64,
                  child: Text(
                    context.l.t('colRound'),
                    textAlign: TextAlign.end,
                    style: head,
                  ),
                ),
                SizedBox(
                  width: 72,
                  child: Text(
                    context.l.t('colTotal'),
                    textAlign: TextAlign.end,
                    style: head,
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < sorted.length; i++)
            _StandingLine(
              row: sorted[i],
              rank: _rank(sorted, i),
              leader: top > 0 && sorted[i].total == top,
              striped: i.isEven,
            ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  static int _rank(List<StandingRow> rows, int i) {
    var r = i;
    while (r > 0 && rows[r - 1].total == rows[i].total) {
      r--;
    }
    return r + 1;
  }
}

class _StandingLine extends StatelessWidget {
  const _StandingLine({
    required this.row,
    required this.rank,
    required this.leader,
    required this.striped,
  });

  final StandingRow row;
  final int rank;
  final bool leader;
  final bool striped;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    const tab = [FontFeature.tabularFigures()];
    final d = row.delta;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: striped ? Groovy.cream.withValues(alpha: 0.05) : null,
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: leader
                ? const Icon(
                    Icons.emoji_events_rounded,
                    size: 20,
                    color: Groovy.yellow,
                  )
                : Text(
                    '$rank',
                    style: tt.titleSmall?.copyWith(
                      color: Groovy.creamMuted,
                      fontFeatures: tab,
                    ),
                  ),
          ),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    row.name,
                    overflow: TextOverflow.ellipsis,
                    style: tt.titleMedium,
                  ),
                ),
                if (row.imposter) ...[
                  const SizedBox(width: 8),
                  Tooltip(
                    message: context.l.t('legendImp'),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Groovy.pink,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.theater_comedy_rounded,
                        size: 14,
                        color: Groovy.plum,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(
            width: 64,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (c, a) => FadeTransition(
                opacity: a,
                child: ScaleTransition(scale: a, child: c),
              ),
              child: Align(
                key: ValueKey(d),
                alignment: AlignmentDirectional.centerEnd,
                child: d == null
                    ? Text(
                        '–',
                        style: tt.titleMedium?.copyWith(
                          color: Groovy.creamMuted,
                        ),
                      )
                    : Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: d > 0
                              ? Groovy.teal
                              : Groovy.cream.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          d > 0 ? '+$d' : '0',
                          style: tt.titleSmall?.copyWith(
                            color: d > 0
                                ? const Color(0xFF06292B)
                                : Groovy.creamMuted,
                            fontWeight: FontWeight.w800,
                            fontFeatures: tab,
                          ),
                        ),
                      ),
              ),
            ),
          ),
          SizedBox(
            width: 72,
            child: Text(
              '${row.total}',
              textAlign: TextAlign.end,
              style: tt.titleLarge?.copyWith(
                color: leader ? Groovy.yellow : Groovy.cream,
                fontFeatures: tab,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Matrix aller gewerteten Runden: Zeilen = Spieler, Spalten = Runden.
/// Namen und Summe bleiben stehen, die Runden scrollen seitlich.
class RoundMatrix extends StatelessWidget {
  const RoundMatrix({
    super.key,
    required this.history,
    required this.names,
    required this.totals,
  });

  final List<RoundRecord> history;
  final List<String> names;
  final Map<String, int> totals;

  static const _rowH = 48.0;
  static const _headH = 40.0;
  static const _cellW = 44.0;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final head = tt.labelMedium?.copyWith(
      color: Groovy.creamMuted,
      fontWeight: FontWeight.w700,
    );
    const tab = [FontFeature.tabularFigures()];

    Widget stripe(int i, Widget child) => Container(
      height: _rowH,
      color: i.isEven ? Groovy.cream.withValues(alpha: 0.05) : null,
      child: child,
    );

    return Container(
      decoration: BoxDecoration(
        color: Groovy.petrolCard,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Namen
          SizedBox(
            width: 120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: _headH,
                  padding: const EdgeInsetsDirectional.only(start: 16),
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(context.l.t('colPlayer'), style: head),
                ),
                for (var i = 0; i < names.length; i++)
                  stripe(
                    i,
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 16,
                        end: 8,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          names[i],
                          overflow: TextOverflow.ellipsis,
                          style: tt.titleSmall,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Runden
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true, // neueste Runde zuerst sichtbar
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: _headH,
                    child: Row(
                      children: [
                        for (var r = 0; r < history.length; r++)
                          SizedBox(
                            width: _cellW,
                            child: Center(child: Text('${r + 1}', style: head)),
                          ),
                      ],
                    ),
                  ),
                  for (var i = 0; i < names.length; i++)
                    stripe(
                      i,
                      Row(
                        children: [
                          for (final h in history)
                            SizedBox(
                              width: _cellW,
                              child: Center(
                                child: _Cell(
                                  played: h.points.containsKey(names[i]),
                                  points: h.points[names[i]] ?? 0,
                                  imposter: h.imposters.contains(names[i]),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Summe
          Container(
            width: 64,
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(color: Groovy.cream.withValues(alpha: 0.12)),
              ),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: _headH,
                  child: Center(
                    child: Text(context.l.t('colTotal'), style: head),
                  ),
                ),
                for (var i = 0; i < names.length; i++)
                  stripe(
                    i,
                    Center(
                      child: Text(
                        '${totals[names[i]] ?? 0}',
                        style: tt.titleMedium?.copyWith(
                          color: Groovy.yellow,
                          fontFeatures: tab,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.played,
    required this.points,
    required this.imposter,
  });

  final bool played;
  final int points;
  final bool imposter;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    if (!played) {
      return Text(
        '·',
        style: tt.titleSmall?.copyWith(color: Groovy.creamMuted),
      );
    }
    return Container(
      width: 32,
      height: 28,
      alignment: Alignment.center,
      decoration: imposter
          ? BoxDecoration(
              color: Groovy.pink,
              borderRadius: BorderRadius.circular(10),
            )
          : null,
      child: Text(
        points > 0 ? '+$points' : '0',
        style: tt.titleSmall?.copyWith(
          color: imposter
              ? Groovy.plum
              : (points > 0 ? Groovy.cream : Groovy.creamMuted),
          fontWeight: points > 0 ? FontWeight.w800 : FontWeight.w500,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
