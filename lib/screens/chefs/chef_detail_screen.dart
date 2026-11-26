import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/chef.dart';
import '../../models/dish.dart';
import '../../repositories/chef_repository.dart';
import '../../repositories/dish_repository.dart';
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
      ),
      body: _loading
          ? const LoadingStateView()
          : _chef == null
              ? EmptyStateView(
                  title: 'Шеф-повар не найден',
                  onResetFilters: () => context.go('/chefs'),
                )
              : _buildContent(context, _chef!, dishRepo),
    );
  }

  Widget _buildContent(
    BuildContext context,
    Chef chef,
    DishRepository dishRepo,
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}