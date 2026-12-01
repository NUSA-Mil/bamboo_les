import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/breakpoints.dart';
import '../../core/exceptions.dart';
import '../../models/region.dart';
import '../../models/region_query.dart';
import '../../state/load_status.dart';
import '../../state/region_list_notifier.dart';
import '../../widgets/debounced_search_field.dart';
import '../../widgets/entity_table.dart';
import '../../widgets/pagination_bar.dart';
import '../../widgets/state_views.dart';

class RegionListScreen extends StatefulWidget {
  final RegionQuery query;

  const RegionListScreen({super.key, required this.query});

  @override
  State<RegionListScreen> createState() => _RegionListScreenState();
}

class _RegionListScreenState extends State<RegionListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<RegionListNotifier>().syncWithQuery(widget.query);
      }
    });
  }

  @override
  void didUpdateWidget(covariant RegionListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<RegionListNotifier>().syncWithQuery(widget.query);
        }
      });
    }
  }

  void _navigateWithQuery(RegionQuery nextQuery) {
    final params = nextQuery.toQueryParameters();
    final uri = Uri(
      path: '/regions',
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

  Future<void> _handleSoftDelete(RegionListNotifier notifier, int id) async {
    try {
      await notifier.softDelete(id);
    } on EntityInUseException catch (e) {
      _showErrorSnackBar(e.message);
    }
  }

  Future<void> _handleHardDelete(
    RegionListNotifier notifier,
    CuisineRegion region,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить регион безвозвратно?'),
        content: Text('Регион «${region.name}» будет удалён навсегда.'),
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
        await notifier.hardDelete(region.id);
      } on EntityInUseException catch (e) {
        _showErrorSnackBar(e.message);
      }
    }
  }

  Future<void> _confirmBulkDelete(RegionListNotifier notifier) async {
    final count = notifier.selected.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Перевести регионы в архив?'),
        content: Text('Выбрано регионов: $count.'),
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
    final notifier = context.watch<RegionListNotifier>();
    final query = notifier.query;
    final isCompact = screenSizeOf(context) == ScreenSize.compact;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Регионы китайской кухни'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton.icon(
              onPressed: () => context.push('/regions/new'),
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text('Новый регион'),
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
                      hintText: 'Название, иероглифы или код...',
                      onChanged: (val) =>
                          _navigateWithQuery(query.copyWith(search: val)),
                    ),
                  ),
                  FilterChip(
                    label: const Text('Показать архив'),
                    selected: query.includeDeleted,
                    onSelected: (val) =>
                        _navigateWithQuery(query.copyWith(includeDeleted: val)),
                  ),
                  if (query.search.isNotEmpty || query.includeDeleted)
                    TextButton.icon(
                      onPressed: () => _navigateWithQuery(const RegionQuery()),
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
                const LoadingStateView(message: 'Загружаем регионы кухни...'),
              LoadStatus.error => ErrorStateView(
                  message: notifier.error ?? 'Ошибка загрузки',
                  onRetry: () => notifier.load(),
                ),
              LoadStatus.success when notifier.result.items.isEmpty =>
                EmptyStateView(
                  title: 'Регионы не найдены',
                  onResetFilters: () => _navigateWithQuery(const RegionQuery()),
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

  Widget _buildTable(BuildContext context, RegionListNotifier notifier) {
    final query = notifier.query;
    return EntityTable<CuisineRegion>(
      items: notifier.result.items,
      idOf: (r) => r.id,
      isDeletedOf: (r) => r.isDeleted,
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
      onRowTap: (r) => context.push('/regions/${r.id}/edit'),
      columns: [
        TableColumnSpec<CuisineRegion>(
          label: 'Код',
          sortField: 'code',
          build: (r) => Text(
            r.code,
            style: const TextStyle(fontFamily: 'monospace'),
          ),
        ),
        TableColumnSpec<CuisineRegion>(
          label: 'Региональная кухня',
          sortField: 'name',
          build: (r) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${r.name} (${r.chineseName})',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  decoration: r.isDeleted ? TextDecoration.lineThrough : null,
                ),
              ),
              if (r.isDeleted) ...[
                const SizedBox(width: 6),
                const Chip(
                  label: Text('Архив', style: TextStyle(fontSize: 11)),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ],
          ),
        ),
        TableColumnSpec<CuisineRegion>(
          label: 'Характеристика школы',
          build: (r) => SizedBox(
            width: 380,
            child: Text(
              r.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
      actions: (r) => [
        IconButton(
          tooltip: 'Редактировать',
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => context.push('/regions/${r.id}/edit'),
        ),
        if (!r.isDeleted)
          IconButton(
            tooltip: 'В архив',
            icon: const Icon(Icons.archive_outlined),
            onPressed: () => _handleSoftDelete(notifier, r.id),
          )
        else ...[
          IconButton(
            tooltip: 'Восстановить',
            icon: const Icon(Icons.restore_from_trash),
            onPressed: () => notifier.restore(r.id),
          ),
          IconButton(
            tooltip: 'Удалить навсегда',
            icon: Icon(
              Icons.delete_forever,
              color: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => _handleHardDelete(notifier, r),
          ),
        ],
      ],
    );
  }

  Widget _buildCards(BuildContext context, RegionListNotifier notifier) {
    final items = notifier.result.items;
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final r = items[index];
        return Card(
          child: ListTile(
            onTap: () => context.push('/regions/${r.id}/edit'),
            title: Text(
              '${r.name} (${r.chineseName})',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(r.description),
            trailing: const Icon(Icons.edit_outlined),
          ),
        );
      },
    );
  }
}