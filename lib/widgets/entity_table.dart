import 'package:flutter/material.dart';

class TableColumnSpec<T> {
  final String label;
  final String? sortField;
  final bool numeric;
  final Widget Function(T item) build;

  const TableColumnSpec({
    required this.label,
    required this.build,
    this.sortField,
    this.numeric = false,
  });
}

class EntityTable<T> extends StatelessWidget {
  final List<TableColumnSpec<T>> columns;
  final List<T> items;
  final int Function(T item) idOf;
  final bool Function(T item)? isDeletedOf;
  final Set<int> selected;
  final ValueChanged<int>? onToggleSelect;
  final VoidCallback? onToggleSelectAll;
  final String? sortField;
  final bool sortAscending;
  final void Function(String field)? onSort;
  final void Function(T item)? onRowTap;
  final List<Widget> Function(T item)? actions;

  const EntityTable({
    super.key,
    required this.columns,
    required this.items,
    required this.idOf,
    this.isDeletedOf,
    this.selected = const {},
    this.onToggleSelect,
    this.onToggleSelectAll,
    this.sortField,
    this.sortAscending = true,
    this.onSort,
    this.onRowTap,
    this.actions,
  });

  int? get _sortColumnIndex {
    if (sortField == null) return null;
    final idx = columns.indexWhere((c) => c.sortField == sortField);
    return idx == -1 ? null : idx;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasSelection = onToggleSelect != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Scrollbar(
          thumbVisibility: true,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: DataTable(
                  showCheckboxColumn: hasSelection,
                  horizontalMargin: 16,
                  columnSpacing: 20,
                  dataRowMinHeight: 52,
                  dataRowMaxHeight: 64,
                  sortColumnIndex: _sortColumnIndex,
                  sortAscending: sortAscending,
                  onSelectAll: onToggleSelectAll != null
                      ? (_) => onToggleSelectAll!()
                      : null,
                  headingRowColor: WidgetStatePropertyAll(
                    theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.5),
                  ),
                  columns: [
                    for (final col in columns)
                      DataColumn(
                        label: Text(
                          col.label,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        numeric: col.numeric,
                        onSort: (col.sortField != null && onSort != null)
                            ? (_, _) => onSort!(col.sortField!)
                            : null,
                      ),
                    if (actions != null)
                      const DataColumn(
                        label: Text(
                          'Действия',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                  ],
                  rows: [
                    for (final item in items)
                      _buildRow(context, theme, item, hasSelection),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  DataRow _buildRow(
    BuildContext context,
    ThemeData theme,
    T item,
    bool hasSelection,
  ) {
    final id = idOf(item);
    final deleted = isDeletedOf?.call(item) ?? false;
    final isSelected = selected.contains(id);

    return DataRow(
      selected: isSelected,
      color: deleted
          ? WidgetStatePropertyAll(
              theme.colorScheme.errorContainer.withValues(alpha: 0.18),
            )
          : null,
      onSelectChanged: (hasSelection && !deleted)
          ? (_) => onToggleSelect!(id)
          : null,
      cells: [
        for (final col in columns)
          DataCell(
            col.build(item),
            onTap: onRowTap != null ? () => onRowTap!(item) : null,
          ),
        if (actions != null)
          DataCell(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: actions!(item),
            ),
          ),
      ],
    );
  }
}