import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/breakpoints.dart';
import '../../core/exceptions.dart';
import '../../models/ingredient.dart';
import '../../models/ingredient_query.dart';
import '../../state/ingredient_list_notifier.dart';
import '../../state/load_status.dart';
import '../../widgets/debounced_search_field.dart';
import '../../widgets/entity_table.dart';
import '../../widgets/pagination_bar.dart';
import '../../widgets/state_views.dart';

class IngredientListScreen extends StatefulWidget {
  final IngredientQuery query;

  const IngredientListScreen({super.key, required this.query});

  @override
  State<IngredientListScreen> createState() => _IngredientListScreenState();
}

class _IngredientListScreenState extends State<IngredientListScreen> {
  static const _categories = [
    'Мясо и птица',
    'Морепродукты',
    'Овощи и грибы',
    'Соусы и пасты',
    'Специи и масла',
    'Зерновые и бобовые',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<IngredientListNotifier>().syncWithQuery(widget.query);
      }
    });
  }

  @override
  void didUpdateWidget(covariant IngredientListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<IngredientListNotifier>().syncWithQuery(widget.query);
        }
      });
    }
  }

  void _navigateWithQuery(IngredientQuery nextQuery) {
    final params = nextQuery.toQueryParameters();
    final uri = Uri(
      path: '/ingredients',
      queryParameters: params.isEmpty ? null : params,
    );
    context.go(uri.toString());
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  Future<void> _handleSoftDelete(
    IngredientListNotifier notifier,
    int id,
  ) async {
    try {
      await notifier.softDelete(id);
    } on EntityInUseException catch (e) {
      _showErrorSnackBar(e.message);
    }
  }

  Future<void> _handleHardDelete(
    IngredientListNotifier notifier,
    Ingredient ingredient,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить ингредиент безвозвратно?'),
        content: Text('«${ingredient.name}» будет удалён из справочника.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Удалить навсегда'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await notifier.hardDelete(ingredient.id);
      } on EntityInUseException catch (e) {
        _showErrorSnackBar(e.message);
      }
    }
  }

  Future<void> _confirmBulkDelete(IngredientListNotifier notifier) async {
    final count = notifier.selected.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Перевести ингредиенты в архив?'),
        content: Text('Выбрано позиций: $count.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('В архив'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await notifier.deleteSelected();
      } on EntityInUseException catch (e) {
        _showErrorSnackBar(e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<IngredientListNotifier>();
    final query = notifier.query;
    final isCompact = screenSizeOf(context) == ScreenSize.compact;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Справочник ингредиентов и специй'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton.icon(
              onPressed: () => context.push('/ingredients/new'),
              icon: const Icon(Icons.add),
              label: const Text('Новый ингредиент'),
            ),
          ),
          IconButton(
            tooltip: 'Обновить',
            icon: const Icon(Icons.refresh),
            onPressed: () => notifier.load(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 260,
                    child: DebouncedSearchField(
                      value: query.search,
                      hintText: 'Название или иероглифы...',
                      onChanged: (val) =>
                          _navigateWithQuery(query.copyWith(search: val)),
                    ),
                  ),
                  SizedBox(
                    width: 210,
                    child: DropdownButtonFormField<String?>(
                      initialValue: _categories.contains(query.category)
                          ? query.category
                          : null,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Категория продукта',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Все категории'),
                        ),
                        for (final cat in _categories)
                          DropdownMenuItem<String?>(
                            value: cat,
                            child: Text(cat),
                          ),
                      ],
                      onChanged: (val) =>
                          _navigateWithQuery(query.copyWith(category: val)),
                    ),
                  ),
                  FilterChip(
                    label: const Text('Только аллергены'),
                    avatar: const Icon(Icons.warning_amber_rounded, size: 18),
                    selected: query.onlyAllergens,
                    onSelected: (val) =>
                        _navigateWithQuery(query.copyWith(onlyAllergens: val)),
                  ),
                  FilterChip(
                    label: const Text('Показать архив'),
                    selected: query.includeDeleted,
                    onSelected: (val) =>
                        _navigateWithQuery(query.copyWith(includeDeleted: val)),
                  ),
                  if (query.search.isNotEmpty ||
                      query.category != null ||
                      query.onlyAllergens ||
                      query.includeDeleted)
                    TextButton.icon(
                      onPressed: () =>
                          _navigateWithQuery(const IngredientQuery()),
                      icon: const Icon(Icons.clear_all),
                      label: const Text('Сбросить'),
                    ),
                ],
              ),
            ),
          ),
          if (notifier.hasSelection)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Выбрано: ${notifier.selected.length}'),
                  FilledButton.icon(
                    onPressed: () => _confirmBulkDelete(notifier),
                    icon: const Icon(Icons.archive_outlined),
                    label: const Text('В архив выбранных'),
                  ),
                ],
              ),
            ),
          const Divider(height: 1),
          Expanded(
            child: switch (notifier.status) {
              LoadStatus.idle || LoadStatus.loading =>
                const LoadingStateView(message: 'Загружаем ингредиенты...'),
              LoadStatus.error => ErrorStateView(
                  message: notifier.error ?? 'Ошибка загрузки',
                  onRetry: () => notifier.load(),
                ),
              LoadStatus.success when notifier.result.items.isEmpty =>
                EmptyStateView(
                  title: 'Ингредиенты не найдены',
                  onResetFilters: () =>
                      _navigateWithQuery(const IngredientQuery()),
                ),
              LoadStatus.success => isCompact
                  ? _buildCards(context, notifier)
                  : _buildTable(context, notifier),
            },
          ),
          if (notifier.status == LoadStatus.success &&
              notifier.result.total > 0)
            PaginationBar(
              pageResult: notifier.result,
              onPageChanged: (page) =>
                  _navigateWithQuery(query.copyWith(page: page)),
              onSizeChanged: (size) =>
                  _navigateWithQuery(query.copyWith(size: size, page: 1)),
            ),
        ],
      ),
    );
  }

  Widget _buildTable(BuildContext context, IngredientListNotifier notifier) {
    final query = notifier.query;
    return EntityTable<Ingredient>(
      items: notifier.result.items,
      idOf: (i) => i.id,
      isDeletedOf: (i) => i.isDeleted,
      selected: notifier.selected,
      onToggleSelect: notifier.toggleSelection,
      onToggleSelectAll: notifier.toggleSelectAllOnPage,
      sortField: query.sortField,
      sortAscending: query.sortAscending,
      onSort: (field) => _navigateWithQuery(
        query.copyWith(
          sortField: field,
          sortAscending:
              field == query.sortField ? !query.sortAscending : true,
        ),
      ),
      onRowTap: (i) => context.push('/ingredients/${i.id}/edit'),
      columns: [
        TableColumnSpec<Ingredient>(
          label: 'Ингредиент',
          sortField: 'name',
          build: (i) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                i.name,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  decoration: i.isDeleted ? TextDecoration.lineThrough : null,
                ),
              ),
              if (i.isDeleted) ...[
                const SizedBox(width: 6),
                const Chip(
                  label: Text('Архив', style: TextStyle(fontSize: 11)),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ],
          ),
        ),
        TableColumnSpec<Ingredient>(
          label: 'Китайское название',
          build: (i) => Text(i.chineseName),
        ),
        TableColumnSpec<Ingredient>(
          label: 'Категория',
          sortField: 'category',
          build: (i) => Text(i.category),
        ),
        TableColumnSpec<Ingredient>(
          label: 'Аллерген',
          sortField: 'allergen',
          build: (i) => i.isAllergen
              ? Chip(
                  avatar: Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  label: const Text('Аллерген', style: TextStyle(fontSize: 12)),
                  visualDensity: VisualDensity.compact,
                )
              : const Text('—'),
        ),
      ],
      actions: (i) => [
        IconButton(
          tooltip: 'Редактировать',
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => context.push('/ingredients/${i.id}/edit'),
        ),
        if (!i.isDeleted)
          IconButton(
            tooltip: 'В архив',
            icon: const Icon(Icons.archive_outlined),
            onPressed: () => _handleSoftDelete(notifier, i.id),
          )
        else ...[
          IconButton(
            tooltip: 'Восстановить',
            icon: const Icon(Icons.restore_from_trash),
            onPressed: () => notifier.restore(i.id),
          ),
          IconButton(
            tooltip: 'Удалить навсегда',
            icon: Icon(
              Icons.delete_forever,
              color: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => _handleHardDelete(notifier, i),
          ),
        ],
      ],
    );
  }

  Widget _buildCards(BuildContext context, IngredientListNotifier notifier) {
    final items = notifier.result.items;
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final i = items[index];
        return Card(
          child: ListTile(
            onTap: () => context.push('/ingredients/${i.id}/edit'),
            title: Text(
              '${i.name} (${i.chineseName})',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${i.category}${i.isAllergen ? ' • Аллерген' : ''}',
            ),
            trailing: const Icon(Icons.edit_outlined),
          ),
        );
      },
    );
  }
}