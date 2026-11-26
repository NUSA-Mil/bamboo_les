import 'package:flutter/material.dart';
import '../models/page_result.dart';

class PaginationBar extends StatelessWidget {
  final PageResult<dynamic> pageResult;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onSizeChanged;
  final List<int> availableSizes;

  const PaginationBar({
    super.key,
    required this.pageResult,
    required this.onPageChanged,
    required this.onSizeChanged,
    this.availableSizes = const [10, 25, 50],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = pageResult.total;
    final current = pageResult.page;
    final totalPages = pageResult.totalPages;

    final startItem = total == 0 ? 0 : (current - 1) * pageResult.size + 1;
    final endItem = (current * pageResult.size) > total
        ? total
        : (current * pageResult.size);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        border: Border(
          top: BorderSide(color: theme.dividerColor),
        ),
      ),
      child: Wrap(
        spacing: 20,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // Информация о записях
          Text(
            total == 0
                ? 'Записей: 0'
                : 'Показано $startItem–$endItem из $total (стр. $current из $totalPages)',
            style: theme.textTheme.bodyMedium,
          ),

          // Выбор размера страницы и кнопки навигации
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('На странице:', style: theme.textTheme.bodySmall),
                  const SizedBox(width: 8),
                  DropdownButton<int>(
                    value: availableSizes.contains(pageResult.size)
                        ? pageResult.size
                        : availableSizes.first,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final size in availableSizes)
                        DropdownMenuItem(
                          value: size,
                          child: Text('$size'),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null && value != pageResult.size) {
                        onSizeChanged(value);
                      }
                    },
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Первая страница',
                    icon: const Icon(Icons.first_page),
                    onPressed: pageResult.hasPrevious
                        ? () => onPageChanged(1)
                        : null,
                  ),
                  IconButton(
                    tooltip: 'Предыдущая страница',
                    icon: const Icon(Icons.chevron_left),
                    onPressed: pageResult.hasPrevious
                        ? () => onPageChanged(current - 1)
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '$current / $totalPages',
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Следующая страница',
                    icon: const Icon(Icons.chevron_right),
                    onPressed: pageResult.hasNext
                        ? () => onPageChanged(current + 1)
                        : null,
                  ),
                  IconButton(
                    tooltip: 'Последняя страница',
                    icon: const Icon(Icons.last_page),
                    onPressed: pageResult.hasNext
                        ? () => onPageChanged(totalPages)
                        : null,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}