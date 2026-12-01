import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/chef.dart';
import '../../models/dish.dart';
import '../../repositories/chef_repository.dart';
import '../../repositories/dish_repository.dart';
import '../../repositories/ingredient_repository.dart';
import '../../state/dish_list_notifier.dart';
import '../../widgets/state_views.dart';

class DishDetailScreen extends StatefulWidget {
  final int dishId;

  const DishDetailScreen({
    super.key,
    required this.dishId,
  });

  @override
  State<DishDetailScreen> createState() => _DishDetailScreenState();
}

class _DishDetailScreenState extends State<DishDetailScreen> {
  Dish? _dish;
  Chef? _chef;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final dishRepo = context.read<DishRepository>();
    final chefRepo = context.read<ChefRepository>();

    final dish = await dishRepo.findById(widget.dishId);
    Chef? chef;
    if (dish != null) {
      chef = await chefRepo.findById(dish.chefId);
    }

    if (mounted) {
      setState(() {
        _dish = dish;
        _chef = chef;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dishRepo = context.read<DishRepository>();
    final ingredientRepo = context.read<IngredientRepository>();
    final notifier = context.read<DishListNotifier>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Назад к меню',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/dishes');
            }
          },
        ),
        title: Text(_dish?.title ?? 'Карточка блюда'),
        actions: [
          if (_dish != null)
            IconButton(
              tooltip: 'Редактировать блюдо',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await context.push('/dishes/${_dish!.id}/edit');
                if (mounted) _loadData();
              },
            ),
        ],
      ),
      body: _loading
          ? const LoadingStateView()
          : _dish == null
              ? EmptyStateView(
                  title: 'Блюдо не найдено',
                  subtitle: 'Возможно, позиция была удалена навсегда.',
                  onResetFilters: () => context.go('/dishes'),
                )
              : _buildContent(
                  context,
                  _dish!,
                  dishRepo,
                  ingredientRepo,
                  notifier,
                ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    Dish dish,
    DishRepository dishRepo,
    IngredientRepository ingredientRepo,
    DishListNotifier notifier,
  ) {
    final region = dishRepo.findRegionById(dish.regionId);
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
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Chip(
                        label: Text(
                          dish.articleCode,
                          style: const TextStyle(fontFamily: 'monospace'),
                        ),
                      ),
                      Chip(label: Text(dish.category.label)),
                      if (dish.isVegetarian)
                        const Chip(
                          avatar: Icon(Icons.eco, color: Colors.green, size: 18),
                          label: Text('Вегетарианское'),
                        ),
                      if (dish.isDeleted)
                        Chip(
                          backgroundColor: theme.colorScheme.errorContainer,
                          label: const Text('В архиве (стоп-лист)'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    dish.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dish.originalTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Divider(height: 32),
                  Text(
                    'Описание и подача',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    dish.description,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 24,
                    runSpacing: 16,
                    children: [
                      _InfoTile(
                        label: 'Цена',
                        value: '${dish.price} ₽',
                      ),
                      _InfoTile(
                        label: 'Выход порции',
                        value: '${dish.weightGrams} г',
                      ),
                      _InfoTile(
                        label: 'Уровень остроты',
                        value: dish.spicinessLevel == 0
                            ? 'Не острое (0/5)'
                            : '${dish.spicinessLevel} из 5',
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  Text(
                    'Техкарта / Состав блюда (${dish.recipeItems.length})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (dish.recipeItems.isEmpty)
                    const Text('Состав ингредиентов не заполнен.')
                  else
                    for (final item in dish.recipeItems)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.eco_outlined, size: 20),
                        title: Text(
                          ingredientRepo.findByIdSync(item.ingredientId)?.name ??
                              'Ингредиент #${item.ingredientId}',
                        ),
                        trailing: Text(
                          '${item.amount} ${item.unit.label}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                  const Divider(height: 32),
                  if (region != null) ...[
                    Text(
                      'Региональная традиция: ${region.name} (${region.chineseName})',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      region.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                  if (_chef != null)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        child: Icon(Icons.soup_kitchen),
                      ),
                      title: Text('Автор рецепта: ${_chef!.fullName}'),
                      subtitle: Text('${_chef!.rank} • ${_chef!.hometown}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/chefs/${_chef!.id}'),
                    ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () async {
                          await context.push('/dishes/${dish.id}/edit');
                          if (mounted) _loadData();
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Редактировать'),
                      ),
                      if (!dish.isDeleted)
                        OutlinedButton.icon(
                          onPressed: () async {
                            await notifier.softDelete(dish.id);
                            await _loadData();
                          },
                          icon: const Icon(Icons.archive_outlined),
                          label: const Text('Убрать в архив'),
                        )
                      else
                        FilledButton.icon(
                          onPressed: () async {
                            await notifier.restore(dish.id);
                            await _loadData();
                          },
                          icon: const Icon(Icons.restore),
                          label: const Text('Вернуть в основное меню'),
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

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTile({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}