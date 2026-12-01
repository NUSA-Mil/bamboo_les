import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/breakpoints.dart';
import '../../models/dish.dart';
import '../../models/dish_query.dart';
import '../../state/dish_list_notifier.dart';
import '../../state/load_status.dart';
import '../../widgets/debounced_search_field.dart';
import '../../widgets/entity_table.dart';
import '../../widgets/pagination_bar.dart';
import '../../widgets/state_views.dart';

class DishListScreen extends StatefulWidget {
  final DishQuery query;

  const DishListScreen({
    super.key,
    required this.query,
  });

  @override
  State<DishListScreen> createState() => _DishListScreenState();
}

class _DishListScreenState extends State<DishListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<DishListNotifier>().syncWithQuery(widget.query);
      }
    });
  }

  @override
  void didUpdateWidget(covariant DishListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<DishListNotifier>().syncWithQuery(widget.query);
        }
      });
    }
  }

  void _navigateWithQuery(DishQuery nextQuery) {
    final params = nextQuery.toQueryParameters();
    final uri = Uri(
      path: '/dishes',
      queryParameters: params.isEmpty ? null : params,
    );
    context.go(uri.toString());
  }

  Future<void> _confirmBulkDelete(DishListNotifier notifier) async {
    final count = notifier.selected.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Перенести в архив?'),
        content: Text(
          'Выбрано блюд: $count. Они будут скрыты из основного меню (логическое удаление), но их можно будет восстановить.',
        ),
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
      final deleted = await notifier.deleteSelected();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Перенесено в архив: $deleted')),
        );
      }
    }
  }

  Future<void> _confirmHardDelete(DishListNotifier notifier, Dish dish) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить безвозвратно?'),
        content: Text(
          'Блюдо «${dish.title}» будет удалено навсегда без возможности восстановления.',
        ),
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
      await notifier.hardDelete(dish.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Блюдо «${dish.title}» удалено навсегда')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<DishListNotifier>();
    final query = notifier.query;
    final isCompact = screenSizeOf(context) == ScreenSize.compact;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Меню ресторана «Бамбуковый Лес»'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton.icon(
              onPressed: () => context.push('/dishes/new'),
              icon: const Icon(Icons.add),
              label: const Text('Новое блюдо'),
            ),
          ),
          IconButton(
            tooltip: 'Имитировать ошибку загрузки',
            icon: const Icon(Icons.bug_report_outlined),
            onPressed: () => notifier.simulateError(),
          ),
          IconButton(
            tooltip: 'Обновить список',
            icon: const Icon(Icons.refresh),
            onPressed: () => notifier.load(),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFiltersPanel(context, notifier, query),
          if (notifier.hasSelection) _buildSelectionBanner(context, notifier),
          const Divider(height: 1),
          Expanded(
            child: _buildBody(context, notifier, isCompact),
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

  Widget _buildFiltersPanel(
    BuildContext context,
    DishListNotifier notifier,
    DishQuery query,
  ) {
    final hasActiveFilters = query.search.isNotEmpty ||
        query.regionId != null ||
        query.chefId != null ||
        query.category != null ||
        query.maxSpiciness != null ||
        query.onlyVegetarian ||
        query.includeDeleted;

    return Padding(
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
                hintText: 'Название, пиньинь или код...',
                onChanged: (val) =>
                    _navigateWithQuery(query.copyWith(search: val)),
              ),
            ),
            SizedBox(
              width: 220,
              child: DropdownButtonFormField<int?>(
                initialValue: query.regionId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Регион кухни',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Все регионы'),
                  ),
                  for (final region in notifier.regions)
                    DropdownMenuItem<int?>(
                      value: region.id,
                      child: Text(
                        '${region.name} (${region.chineseName})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (val) =>
                    _navigateWithQuery(query.copyWith(regionId: val)),
              ),
            ),
            SizedBox(
              width: 200,
              child: DropdownButtonFormField<int?>(
                initialValue: query.chefId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Шеф-повар',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Все шефы'),
                  ),
                  for (final chef in notifier.chefs)
                    DropdownMenuItem<int?>(
                      value: chef.id,
                      child: Text(
                        chef.fullName,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (val) =>
                    _navigateWithQuery(query.copyWith(chefId: val)),
              ),
            ),
            SizedBox(
              width: 190,
              child: DropdownButtonFormField<DishCategory?>(
                initialValue: query.category,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Категория',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem<DishCategory?>(
                    value: null,
                    child: Text('Все категории'),
                  ),
                  for (final cat in DishCategory.values)
                    DropdownMenuItem<DishCategory?>(
                      value: cat,
                      child: Text(cat.label),
                    ),
                ],
                onChanged: (val) =>
                    _navigateWithQuery(query.copyWith(category: val)),
              ),
            ),
            SizedBox(
              width: 175,
              child: DropdownButtonFormField<int?>(
                initialValue: query.maxSpiciness,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Острота',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: const [
                  DropdownMenuItem<int?>(value: null, child: Text('Любая')),
                  DropdownMenuItem<int?>(
                    value: 0,
                    child: Text('Без остроты (0)'),
                  ),
                  DropdownMenuItem<int?>(
                    value: 2,
                    child: Text('Умеренно (до 2)'),
                  ),
                  DropdownMenuItem<int?>(
                    value: 4,
                    child: Text('Остро (до 4)'),
                  ),
                ],
                onChanged: (val) =>
                    _navigateWithQuery(query.copyWith(maxSpiciness: val)),
              ),
            ),
            FilterChip(
              label: const Text('Вегетарианское'),
              avatar: const Icon(Icons.eco_outlined, size: 18),
              selected: query.onlyVegetarian,
              onSelected: (val) =>
                  _navigateWithQuery(query.copyWith(onlyVegetarian: val)),
            ),
            FilterChip(
              label: const Text('Показать архив'),
              avatar: const Icon(Icons.archive_outlined, size: 18),
              selected: query.includeDeleted,
              onSelected: (val) =>
                  _navigateWithQuery(query.copyWith(includeDeleted: val)),
            ),
            if (hasActiveFilters)
              TextButton.icon(
                onPressed: () => _navigateWithQuery(
                  DishQuery(
                    sortField: query.sortField,
                    sortAscending: query.sortAscending,
                    size: query.size,
                  ),
                ),
                icon: const Icon(Icons.clear_all),
                label: const Text('Сбросить'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionBanner(
    BuildContext context,
    DishListNotifier notifier,
  ) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: theme.colorScheme.secondaryContainer,
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Выбрано блюд: ${notifier.selected.length}',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSecondaryContainer,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: notifier.clearSelection,
                child: const Text('Снять выделение'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () => _confirmBulkDelete(notifier),
                icon: const Icon(Icons.archive_outlined),
                label: const Text('В архив выбранные'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    DishListNotifier notifier,
    bool isCompact,
  ) {
    return switch (notifier.status) {
      LoadStatus.idle || LoadStatus.loading =>
        const LoadingStateView(message: 'Загружаем блюда меню...'),
      LoadStatus.error => ErrorStateView(
          message: notifier.error ?? 'Неизвестная ошибка',
          onRetry: () => notifier.load(),
        ),
      LoadStatus.success when notifier.result.items.isEmpty => EmptyStateView(
          title: 'Блюда не найдены',
          subtitle:
              'По заданным параметрам поиска и фильтрам в меню ничего не найдено.',
          onResetFilters: () => _navigateWithQuery(const DishQuery()),
        ),
      LoadStatus.success => isCompact
          ? _buildCardsList(context, notifier)
          : _buildTable(context, notifier),
    };
  }

  Widget _buildTable(BuildContext context, DishListNotifier notifier) {
    final query = notifier.query;

    return EntityTable<Dish>(
      items: notifier.result.items,
      idOf: (d) => d.id,
      isDeletedOf: (d) => d.isDeleted,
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
      onRowTap: (dish) => context.push('/dishes/${dish.id}'),
      columns: [
        TableColumnSpec<Dish>(
          label: 'Код',
          sortField: 'articleCode',
          build: (d) => Text(
            d.articleCode,
            style: const TextStyle(fontFamily: 'monospace'),
          ),
        ),
        TableColumnSpec<Dish>(
          label: 'Блюдо',
          sortField: 'title',
          build: (d) => ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        d.title,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          decoration:
                              d.isDeleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                    if (d.isVegetarian) ...[
                      const SizedBox(width: 6),
                      const Tooltip(
                        message: 'Вегетарианское блюдо',
                        child: Icon(Icons.eco, size: 16, color: Colors.green),
                      ),
                    ],
                    if (d.isDeleted) ...[
                      const SizedBox(width: 6),
                      const Chip(
                        label: Text('Архив', style: TextStyle(fontSize: 11)),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ],
                ),
                Text(
                  d.originalTitle,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ),
        TableColumnSpec<Dish>(
          label: 'Регион',
          build: (d) {
            final region = notifier.regionById(d.regionId);
            return Text(region?.name ?? '—');
          },
        ),
        TableColumnSpec<Dish>(
          label: 'Категория',
          build: (d) => Text(d.category.label),
        ),
        TableColumnSpec<Dish>(
          label: 'Острота',
          sortField: 'spiciness',
          build: (d) => _SpiceBadge(level: d.spicinessLevel),
        ),
        TableColumnSpec<Dish>(
          label: 'Выход, г',
          sortField: 'weight',
          numeric: true,
          build: (d) => Text('${d.weightGrams} г'),
        ),
        TableColumnSpec<Dish>(
          label: 'Цена, ₽',
          sortField: 'price',
          numeric: true,
          build: (d) => Text(
            '${d.price} ₽',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
      actions: (dish) => [
        IconButton(
          tooltip: 'Карточка блюда',
          icon: const Icon(Icons.visibility_outlined),
          onPressed: () => context.push('/dishes/${dish.id}'),
        ),
        IconButton(
          tooltip: 'Редактировать',
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => context.push('/dishes/${dish.id}/edit'),
        ),
        if (!dish.isDeleted)
          IconButton(
            tooltip: 'Убрать в архив (логическое удаление)',
            icon: const Icon(Icons.archive_outlined),
            onPressed: () => notifier.softDelete(dish.id),
          )
        else ...[
          IconButton(
            tooltip: 'Восстановить в меню',
            icon: const Icon(Icons.restore_from_trash),
            onPressed: () => notifier.restore(dish.id),
          ),
          IconButton(
            tooltip: 'Удалить навсегда',
            icon: Icon(
              Icons.delete_forever,
              color: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => _confirmHardDelete(notifier, dish),
          ),
        ],
      ],
    );
  }

  Widget _buildCardsList(BuildContext context, DishListNotifier notifier) {
    final items = notifier.result.items;
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final dish = items[index];
        final region = notifier.regionById(dish.regionId);
        final isSelected = notifier.selected.contains(dish.id);

        return Card(
          color: dish.isDeleted
              ? Theme.of(context)
                  .colorScheme
                  .errorContainer
                  .withValues(alpha: 0.2)
              : null,
          child: InkWell(
            onTap: () => context.push('/dishes/${dish.id}'),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (!dish.isDeleted)
                        Checkbox(
                          value: isSelected,
                          onChanged: (_) => notifier.toggleSelection(dish.id),
                        ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${dish.articleCode} • ${dish.title}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              dish.originalTitle,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${dish.price} ₽',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Chip(
                        label: Text(region?.name ?? 'Регион'),
                        visualDensity: VisualDensity.compact,
                      ),
                      Chip(
                        label: Text(dish.category.label),
                        visualDensity: VisualDensity.compact,
                      ),
                      Chip(
                        label: Text('${dish.weightGrams} г'),
                        visualDensity: VisualDensity.compact,
                      ),
                      _SpiceBadge(level: dish.spicinessLevel),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () =>
                            context.push('/dishes/${dish.id}/edit'),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Изменить'),
                      ),
                      const SizedBox(width: 8),
                      if (!dish.isDeleted)
                        TextButton.icon(
                          onPressed: () => notifier.softDelete(dish.id),
                          icon: const Icon(Icons.archive_outlined, size: 18),
                          label: const Text('В архив'),
                        )
                      else ...[
                        TextButton.icon(
                          onPressed: () => notifier.restore(dish.id),
                          icon: const Icon(Icons.restore, size: 18),
                          label: const Text('Восстановить'),
                        ),
                        TextButton.icon(
                          onPressed: () => _confirmHardDelete(notifier, dish),
                          icon: const Icon(Icons.delete_forever, size: 18),
                          label: const Text('Удалить'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SpiceBadge extends StatelessWidget {
  final int level;

  const _SpiceBadge({required this.level});

  @override
  Widget build(BuildContext context) {
    if (level == 0) {
      return const Text('Не острое', style: TextStyle(color: Colors.grey));
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < level; i++)
          const Icon(
            Icons.local_fire_department,
            size: 16,
            color: Colors.deepOrange,
          ),
      ],
    );
  }
}