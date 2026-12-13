import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/section_card.dart';
import 'categories_screen.dart';
import 'pass_screen.dart';
import 'scores_screen.dart';
import 'settings_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            const _Logo(),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                'Imposter',
                style: tt.titleLarge,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: context.l.t('howTo'),
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: () => showRulesSheet(context),
          ),
          IconButton(
            tooltip: context.l.t('scores'),
            icon: Badge(
              isLabelVisible: s.roundsPlayed > 0,
              label: Text('${s.roundsPlayed}'),
              child: const Icon(Icons.leaderboard_outlined),
            ),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const ScoresScreen())),
          ),
          IconButton(
            tooltip: context.l.t('settings'),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => showSettingsSheet(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l.t('newRound'), style: tt.headlineLarge),
                const SizedBox(height: 4),
                Text(
                  context.l.t('tagline'),
                  style: tt.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (!s.seenIntro) ...[const _IntroCard(), const SizedBox(height: 12)],
          const _PlayersCard(),
          const SizedBox(height: 12),
          const _CategoriesCard(),
          const SizedBox(height: 12),
          const _RulesCard(),
        ],
      ),
      bottomNavigationBar: const _StartBar(),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: cs.primary,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(Icons.theater_comedy_rounded, size: 20, color: cs.onPrimary),
    );
  }
}

// ---------------------------------------------------------------------------

class _IntroCard extends StatelessWidget {
  const _IntroCard();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Card(
      color: cs.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l.t('welcome'),
              style: tt.titleMedium?.copyWith(color: cs.onTertiaryContainer),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text(
                context.l.t('welcomeBody'),
                style: tt.bodyMedium?.copyWith(
                  color: cs.onTertiaryContainer,
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () => showRulesSheet(context),
                    style: TextButton.styleFrom(
                      foregroundColor: cs.onTertiaryContainer,
                    ),
                    child: Text(context.l.t('allRules')),
                  ),
                  TextButton(
                    onPressed: () => AppScope.read(context).markIntroSeen(),
                    style: TextButton.styleFrom(
                      foregroundColor: cs.onTertiaryContainer,
                    ),
                    child: Text(context.l.t('gotIt')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _PlayersCard extends StatelessWidget {
  const _PlayersCard();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final n = s.players.length;

    return SectionCard(
      title: context.l.t('players'),
      trailing: Text(
        n == 0 ? context.l.t('minThree') : context.l.t('nPlaying', {'n': n}),
        style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (n == 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                context.l.t('playersEmpty'),
                style: tt.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
            ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in s.players)
                InputChip(
                  label: Text(p),
                  avatar: _Avatar(name: p),
                  backgroundColor: cs.surfaceContainerLowest,
                  side: BorderSide(color: cs.outlineVariant),
                  deleteIcon: const Icon(Icons.close_rounded, size: 18),
                  deleteButtonTooltipMessage: context.l.t('removeName', {
                    'name': p,
                  }),
                  onDeleted: () => _remove(context, p),
                  onPressed: () => _rename(context, p),
                  tooltip: context.l.t('tapToRename'),
                ),
              ActionChip(
                avatar: Icon(Icons.add_rounded, color: cs.onPrimaryContainer),
                label: Text(
                  n == 0 ? context.l.t('addPlayers') : context.l.t('add'),
                ),
                labelStyle: tt.labelLarge?.copyWith(
                  color: cs.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: cs.primaryContainer,
                side: BorderSide.none,
                onPressed: () => showAddPlayersSheet(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _remove(BuildContext context, String name) {
    final s = AppScope.read(context);
    final idx = s.players.indexOf(name);
    s.removePlayer(name);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.l.t('removed', {'name': name})),
          action: SnackBarAction(
            label: context.l.t('undo'),
            onPressed: () {
              s.addPlayer(name);
              final now = s.players.indexOf(name);
              if (now >= 0 && idx < s.players.length) s.reorderPlayer(now, idx);
            },
          ),
        ),
      );
  }

  Future<void> _rename(BuildContext context, String old) async {
    final s = AppScope.read(context);
    final ctrl = TextEditingController(text: old);
    String? error;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) {
          void submit() {
            final e = s.renamePlayer(old, ctrl.text);
            if (e == null) {
              Navigator.pop(ctx);
            } else {
              setD(() => error = e);
            }
          }

          return AlertDialog(
            title: Text(context.l.t('rename')),
            content: TextField(
              controller: ctrl,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              maxLength: 20,
              decoration: InputDecoration(
                labelText: context.l.t('name'),
                errorText: error == null
                    ? null
                    : context.l.t(error!, {'name': ctrl.text.trim()}),
              ),
              onSubmitted: (_) => submit(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(context.l.t('cancel')),
              ),
              FilledButton(
                onPressed: submit,
                style: FilledButton.styleFrom(minimumSize: const Size(64, 40)),
                child: Text(context.l.t('save')),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = avatarColors(name, Theme.of(context).colorScheme);
    return CircleAvatar(
      backgroundColor: bg,
      child: Text(
        context.initial(name),
        style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}

/// Sheet zum schnellen Hinzufügen mehrerer Namen hintereinander.
Future<void> showAddPlayersSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => const _AddPlayersSheet(),
  );
}

class _AddPlayersSheet extends StatefulWidget {
  const _AddPlayersSheet();

  @override
  State<_AddPlayersSheet> createState() => _AddPlayersSheetState();
}

class _AddPlayersSheetState extends State<_AddPlayersSheet> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    final s = AppScope.read(context);
    if (_ctrl.text.trim().isEmpty && s.players.length >= AppState.minPlayers) {
      Navigator.pop(context);
      return;
    }
    final e = s.addPlayer(_ctrl.text);
    setState(() => _error = e);
    if (e == null) {
      HapticFeedback.selectionClick();
      _ctrl.clear();
    }
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final missing = AppState.minPlayers - s.players.length;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l.t('addPlayers'),
            style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            missing > 0
                ? context.l.t('addHintMissing', {'n': missing})
                : context.l.t('addHintDone'),
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _ctrl,
            focusNode: _focus,
            autofocus: true,
            maxLength: 20,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              hintText: context.l.t('nameHint'),
              errorText: _error == null
                  ? null
                  : context.l.t(_error!, {'name': _ctrl.text.trim()}),
              prefixIcon: const Icon(Icons.person_add_alt_rounded),
              suffixIcon: IconButton(
                tooltip: context.l.t('add'),
                icon: const Icon(Icons.arrow_upward_rounded),
                onPressed: _submit,
              ),
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _submit(),
          ),
          if (s.players.isNotEmpty) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final p in s.players.reversed.take(12))
                  Chip(
                    label: Text(p),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: cs.surfaceContainerHigh,
                    side: BorderSide.none,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _CategoriesCard extends StatelessWidget {
  const _CategoriesCard();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return SectionCard(
      title: context.l.t('categories'),
      trailing: TextButton.icon(
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const CategoriesScreen())),
        icon: const Icon(Icons.edit_note_rounded, size: 20),
        label: Text(context.l.t('custom')),
        style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final c in s.allCategories)
            FilterChip(
              label: Text(
                c.name,
                softWrap: false,
                overflow: TextOverflow.visible,
              ),
              selected: s.selectedCategoryIds.contains(c.id),
              onSelected: c.words.isEmpty
                  ? null
                  : (_) => s.toggleCategory(c.id),
              avatar: c.custom && !s.selectedCategoryIds.contains(c.id)
                  ? Icon(Icons.star_rounded, size: 18, color: cs.tertiary)
                  : null,
            ),
        ],
      ),
    );
  }
}

class _RulesCard extends StatelessWidget {
  const _RulesCard();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final canMore =
        s.imposterCount < s.maxImposters &&
        s.players.length >= AppState.minPlayers;

    return SectionCard(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Row(
            title: context.l.t('imposters'),
            subtitle: context.l.t('perRound'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton.outlined(
                  tooltip: context.l.t('fewer'),
                  onPressed: s.imposterCount > 1
                      ? () => s.setImposterCount(s.imposterCount - 1)
                      : null,
                  icon: const Icon(Icons.remove_rounded),
                ),
                SizedBox(
                  width: 36,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (c, a) =>
                        ScaleTransition(scale: a, child: c),
                    child: Text(
                      '${s.imposterCount}',
                      key: ValueKey(s.imposterCount),
                      textAlign: TextAlign.center,
                      style: tt.titleLarge,
                    ),
                  ),
                ),
                IconButton.filled(
                  tooltip: context.l.t('more'),
                  onPressed: canMore
                      ? () => s.setImposterCount(s.imposterCount + 1)
                      : null,
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.6)),
          _Row(
            title: context.l.t('hintFor'),
            subtitle: context.l.t('hintSub'),
            onTap: () => s.setHint(!s.hintEnabled),
            trailing: Switch(
              value: s.hintEnabled,
              onChanged: s.setHint,
              thumbIcon: WidgetStateProperty.resolveWith(
                (st) => st.contains(WidgetState.selected)
                    ? const Icon(Icons.check_rounded)
                    : null,
              ),
            ),
          ),
          Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.6)),
          const SizedBox(height: 14),
          Text(
            context.l.t('discussionTime'),
            style: tt.titleSmall?.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                for (final sec in AppState.timerOptions)
                  ButtonSegment(
                    value: sec,
                    label: Text(
                      sec == 0
                          ? context.l.t('timerOff')
                          : context.l.t('minutes', {'n': sec ~/ 60}),
                    ),
                  ),
              ],
              selected: {s.timerSeconds},
              onSelectionChanged: (v) => s.setTimer(v.first),
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 68),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                  ),
                  Text(
                    subtitle,
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _StartBar extends StatelessWidget {
  const _StartBar();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final blocker = s.startBlocker;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              child: blocker == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        context.l.t(blocker, {'n': s.missingPlayers}),
                        style: tt.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
            ),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(64, 60)),
                onPressed: s.canStart ? () => _start(context) : null,
                icon: const Icon(Icons.play_arrow_rounded, size: 26),
                label: Text(context.l.t('startRound')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _start(BuildContext context) {
    final s = AppScope.read(context);
    if (!s.seenIntro) s.markIntroSeen();
    HapticFeedback.mediumImpact();
    s.startRound();
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const PassScreen()));
  }
}

// ---------------------------------------------------------------------------

Future<void> showRulesSheet(BuildContext context) {
  final cs = Theme.of(context).colorScheme;
  final tt = Theme.of(context).textTheme;
  final l = context.l;
  final steps = [
    for (var i = 1; i <= 4; i++) (l.t('rule${i}T'), l.t('rule${i}B')),
  ];
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (ctx, sc) => ListView(
        controller: sc,
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        children: [
          Text(
            context.l.t('howTo'),
            style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: cs.primaryContainer,
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        color: cs.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(steps[i].$1, style: tt.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          steps[i].$2,
                          style: tt.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Card(
            color: cs.surfaceContainerHigh,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l.t('scores'), style: tt.titleMedium),
                  const SizedBox(height: 8),
                  _pointLine(tt, cs, '+2', l.t('pts2')),
                  _pointLine(tt, cs, '+1', l.t('pts1a')),
                  _pointLine(tt, cs, '+1', l.t('pts1b')),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _pointLine(TextTheme tt, ColorScheme cs, String pts, String text) =>
    Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 36,
            child: Text(
              pts,
              style: tt.titleSmall?.copyWith(
                color: cs.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(child: Text(text, style: tt.bodyMedium)),
        ],
      ),
    );
