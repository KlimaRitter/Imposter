import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/groovy.dart';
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

    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: Groovy.petrol)),
        const PositionedDirectional(
          top: -18,
          end: -18,
          child: RainbowArcs(size: 220, band: 33),
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            titleSpacing: 20,
            title: Row(
              children: [
                const _Logo(),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    'Imposter',
                    style: tt.headlineMedium?.copyWith(fontSize: 24),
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
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const ScoresScreen())),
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
                    Text(
                      context.l.t('newRound'),
                      style: tt.headlineLarge?.copyWith(
                        shadows: const [
                          Shadow(color: Groovy.pink, offset: Offset(3, 3)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.l.t('tagline'),
                      style: tt.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (!s.seenIntro) ...[
                const _IntroCard(),
                const SizedBox(height: 12),
              ],
              const _PlayersCard(),
              const SizedBox(height: 12),
              const _CategoriesCard(),
              const SizedBox(height: 12),
              const _RulesCard(),
            ],
          ),
          bottomNavigationBar: const _StartBar(),
        ),
      ],
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 38,
      height: 38,
      decoration: const BoxDecoration(
        color: Groovy.yellow,
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.theater_comedy_rounded, size: 22, color: cs.onPrimary),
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
                  deleteIcon: const Icon(Icons.close_rounded, size: 18),
                  deleteButtonTooltipMessage: context.l.t('removeName', {
                    'name': p,
                  }),
                  onDeleted: () => _remove(context, p),
                  onPressed: () => _rename(context, p),
                  tooltip: context.l.t('tapToRename'),
                ),
              ActionChip(
                avatar: const Icon(Icons.add_rounded, color: Groovy.cream),
                label: Text(
                  n == 0 ? context.l.t('addPlayers') : context.l.t('add'),
                ),
                color: const WidgetStatePropertyAll(Colors.transparent),
                side: BorderSide(color: Groovy.cream.withValues(alpha: 0.6)),
                onPressed: () => showAddPlayersSheet(context),
              ),
              if (n >= 2)
                ActionChip(
                  avatar: const Icon(
                    Icons.swap_vert_rounded,
                    color: Groovy.cream,
                  ),
                  label: Text(context.l.t('playerOrder')),
                  color: const WidgetStatePropertyAll(Colors.transparent),
                  side: BorderSide(color: Groovy.cream.withValues(alpha: 0.6)),
                  onPressed: () => showOrderSheet(context),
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

/// Sheet zum Festlegen der Reihenfolge, in der das Handy wandert.
Future<void> showOrderSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => const _OrderSheet(),
  );
}

class _OrderSheet extends StatelessWidget {
  const _OrderSheet();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final tt = Theme.of(context).textTheme;
    final maxH = MediaQuery.sizeOf(context).height * 0.85;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxH),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l.t('orderTitle'),
                      style: tt.headlineSmall,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      s.shufflePlayers();
                    },
                    icon: const Icon(Icons.shuffle_rounded, size: 20),
                    label: Text(context.l.t('shuffle')),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 16),
              child: Text(
                context.l.t('orderHint'),
                style: tt.bodyMedium?.copyWith(
                  color: Groovy.creamMuted,
                  height: 1.4,
                ),
              ),
            ),
            Flexible(
              child: ReorderableListView.builder(
                shrinkWrap: true,
                buildDefaultDragHandles: false,
                itemCount: s.players.length,
                onReorderItem: (a, b) {
                  HapticFeedback.selectionClick();
                  s.reorderPlayer(a, b > a ? b + 1 : b);
                },
                proxyDecorator: (child, _, anim) => AnimatedBuilder(
                  animation: anim,
                  builder: (_, c) => Transform.scale(
                    scale: 1 + 0.03 * Curves.easeOut.transform(anim.value),
                    child: c,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    elevation: 8,
                    shadowColor: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                    child: child,
                  ),
                ),
                itemBuilder: (context, i) {
                  final p = s.players[i];
                  return Padding(
                    key: ValueKey(p),
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      height: 60,
                      decoration: BoxDecoration(
                        color: Groovy.petrolHigh,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsetsDirectional.only(start: 16),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 28,
                            child: Text(
                              '${i + 1}',
                              style: tt.titleMedium?.copyWith(
                                color: Groovy.yellow,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 34,
                            height: 34,
                            child: _Avatar(name: p),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              p,
                              overflow: TextOverflow.ellipsis,
                              style: tt.titleMedium,
                            ),
                          ),
                          ReorderableDragStartListener(
                            index: i,
                            child: const SizedBox(
                              width: 56,
                              height: 60,
                              child: Icon(
                                Icons.drag_handle_rounded,
                                color: Groovy.creamMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            GroovyButton(
              onPressed: () => Navigator.pop(context),
              icon: Icons.check_rounded,
              label: context.l.t('done'),
            ),
          ],
        ),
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

    return SectionCard(
      gradient: Groovy.berry,
      title: context.l.t('categories'),
      trailing: TextButton.icon(
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const CategoriesScreen())),
        icon: const Icon(Icons.edit_note_rounded, size: 20),
        label: Text(context.l.t('custom')),
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.compact,
          foregroundColor: Groovy.cream,
        ),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final c in s.allCategories)
            _CategoryChip(
              label: c.name,
              selected: s.selectedCategoryIds.contains(c.id),
              custom: c.custom,
              onTap: c.words.isEmpty ? null : () => s.toggleCategory(c.id),
            ),
        ],
      ),
    );
  }
}

/// Kategorie-Chip auf dem Beeren-Verlauf: ausgewählt cremefarben gefüllt,
/// sonst nur Kontur.
class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.custom,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool custom;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ink = selected ? const Color(0xFF5A1F8F) : Colors.white;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            height: 38,
            padding: EdgeInsetsDirectional.fromSTEB(
              selected || custom ? 10 : 14,
              0,
              14,
              0,
            ),
            decoration: ShapeDecoration(
              color: selected ? Groovy.cream : Colors.transparent,
              shape: StadiumBorder(
                side: selected
                    ? BorderSide.none
                    : BorderSide(
                        color: Colors.white.withValues(alpha: 0.65),
                        width: 1.5,
                      ),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected)
                  Icon(Icons.check_rounded, size: 18, color: ink)
                else if (custom)
                  const Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: Groovy.yellow,
                  ),
                if (selected || custom) const SizedBox(width: 6),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: ink,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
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

class _RulesCard extends StatelessWidget {
  const _RulesCard();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final canMore =
        s.imposterCount < s.maxImposters &&
        s.players.length >= AppState.minPlayers;

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Tile(
                  color: Groovy.orange,
                  label: context.l.t('imposters'),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _StepButton(
                        icon: Icons.remove_rounded,
                        tooltip: context.l.t('fewer'),
                        onPressed: s.imposterCount > 1
                            ? () => s.setImposterCount(s.imposterCount - 1)
                            : null,
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        transitionBuilder: (c, a) =>
                            ScaleTransition(scale: a, child: c),
                        child: Text(
                          '${s.imposterCount}',
                          key: ValueKey(s.imposterCount),
                          style: _tileValue(context),
                        ),
                      ),
                      _StepButton(
                        icon: Icons.add_rounded,
                        tooltip: context.l.t('more'),
                        onPressed: canMore
                            ? () => s.setImposterCount(s.imposterCount + 1)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(child: _TimerTile()),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          padding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
          child: _Row(
            title: context.l.t('hintFor'),
            subtitle: context.l.t('hintSub'),
            onTap: () => s.setHint(!s.hintEnabled),
            trailing: Switch(
              value: s.hintEnabled,
              onChanged: s.setHint,
              thumbIcon: WidgetStateProperty.resolveWith(
                (st) => st.contains(WidgetState.selected)
                    ? const Icon(Icons.check_rounded, color: Groovy.teal)
                    : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

TextStyle? _tileValue(BuildContext context) =>
    Theme.of(context).textTheme.headlineMedium
        ?.copyWith(fontSize: 32, color: Groovy.plum);

/// Farbige Kachel mit Beschriftung oben – Imposter-Anzahl und Timer.
class _Tile extends StatelessWidget {
  const _Tile({required this.color, required this.label, required this.child});

  final Color color;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(color: Groovy.plum),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon),
    style: IconButton.styleFrom(
      backgroundColor: Groovy.plum.withValues(alpha: 0.14),
      foregroundColor: Groovy.plum,
      disabledBackgroundColor: Groovy.plum.withValues(alpha: 0.06),
      disabledForegroundColor: Groovy.plum.withValues(alpha: 0.35),
      fixedSize: const Size(44, 44),
    ),
  );
}

/// Diskussionszeit: Kachel zeigt den Wert, Antippen öffnet die Auswahl.
class _TimerTile extends StatelessWidget {
  const _TimerTile();

  String _label(BuildContext context, int sec) => sec == 0
      ? context.l.t('timerOff')
      : context.l.t('minutes', {'n': sec ~/ 60});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Material(
      color: Groovy.teal,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: PopupMenuButton<int>(
        tooltip: context.l.t('discussionTime'),
        initialValue: s.timerSeconds,
        onSelected: s.setTimer,
        position: PopupMenuPosition.under,
        color: Groovy.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        itemBuilder: (ctx) => [
          for (final sec in AppState.timerOptions)
            PopupMenuItem(
              value: sec,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _label(context, sec),
                      style: const TextStyle(
                        color: Groovy.plum,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (sec == s.timerSeconds)
                    const Icon(Icons.check_rounded, color: Groovy.grape),
                ],
              ),
            ),
        ],
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l.t('discussionTime'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(color: Groovy.plum),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          _label(context, s.timerSeconds),
                          style: _tileValue(context),
                        ),
                      ),
                    ),
                    const Icon(Icons.expand_more_rounded, color: Groovy.plum),
                  ],
                ),
              ),
            ],
          ),
        ),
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
            GroovyButton(
              label: context.l.t('startRound'),
              icon: Icons.play_arrow_rounded,
              onPressed: s.canStart ? () => _start(context) : null,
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
