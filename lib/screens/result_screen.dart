import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/strings.dart';
import '../widgets/groovy.dart';
import '../widgets/score_table.dart';
import '../state/app_state.dart';
import 'pass_screen.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _revealed = false;
  final _outcomes = <String, Outcome>{};
  final _correctTips = <String>{};

  void _reveal() {
    HapticFeedback.heavyImpact();
    setState(() => _revealed = true);
  }

  RoundResult? _result(Round r) {
    if (!r.imposterNames.every(_outcomes.containsKey)) return null;
    return RoundResult(
      imposterOutcomes: Map.of(_outcomes),
      correctTips: Set.of(_correctTips),
    );
  }

  void _commit() {
    final s = AppScope.read(context);
    final result = _result(s.round!);
    if (result != null) s.recordResult(result);
  }

  void _nextRound() {
    final s = AppScope.read(context);
    _commit();
    if (!s.canStart) {
      Navigator.of(context).pop();
      return;
    }
    s.startRound();
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => const PassScreen()));
  }

  void _home() {
    _commit();
    Navigator.of(context).pop();
  }

  void _setOutcome(String name, Outcome outcome) {
    setState(() => _outcomes[name] = outcome);
  }

  void _toggleCorrectTip(String name) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_correctTips.remove(name)) _correctTips.add(name);
    });
  }

  List<StandingRow> _standings(Round r, RoundResult? result) {
    final s = AppScope.read(context);
    final pts = result == null ? null : AppState.pointsFor(r, result);
    return [
      for (var i = 0; i < r.players.length; i++)
        StandingRow(
          name: r.players[i],
          imposter: r.isImposter(i),
          delta: pts?[r.players[i]],
          total: (s.scores[r.players[i]] ?? 0) + (pts?[r.players[i]] ?? 0),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final r = AppScope.read(context).round!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final names = r.imposterNames;
    final multi = names.length > 1;
    final result = _result(r);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _home();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          centerTitle: true,
          title: Text(context.l.t('reveal')),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 320),
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          ...previous,
                          if (current != null)
                            SizedBox(width: double.infinity, child: current),
                        ],
                      ),
                      switchInCurve: Curves.easeOutBack,
                      transitionBuilder: (c, a) => FadeTransition(
                        opacity: a,
                        child: ScaleTransition(
                          scale: Tween(begin: 0.9, end: 1.0).animate(a),
                          child: c,
                        ),
                      ),
                      child: _revealed
                          ? _ImposterCard(
                              key: const ValueKey('rev'),
                              names: names,
                            )
                          : _HiddenCard(
                              key: const ValueKey('hid'),
                              onReveal: _reveal,
                              multi: multi,
                            ),
                    ),
                    const SizedBox(height: 12),
                    AnimatedOpacity(
                      opacity: _revealed ? 1 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: IgnorePointer(
                        ignoring: !_revealed,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  18,
                                  20,
                                  18,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            context.l.t('wordWas'),
                                            style: tt.bodyMedium?.copyWith(
                                              color: cs.onSurfaceVariant,
                                            ),
                                          ),
                                          Text(
                                            r.word,
                                            style: tt.displaySmall?.copyWith(
                                              fontSize: 32,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Chip(
                                      label: Text(r.category.name),
                                      backgroundColor: cs.secondaryContainer,
                                      side: BorderSide.none,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Text(
                                context.l.t('howEnded'),
                                style: tt.titleMedium,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Text(
                                multi
                                    ? context.l.t('guessMulti')
                                    : context.l.t('guessOne', {
                                        'name': names.first,
                                      }),
                                style: tt.bodyMedium?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            for (final name in names) ...[
                              Padding(
                                padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                                child: Text(
                                  name,
                                  style: tt.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              _OutcomeTile(
                                key: ValueKey('outcome-$name-imposterWon'),
                                selected:
                                    _outcomes[name] == Outcome.imposterWon,
                                icon: Icons.theater_comedy_rounded,
                                title: context.l.t('notCaught'),
                                points: context.l.t('plus2For', {'who': name}),
                                onTap: () =>
                                    _setOutcome(name, Outcome.imposterWon),
                              ),
                              _OutcomeTile(
                                key: ValueKey('outcome-$name-imposterGuessed'),
                                selected:
                                    _outcomes[name] == Outcome.imposterGuessed,
                                icon: Icons.lightbulb_outline_rounded,
                                title: context.l.t('caughtGuessed'),
                                points: context.l.t('plus1For', {'who': name}),
                                onTap: () =>
                                    _setOutcome(name, Outcome.imposterGuessed),
                              ),
                              _OutcomeTile(
                                key: ValueKey('outcome-$name-groupWon'),
                                selected: _outcomes[name] == Outcome.groupWon,
                                icon: Icons.groups_rounded,
                                title: context.l.t('caughtWrong'),
                                points: context.l.t('noPoints'),
                                onTap: () =>
                                    _setOutcome(name, Outcome.groupWon),
                              ),
                            ],
                            const SizedBox(height: 16),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Text(
                                context.l.t('correctTips'),
                                style: tt.titleMedium,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Text(
                                context.l.t('correctTipsBody'),
                                style: tt.bodyMedium?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            for (final name in r.players.where(
                              (name) => !names.contains(name),
                            ))
                              _CorrectTipTile(
                                key: ValueKey('tip-$name'),
                                name: name,
                                selected: _correctTips.contains(name),
                                onTap: () => _toggleCorrectTip(name),
                              ),
                            const SizedBox(height: 24),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Text(
                                context.l.t('standings'),
                                style: tt.titleMedium,
                              ),
                            ),
                            if (result == null)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                                child: Text(
                                  context.l.t('pickOutcome'),
                                  style: tt.bodyMedium?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 12),
                            StandingsTable(rows: _standings(r, result)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: !_revealed
                    ? const SizedBox(key: ValueKey('none'), height: 0)
                    : Padding(
                        key: const ValueKey('btns'),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: GroovyButton(
                                onPressed: _nextRound,
                                icon: Icons.replay_rounded,
                                label: result == null
                                    ? context.l.t('nextRoundNoPts')
                                    : context.l.t('nextRound'),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: _home,
                                child: Text(context.l.t('changeSetup')),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HiddenCard extends StatelessWidget {
  const _HiddenCard({super.key, required this.onReveal, required this.multi});
  final VoidCallback onReveal;
  final bool multi;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Card(
      color: cs.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 36, 24, 28),
        child: Column(
          children: [
            Icon(Icons.how_to_vote_rounded, size: 56, color: cs.primary),
            const SizedBox(height: 16),
            Text(
              context.l.t('votedQ'),
              textAlign: TextAlign.center,
              style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              context.l.t('votedBody'),
              textAlign: TextAlign.center,
              style: tt.bodyLarge?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            GroovyButton(
              onPressed: onReveal,
              icon: Icons.visibility_rounded,
              label: context.l.t(multi ? 'showImposters' : 'showImposter'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImposterCard extends StatelessWidget {
  const _ImposterCard({super.key, required this.names});
  final List<String> names;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final multi = names.length > 1;
    return Card(
      color: cs.errorContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
        child: Column(
          children: [
            Text(
              multi ? context.l.t('impostersWere') : context.l.t('imposterWas'),
              style: tt.labelLarge?.copyWith(
                letterSpacing: context.ls(1.6),
                color: Groovy.plum,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 20,
              runSpacing: 16,
              children: [
                for (final n in names)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.rotate(
                        angle: -0.1,
                        child: Container(
                          width: multi ? 72 : 96,
                          height: multi ? 72 : 96,
                          decoration: BoxDecoration(
                            color: Groovy.plum,
                            borderRadius: BorderRadius.circular(
                              multi ? 26 : 34,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            context.initial(n),
                            style: tt.displaySmall?.copyWith(
                              fontSize: multi ? 32 : 44,
                              color: Groovy.yellow,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        n,
                        style: (multi ? tt.headlineMedium : tt.displaySmall)
                            ?.copyWith(color: Groovy.plum),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CorrectTipTile extends StatelessWidget {
  const _CorrectTipTile({
    super.key,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: selected ? cs.secondaryContainer : cs.surfaceContainer,
      child: ListTile(
        leading: Icon(
          selected
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          color: selected ? cs.secondary : cs.onSurfaceVariant,
        ),
        title: Text(name),
        subtitle: Text(context.l.t('plus1CorrectTip')),
        trailing: Checkbox(
          value: selected,
          onChanged: (_) => onTap(),
          semanticLabel: '${context.l.t('correctTips')}: $name',
        ),
        onTap: onTap,
      ),
    );
  }
}

class _OutcomeTile extends StatelessWidget {
  const _OutcomeTile({
    super.key,
    required this.selected,
    required this.icon,
    required this.title,
    required this.points,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String points;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        selected: selected,
        child: Material(
          color: selected ? cs.secondaryContainer : cs.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: selected ? cs.secondary : Colors.transparent,
              width: 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(
                children: [
                  Icon(
                    icon,
                    color: selected
                        ? cs.onSecondaryContainer
                        : cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: tt.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? cs.onSecondaryContainer
                                : cs.onSurface,
                          ),
                        ),
                        Text(
                          points,
                          style: tt.bodyMedium?.copyWith(
                            color: selected
                                ? cs.onSecondaryContainer.withValues(
                                    alpha: 0.75,
                                  )
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedScale(
                    scale: selected ? 1 : 0.6,
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutBack,
                    child: AnimatedOpacity(
                      opacity: selected ? 1 : 0,
                      duration: const Duration(milliseconds: 150),
                      child: Icon(
                        Icons.check_circle_rounded,
                        color: selected ? Groovy.grape : cs.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
