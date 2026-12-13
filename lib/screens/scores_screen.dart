import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/score_table.dart';

class ScoresScreen extends StatelessWidget {
  const ScoresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final board = s.leaderboard;
    final top = board.isEmpty ? 0 : board.first.$2;
    final empty = s.roundsPlayed == 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l.t('scores')),
        actions: [
          if (!empty)
            TextButton(
              onPressed: () => _reset(context),
              child: Text(context.l.t('reset')),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: empty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: Icon(
                        Icons.emoji_events_outlined,
                        size: 48,
                        color: cs.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      context.l.t('noScores'),
                      style: tt.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.l.t('noScoresBody'),
                      textAlign: TextAlign.center,
                      style: tt.bodyLarge?.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
                  child: Text(
                    s.roundsPlayed == 1
                        ? context.l.t('roundsOne')
                        : context.l.t('roundsMany', {'n': s.roundsPlayed}),
                    style: tt.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
                for (var i = 0; i < board.length; i++)
                  _ScoreRow(
                    rank: _rankOf(board, i),
                    name: board[i].$1,
                    points: board[i].$2,
                    fraction: top == 0 ? 0 : board[i].$2 / top,
                    leader: board[i].$2 == top && top > 0,
                  ),
                if (s.history.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
                    child: Text(context.l.t('byRound'), style: tt.titleMedium),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                    child: Text(
                      context.l.t('legendImp'),
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ),
                  RoundMatrix(
                    history: s.history,
                    names: [for (final e in board) e.$1],
                    totals: {for (final e in board) e.$1: e.$2},
                  ),
                ],
              ],
            ),
    );
  }

  int _rankOf(List<(String, int)> b, int i) {
    var r = i;
    while (r > 0 && b[r - 1].$2 == b[i].$2) {
      r--;
    }
    return r + 1;
  }

  Future<void> _reset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.restart_alt_rounded),
        title: Text(context.l.t('resetQ')),
        content: Text(context.l.t('resetBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l.t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l.t('reset')),
          ),
        ],
      ),
    );
    if ((ok ?? false) && context.mounted) AppScope.read(context).resetScores();
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({
    required this.rank,
    required this.name,
    required this.points,
    required this.fraction,
    required this.leader,
  });

  final int rank;
  final String name;
  final int points;
  final double fraction;
  final bool leader;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final (bg, fg) = avatarColors(name, cs);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        color: leader ? cs.primaryContainer : cs.surfaceContainer,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 20, 12),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  '$rank',
                  style: tt.titleMedium?.copyWith(
                    color: leader ? cs.onPrimaryContainer : cs.onSurfaceVariant,
                  ),
                ),
              ),
              CircleAvatar(
                radius: 20,
                backgroundColor: leader ? cs.surface : bg,
                child: leader
                    ? Icon(
                        Icons.emoji_events_rounded,
                        color: cs.primary,
                        size: 22,
                      )
                    : Text(
                        context.initial(name),
                        style: TextStyle(
                          color: fg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: tt.titleMedium?.copyWith(
                        color: leader ? cs.onPrimaryContainer : cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: fraction),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      builder: (_, v, _) => LinearProgressIndicator(
                        value: v,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                        color: leader ? cs.primary : cs.secondary,
                        backgroundColor: leader
                            ? cs.surface.withValues(alpha: 0.6)
                            : cs.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Text(
                '$points',
                style: tt.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: leader ? cs.onPrimaryContainer : cs.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
