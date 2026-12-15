import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import 'share_sheets.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    Widget header(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(t, style: tt.titleSmall?.copyWith(color: cs.primary)),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l.t('categories')),
        actions: [
          Tooltip(
            message: context.l.t('importCategory'),
            child: TextButton.icon(
              icon: const Icon(Icons.qr_code_scanner_rounded),
              label: Text(context.l.t('import')),
              onPressed: () => showImportSheet(context),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(context.l.t('newCategory')),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 104),
        children: [
          header(context.l.t('custom')),
          if (s.customCategories.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                color: cs.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Icon(Icons.auto_awesome_rounded, color: cs.tertiary),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          context.l.t('customEmpty'),
                          style: tt.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          for (final c in s.customCategories)
            _CategoryTile(
              category: c,
              selected: s.selectedCategoryIds.contains(c.id),
              onToggle: () => s.toggleCategory(c.id),
              onTap: () => _openEditor(context, c),
            ),
          header(context.l.t('builtIn')),
          for (final c in s.builtIns)
            _CategoryTile(
              category: c,
              selected: s.selectedCategoryIds.contains(c.id),
              onToggle: () => s.toggleCategory(c.id),
              onTap: () => _showWords(context, c),
            ),
        ],
      ),
    );
  }

  void _openEditor(BuildContext context, [Category? c]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => CategoryEditor(category: c),
      ),
    );
  }

  void _showWords(BuildContext context, Category c) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (ctx, sc) => ListView(
          controller: sc,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          children: [
            Text(
              c.name,
              style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              context.l.t('nWords', {'n': c.words.length}),
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final w in c.words)
                  Chip(
                    label: Text(w),
                    backgroundColor: cs.surfaceContainerHigh,
                    side: BorderSide.none,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.selected,
    required this.onToggle,
    required this.onTap,
  });

  final Category category;
  final bool selected;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final n = category.words.length;
    final preview = category.words.take(4).join(', ');
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(20, 2, 12, 2),
      leading: CircleAvatar(
        backgroundColor: category.custom
            ? cs.tertiaryContainer
            : cs.secondaryContainer,
        child: Icon(
          category.custom ? Icons.star_rounded : Icons.sell_outlined,
          size: 20,
          color: category.custom
              ? cs.onTertiaryContainer
              : cs.onSecondaryContainer,
        ),
      ),
      title: Text(
        category.name,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        n == 0
            ? context.l.t('noWords')
            : '${context.l.t('nWords', {'n': n})} · $preview${n > 4 ? ' …' : ''}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Checkbox(
        value: selected,
        onChanged: n == 0 ? null : (_) => onToggle(),
        semanticLabel: context.l.t('useCategory', {'name': category.name}),
      ),
      onTap: onTap,
    );
  }
}

// ---------------------------------------------------------------------------

class CategoryEditor extends StatefulWidget {
  const CategoryEditor({super.key, this.category});
  final Category? category;

  @override
  State<CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends State<CategoryEditor> {
  late final _name = TextEditingController(text: widget.category?.name ?? '');
  late final List<String> _list = List.of(widget.category?.words ?? []);
  final _input = TextEditingController();
  final _inputFocus = FocusNode();
  String? _nameError;
  String? _wordsError;

  bool get _editing => widget.category != null;

  @override
  void dispose() {
    _name.dispose();
    _input.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  /// Übernimmt das Eingabefeld: ein Wort oder eine Liste (Komma/Zeile).
  /// Gibt false zurück, wenn nichts Neues dazukam.
  bool _addFromInput() {
    final parsed = AppState.parseWords(_input.text);
    if (parsed.isEmpty) return false;
    final known = {for (final w in _list) w.toLowerCase()};
    final fresh = [
      for (final w in parsed)
        if (!known.contains(w.toLowerCase())) w,
    ];
    setState(() {
      if (fresh.isEmpty) {
        _wordsError = context.l.t('errWordDup', {'w': parsed.first});
      } else {
        _list.addAll(fresh);
        _wordsError = null;
        _input.clear();
      }
    });
    if (fresh.isNotEmpty) HapticFeedback.selectionClick();
    return fresh.isNotEmpty;
  }

  void _submitInput() {
    _addFromInput();
    _inputFocus.requestFocus();
  }

  void _removeWord(String w) {
    HapticFeedback.selectionClick();
    setState(() => _list.remove(w));
  }

  void _save() {
    // Was noch im Eingabefeld steht, zählt mit.
    if (_input.text.trim().isNotEmpty) _addFromInput();
    final name = _name.text.trim();
    final words = List.of(_list);
    setState(() {
      _nameError = name.isEmpty ? context.l.t('errCatName') : null;
      _wordsError = words.length < 2 ? context.l.t('errCatWords') : null;
    });
    if (_nameError != null || _wordsError != null) return;
    AppScope.read(context)
        .saveCustomCategory(id: widget.category?.id, name: name, words: words);
    Navigator.pop(context);
  }

  /// Teilt den aktuellen Stand, auch wenn er noch nicht gespeichert ist.
  void _share() {
    if (_input.text.trim().isNotEmpty) _addFromInput();
    final name = _name.text.trim();
    setState(() {
      _nameError = name.isEmpty ? context.l.t('errCatName') : null;
      _wordsError = _list.length < 2 ? context.l.t('errCatWords') : null;
    });
    if (_nameError != null || _wordsError != null) return;
    FocusScope.of(context).unfocus();
    showShareSheet(context, name: name, words: List.of(_list));
  }

  Future<void> _delete() async {
    final s = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final l = context.l;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded),
        title: Text(context.l.t('deleteQ', {'name': widget.category!.name})),
        content: Text(context.l.t('deleteBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l.t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l.t('delete')),
          ),
        ],
      ),
    );
    if (!(ok ?? false)) return;
    final removed = s.deleteCustomCategory(widget.category!.id);
    nav.pop();
    if (removed != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            persist: false,
            duration: const Duration(seconds: 5),
            content: Text(l.t('deleted', {'name': removed.name})),
            action: SnackBarAction(
              label: l.t('undo'),
              onPressed: s.undoDeleteCategory,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final count = _list.length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l.t('close'),
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _editing ? context.l.t('edit') : context.l.t('newCategory'),
        ),
        actions: [
          if (_editing)
            IconButton(
              tooltip: context.l.t('delete'),
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _delete,
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 4),
            child: FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(64, 40)),
              onPressed: _save,
              child: Text(context.l.t('save')),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          TextField(
            controller: _name,
            autofocus: !_editing,
            textCapitalization: TextCapitalization.sentences,
            maxLength: 30,
            decoration: InputDecoration(
              labelText: context.l.t('name'),
              hintText: context.l.t('catNameHint'),
              errorText: _nameError,
            ),
            onChanged: (_) {
              if (_nameError != null) setState(() => _nameError = null);
            },
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _input,
            focusNode: _inputFocus,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: context.l.t('addWord'),
              hintText: context.l.t('wordInputHint'),
              errorText: _wordsError,
              suffixIcon: IconButton(
                tooltip: context.l.t('add'),
                icon: const Icon(Icons.add_rounded),
                onPressed: _submitInput,
              ),
            ),
            onChanged: (v) {
              if (_wordsError != null) setState(() => _wordsError = null);
              // Komma oder Zeilenumbruch beim Tippen schließt ein Wort ab.
              if (v.contains(RegExp(r'[,;\n]'))) _addFromInput();
            },
            onSubmitted: (_) => _submitInput(),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Text(
                  count == 0
                      ? context.l.t('words')
                      : count == 1
                      ? context.l.t('oneWord')
                      : context.l.t('nWords', {'n': count}),
                  style: tt.titleSmall?.copyWith(color: cs.onSurface),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '· ${context.l.t('dupSuffix')}',
                    overflow: TextOverflow.ellipsis,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: _list.isEmpty
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 28,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: cs.onSurfaceVariant.withValues(alpha: 0.35),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.label_outline_rounded,
                          color: cs.onSurfaceVariant,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.l.t('wordsEmpty'),
                          textAlign: TextAlign.center,
                          style: tt.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                : Align(
                    alignment: AlignmentDirectional.topStart,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final w in _list)
                          InputChip(
                            key: ValueKey(w),
                            label: Text(w),
                            labelStyle: tt.labelLarge?.copyWith(
                              color: cs.onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                            backgroundColor: cs.secondaryContainer,
                            color: WidgetStatePropertyAll(
                              cs.secondaryContainer,
                            ),
                            side: BorderSide.none,
                            deleteIcon: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: cs.onSecondaryContainer,
                            ),
                            deleteButtonTooltipMessage: context.l.t(
                              'removeWord',
                              {'w': w},
                            ),
                            onDeleted: () => _removeWord(w),
                          ),
                      ],
                    ),
                  ),
          ),
          // Teilen, sobald es etwas zu teilen gibt.
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: count < 2
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 28),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                        ),
                        icon: const Icon(Icons.qr_code_2_rounded),
                        label: Text(context.l.t('shareCategory')),
                        onPressed: _share,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
