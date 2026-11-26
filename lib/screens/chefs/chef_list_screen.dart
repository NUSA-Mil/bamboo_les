import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/breakpoints.dart';
import '../../models/chef.dart';
import '../../models/chef_query.dart';
import '../../state/chef_list_notifier.dart';
import '../../state/load_status.dart';
import '../../widgets/debounced_search_field.dart';
import '../../widgets/entity_table.dart';
import '../../widgets/pagination_bar.dart';
import '../../widgets/state_views.dart';

class ChefListScreen extends StatefulWidget {
  final ChefQuery query;

  const ChefListScreen({
    super.key,
    required this.query,
  });

  @override
  State<ChefListScreen> createState() => _ChefListScreenState();
}

class _ChefListScreenState extends State<ChefListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ChefListNotifier>().syncWithQuery(widget.query);
      }
    });
  }

  @override
  void didUpdateWidget(covariant ChefListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<ChefListNotifier>().syncWithQuery(widget.query);
        }
      });
    }
  }

  void _navigateWithQuery(ChefQuery nextQuery) {
    final params = nextQuery.toQueryParameters();
    final uri = Uri(
      path: '/chefs',
      queryParameters: params.isEmpty ? null : params,
    );
    context.go(uri.toString());
  }

  Future<void> _confirmBulkDelete(ChefListNotifier notifier) async {
    final count = notifier.selected.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Перевести в архив?'),
        content: Text('Выбрано шеф-поваров: $count.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Подтвердить'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await notifier.deleteSelected();
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<ChefListNotifier>();
    final query = notifier.query;
    final isCompact = screenSizeOf(context) == ScreenSize.compact;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Шеф-повара ресторана'),
        actions: [
          IconButton(
            tooltip: 'Имитировать ошибку загрузки',
            icon: const Icon(Icons.bug_report_outlined),
            onPressed: () => notifier.simulateError(),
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
          _buildFilters(context, notifier, query),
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

  Widget _buildFilters(
    BuildContext context,
    ChefListNotifier notifier,
    ChefQuery query,
  ) {
    final hasFilters = query.search.isNotEmpty ||
        query.specialtyRegionId != null ||
        query.minExperience != null ||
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
                hintText: 'Имя шефа, город или разряд...',
                onChanged: (val) =>
                    _navigateWithQuery(query.copyWith(search: val)),
              ),
            ),
            SizedBox(
              width: 220,
              child: DropdownButtonFormField<int?>(
                initialValue: query.specialtyRegionId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Специализация (регион)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Все регионы'),
                  ),
                  for (final r in notifier.regions)
                    DropdownMenuItem<int?>(
                      value: r.id,
                      child: Text(r.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (val) =>
                    _navigateWithQuery(query.copyWith(specialtyRegionId: val)),
              ),
            ),
            SizedBox(
              width: 180,
              child: DropdownButtonFormField<int?>(
                initialValue: query.minExperience,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Минимальный стаж',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: const [
                  DropdownMenuItem<int?>(value: null, child: Text('Любой')),
                  DropdownMenuItem<int?>(value: 15, child: Text('От 15 лет')),
                  DropdownMenuItem<int?>(value: 20, child: Text('От 20 лет')),
                ],
                onChanged: (val) =>
                    _navigateWithQuery(query.copyWith(minExperience: val)),
              ),
            ),
            FilterChip(
              label: const Text('Показать архив'),
              selected: query.includeDeleted,
              onSelected: (val) =>
                  _navigateWithQuery(query.copyWith(includeDeleted: val)),
            ),
            if (hasFilters)
              TextButton.icon(
                onPressed: () => _navigateWithQuery(const ChefQuery()),
                icon: const Icon(Icons.clear_all),
                label: const Text('Сбросить'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ChefListNotifier notifier,
    bool isCompact,
  ) {
    return switch (notifier.status) {
      LoadStatus.idle || LoadStatus.loading =>
        const LoadingStateView(message: 'Загружаем состав кухни...'),
      LoadStatus.error => ErrorStateView(
          message: notifier.error ?? 'Ошибка загрузки',
          onRetry: () => notifier.load(),
        ),
      LoadStatus.success when notifier.result.items.isEmpty => EmptyStateView(
          title: 'Шеф-повара не найдены',
          onResetFilters: () => _navigateWithQuery(const ChefQuery()),
        ),
      LoadStatus.success => isCompact
          ? _buildCards(context, notifier)
          : _buildTable(context, notifier),
    };
  }

  Widget _buildTable(BuildContext context, ChefListNotifier notifier) {
    final query = notifier.query;

    return EntityTable<Chef>(
      items: notifier.result.items,
      idOf: (c) => c.id,
      isDeletedOf: (c) => c.isDeleted,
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
      onRowTap: (chef) => context.push('/chefs/${chef.id}'),
      columns: [
        TableColumnSpec<Chef>(
          label: 'Шеф-повар',
          sortField: 'fullName',
          build: (c) => Text(
            c.fullName,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              decoration: c.isDeleted ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
        TableColumnSpec<Chef>(
          label: 'Должность',
          sortField: 'rank',
          build: (c) => Text(c.rank),
        ),
        TableColumnSpec<Chef>(
          label: 'Родной город',
          sortField: 'hometown',
          build: (c) => Text(c.hometown),
        ),
        TableColumnSpec<Chef>(
          label: 'Регион кухни',
          build: (c) {
            final region = notifier.regionById(c.specialtyRegionId);
            return Text(region?.name ?? '—');
          },
        ),
        TableColumnSpec<Chef>(
          label: 'Стаж, лет',
          sortField: 'experience',
          numeric: true,
          build: (c) => Text('${c.experienceYears}'),
        ),
      ],
      actions: (chef) => [
        IconButton(
          tooltip: 'Карточка шефа',
          icon: const Icon(Icons.visibility_outlined),
          onPressed: () => context.push('/chefs/${chef.id}'),
        ),
        if (!chef.isDeleted)
          IconButton(
            tooltip: 'В архив',
            icon: const Icon(Icons.archive_outlined),
            onPressed: () => notifier.softDelete(chef.id),
          )
        else ...[
          IconButton(
            tooltip: 'Восстановить',
            icon: const Icon(Icons.restore_from_trash),
            onPressed: () => notifier.restore(chef.id),
          ),
          IconButton(
            tooltip: 'Удалить навсегда',
            icon: Icon(
              Icons.delete_forever,
              color: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => notifier.hardDelete(chef.id),
          ),
        ],
      ],
    );
  }

  Widget _buildCards(BuildContext context, ChefListNotifier notifier) {
    final items = notifier.result.items;
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final chef = items[index];
        final region = notifier.regionById(chef.specialtyRegionId);
        return Card(
          child: ListTile(
            onTap: () => context.push('/chefs/${chef.id}'),
            leading: const CircleAvatar(child: Icon(Icons.soup_kitchen)),
            title: Text(
              chef.fullName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${chef.rank} • ${chef.hometown}\n${region?.name ?? ''} • Стаж: ${chef.experienceYears} лет',
            ),
            isThreeLine: true,
            trailing: const Icon(Icons.chevron_right),
          ),
        );
      },
    );
  }
}