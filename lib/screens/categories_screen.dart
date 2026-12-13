import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';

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
      appBar: AppBar(title: Text(context.l.t('categories'))),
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
  late final _words = TextEditingController(
    text: widget.category?.words.join('\n') ?? '',
  );
  String? _nameError;
  String? _wordsError;

  bool get _editing => widget.category != null;

  @override
  void initState() {
    super.initState();
    _words.addListener(() => setState(() => _wordsError = null));
  }

  @override
  void dispose() {
    _name.dispose();
    _words.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final words = AppState.parseWords(_words.text);
    setState(() {
      _nameError = name.isEmpty ? context.l.t('errCatName') : null;
      _wordsError = words.length < 2 ? context.l.t('errCatWords') : null;
    });
    if (_nameError != null || _wordsError != null) return;
    AppScope.read(context)
        .saveCustomCategory(id: widget.category?.id, name: name, words: words);
    Navigator.pop(context);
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
    final count = AppState.parseWords(_words.text).length;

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
            controller: _words,
            minLines: 8,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: context.l.t('words'),
              alignLabelWithHint: true,
              hintText: context.l.t('wordsHint'),
              errorText: _wordsError,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: cs.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    count == 0
                        ? context.l.t('dupInfo')
                        : '${count == 1 ? context.l.t('oneWord') : context.l.t('nWords', {'n': count})} · ${context.l.t('dupSuffix')}',
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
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
