import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/breakpoints.dart';
import '../../models/club_member.dart';
import '../../models/club_member_query.dart';
import '../../state/club_member_list_notifier.dart';
import '../../state/load_status.dart';
import '../../widgets/debounced_search_field.dart';
import '../../widgets/entity_table.dart';
import '../../widgets/pagination_bar.dart';
import '../../widgets/state_views.dart';

class ClubMemberListScreen extends StatefulWidget {
  final ClubMemberQuery query;

  const ClubMemberListScreen({
    super.key,
    required this.query,
  });

  @override
  State<ClubMemberListScreen> createState() => _ClubMemberListScreenState();
}

class _ClubMemberListScreenState extends State<ClubMemberListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ClubMemberListNotifier>().syncWithQuery(widget.query);
      }
    });
  }

  @override
  void didUpdateWidget(covariant ClubMemberListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<ClubMemberListNotifier>().syncWithQuery(widget.query);
        }
      });
    }
  }

  void _navigateWithQuery(ClubMemberQuery nextQuery) {
    final params = nextQuery.toQueryParameters();
    final uri = Uri(
      path: '/club',
      queryParameters: params.isEmpty ? null : params,
    );
    context.go(uri.toString());
  }

  Future<void> _confirmBulkDelete(ClubMemberListNotifier notifier) async {
    final count = notifier.selected.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Перевести резидентов в архив?'),
        content: Text('Выбрано членов клуба: $count.'),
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

  Future<void> _confirmHardDelete(
    ClubMemberListNotifier notifier,
    ClubMember member,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить анкету безвозвратно?'),
        content: Text(
          'Анкета «${member.fullName}» и клубная карта ${member.card.cardNumber} будут удалены навсегда.',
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
      await notifier.hardDelete(member.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Резидент «${member.fullName}» удалён')),
        );
      }
    }
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d.$m.${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<ClubMemberListNotifier>();
    final query = notifier.query;
    final isCompact = screenSizeOf(context) == ScreenSize.compact;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Закрытый клуб «Бамбуковый Лес»'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton.icon(
              onPressed: () => context.push('/club/new'),
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Новый член клуба'),
            ),
          ),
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
                        label: const Text('В архив выбранных'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          const Divider(height: 1),
          Expanded(child: _buildBody(context, notifier, isCompact)),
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
    ClubMemberListNotifier notifier,
    ClubMemberQuery query,
  ) {
    final hasFilters = query.search.isNotEmpty ||
        query.tier != null ||
        query.favoriteRegionId != null ||
        query.onlyActiveCards ||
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
                hintText: 'ФИО, email, телефон или карта BF-...',
                onChanged: (val) =>
                    _navigateWithQuery(query.copyWith(search: val)),
              ),
            ),
            SizedBox(
              width: 210,
              child: DropdownButtonFormField<ClubTier?>(
                initialValue: query.tier,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Уровень карты',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem<ClubTier?>(
                    value: null,
                    child: Text('Все уровни'),
                  ),
                  for (final t in ClubTier.values)
                    DropdownMenuItem<ClubTier?>(
                      value: t,
                      child: Text(t.label),
                    ),
                ],
                onChanged: (val) =>
                    _navigateWithQuery(query.copyWith(tier: val)),
              ),
            ),
            SizedBox(
              width: 210,
              child: DropdownButtonFormField<int?>(
                initialValue: query.favoriteRegionId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Любимая кухня',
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
                    _navigateWithQuery(query.copyWith(favoriteRegionId: val)),
              ),
            ),
            FilterChip(
              label: const Text('Только действующие карты'),
              selected: query.onlyActiveCards,
              onSelected: (val) =>
                  _navigateWithQuery(query.copyWith(onlyActiveCards: val)),
            ),
            FilterChip(
              label: const Text('Показать архив'),
              selected: query.includeDeleted,
              onSelected: (val) =>
                  _navigateWithQuery(query.copyWith(includeDeleted: val)),
            ),
            if (hasFilters)
              TextButton.icon(
                onPressed: () => _navigateWithQuery(const ClubMemberQuery()),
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
    ClubMemberListNotifier notifier,
    bool isCompact,
  ) {
    return switch (notifier.status) {
      LoadStatus.idle || LoadStatus.loading =>
        const LoadingStateView(message: 'Загружаем реестр резидентов клуба...'),
      LoadStatus.error => ErrorStateView(
          message: notifier.error ?? 'Ошибка загрузки',
          onRetry: () => notifier.load(),
        ),
      LoadStatus.success when notifier.result.items.isEmpty => EmptyStateView(
          title: 'Члены клуба не найдены',
          onResetFilters: () => _navigateWithQuery(const ClubMemberQuery()),
        ),
      LoadStatus.success => isCompact
          ? _buildCards(context, notifier)
          : _buildTable(context, notifier),
    };
  }

  Widget _buildTable(BuildContext context, ClubMemberListNotifier notifier) {
    final query = notifier.query;

    return EntityTable<ClubMember>(
      items: notifier.result.items,
      idOf: (m) => m.id,
      isDeletedOf: (m) => m.isDeleted,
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
      onRowTap: (member) => context.push('/club/${member.id}'),
      columns: [
        TableColumnSpec<ClubMember>(
          label: 'Карта (1:1)',
          sortField: 'cardNumber',
          build: (m) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                m.card.cardNumber,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (m.card.isBlocked) ...[
                const SizedBox(width: 6),
                Icon(
                  Icons.block,
                  size: 16,
                  color: Theme.of(context).colorScheme.error,
                ),
              ],
            ],
          ),
        ),
        TableColumnSpec<ClubMember>(
          label: 'Резидент клуба',
          sortField: 'fullName',
          build: (m) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      m.fullName,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        decoration:
                            m.isDeleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  if (m.isDeleted) ...[
                    const SizedBox(width: 6),
                    const Chip(
                      label: Text('Архив', style: TextStyle(fontSize: 11)),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ],
              ),
              Text(
                '${m.email} • ${m.phone}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
        TableColumnSpec<ClubMember>(
          label: 'Уровень',
          sortField: 'tier',
          build: (m) => Chip(
            label: Text(
              '${m.card.tier.label} (−${m.card.tier.discountPercent}%)',
              style: const TextStyle(fontSize: 12),
            ),
            visualDensity: VisualDensity.compact,
          ),
        ),
        TableColumnSpec<ClubMember>(
          label: 'Любимая кухня',
          build: (m) {
            final region = notifier.regionById(m.favoriteRegionId);
            return Text(region?.name ?? 'Не выбрана');
          },
        ),
        TableColumnSpec<ClubMember>(
          label: 'Действует до',
          sortField: 'expiresAt',
          build: (m) => Text(
            _formatDate(m.card.expiresAt),
            style: TextStyle(
              color: m.card.isExpired ? Theme.of(context).colorScheme.error : null,
              fontWeight: m.card.isExpired ? FontWeight.w600 : null,
            ),
          ),
        ),
      ],
      actions: (member) => [
        IconButton(
          tooltip: 'Карточка резидента',
          icon: const Icon(Icons.visibility_outlined),
          onPressed: () => context.push('/club/${member.id}'),
        ),
        IconButton(
          tooltip: 'Редактировать',
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => context.push('/club/${member.id}/edit'),
        ),
        if (!member.isDeleted)
          IconButton(
            tooltip: 'В архив',
            icon: const Icon(Icons.archive_outlined),
            onPressed: () => notifier.softDelete(member.id),
          )
        else ...[
          IconButton(
            tooltip: 'Восстановить',
            icon: const Icon(Icons.restore_from_trash),
            onPressed: () => notifier.restore(member.id),
          ),
          IconButton(
            tooltip: 'Удалить навсегда',
            icon: Icon(
              Icons.delete_forever,
              color: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => _confirmHardDelete(notifier, member),
          ),
        ],
      ],
    );
  }

  Widget _buildCards(BuildContext context, ClubMemberListNotifier notifier) {
    final items = notifier.result.items;
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final member = items[index];
        final region = notifier.regionById(member.favoriteRegionId);
        return Card(
          color: member.isDeleted
              ? Theme.of(context)
                  .colorScheme
                  .errorContainer
                  .withValues(alpha: 0.2)
              : null,
          child: InkWell(
            onTap: () => context.push('/club/${member.id}'),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        child: Icon(Icons.card_membership),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              member.fullName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              '${member.card.cardNumber} • ${member.card.tier.label} (−${member.card.tier.discountPercent}%)',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('${member.email} • ${member.phone}'),
                  if (region != null) Text('Любимая кухня: ${region.name}'),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () =>
                            context.push('/club/${member.id}/edit'),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Изменить'),
                      ),
                      const SizedBox(width: 8),
                      if (!member.isDeleted)
                        TextButton.icon(
                          onPressed: () => notifier.softDelete(member.id),
                          icon: const Icon(Icons.archive_outlined, size: 18),
                          label: const Text('В архив'),
                        )
                      else ...[
                        TextButton.icon(
                          onPressed: () => notifier.restore(member.id),
                          icon: const Icon(Icons.restore, size: 18),
                          label: const Text('Восстановить'),
                        ),
                        TextButton.icon(
                          onPressed: () =>
                              _confirmHardDelete(notifier, member),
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