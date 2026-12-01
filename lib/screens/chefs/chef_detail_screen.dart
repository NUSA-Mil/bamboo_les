import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/exceptions.dart';
import '../../models/chef.dart';
import '../../models/dish.dart';
import '../../repositories/chef_repository.dart';
import '../../repositories/dish_repository.dart';
import '../../state/chef_list_notifier.dart';
import '../../widgets/state_views.dart';

class ChefDetailScreen extends StatefulWidget {
  final int chefId;

  const ChefDetailScreen({
    super.key,
    required this.chefId,
  });

  @override
  State<ChefDetailScreen> createState() => _ChefDetailScreenState();
}

class _ChefDetailScreenState extends State<ChefDetailScreen> {
  Chef? _chef;
  List<Dish> _dishes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final chefRepo = context.read<ChefRepository>();
    final dishRepo = context.read<DishRepository>();

    final chef = await chefRepo.findById(widget.chefId);
    final dishes = chef != null
        ? await dishRepo.findByChefId(chef.id)
        : <Dish>[];

    if (mounted) {
      setState(() {
        _chef = chef;
        _dishes = dishes;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dishRepo = context.read<DishRepository>();
    final notifier = context.read<ChefListNotifier>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Назад',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/chefs');
            }
          },
        ),
        title: Text(_chef?.fullName ?? 'Карточка шеф-повара'),
        actions: [
          if (_chef != null)
            IconButton(
              tooltip: 'Редактировать шеф-повара',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await context.push('/chefs/${_chef!.id}/edit');
                if (mounted) _loadData();
              },
            ),
        ],
      ),
      body: _loading
          ? const LoadingStateView()
          : _chef == null
              ? EmptyStateView(
                  title: 'Шеф-повар не найден',
                  onResetFilters: () => context.go('/chefs'),
                )
              : _buildContent(context, _chef!, dishRepo, notifier),
    );
  }

  Widget _buildContent(
    BuildContext context,
    Chef chef,
    DishRepository dishRepo,
    ChefListNotifier notifier,
  ) {
    final region = dishRepo.findRegionById(chef.specialtyRegionId);
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Icon(
                          Icons.soup_kitchen,
                          size: 30,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              chef.fullName,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${chef.rank} • Стаж ${chef.experienceYears} лет',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (chef.isDeleted)
                        Chip(
                          backgroundColor: theme.colorScheme.errorContainer,
                          label: const Text('В архиве'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      Chip(
                        avatar: const Icon(Icons.location_on_outlined, size: 18),
                        label: Text(chef.hometown),
                      ),
                      if (region != null)
                        Chip(
                          avatar: const Icon(Icons.restaurant, size: 18),
                          label: Text('${region.name} (${region.chineseName})'),
                        ),
                    ],
                  ),
                  const Divider(height: 32),
                  Text(
                    'О мастере',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(chef.bio, style: theme.textTheme.bodyLarge),
                  const Divider(height: 32),
                  Text(
                    'Авторские позиции в меню (${_dishes.length})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_dishes.isEmpty)
                    const Text('У этого шефа пока нет активных блюд в меню.')
                  else
                    for (final dish in _dishes)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(dish.title),
                        subtitle: Text(
                          '${dish.articleCode} • ${dish.originalTitle}',
                        ),
                        trailing: Text(
                          '${dish.price} ₽',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onTap: () => context.push('/dishes/${dish.id}'),
                      ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () async {
                          await context.push('/chefs/${chef.id}/edit');
                          if (mounted) _loadData();
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Редактировать'),
                      ),
                      if (!chef.isDeleted)
                        OutlinedButton.icon(
                          onPressed: () async {
                            try {
                              await notifier.softDelete(chef.id);
                              await _loadData();
                            } on EntityInUseException catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(e.message),
                                    backgroundColor:
                                        Theme.of(context).colorScheme.error,
                                  ),
                                );
                              }
                            }
                          },
                          icon: const Icon(Icons.archive_outlined),
                          label: const Text('Перевести в архив'),
                        )
                      else
                        FilledButton.icon(
                          onPressed: () async {
                            await notifier.restore(chef.id);
                            await _loadData();
                          },
                          icon: const Icon(Icons.restore),
                          label: const Text('Вернуть в штат'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}