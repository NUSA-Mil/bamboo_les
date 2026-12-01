import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/exceptions.dart';
import '../../core/validators.dart';
import '../../models/dish.dart';
import '../../models/ingredient.dart';
import '../../repositories/chef_repository.dart';
import '../../repositories/dish_repository.dart';
import '../../repositories/ingredient_repository.dart';
import '../../repositories/region_repository.dart';
import '../../state/dish_list_notifier.dart';
import '../../widgets/entity_form_scaffold.dart';
import '../../widgets/state_views.dart';

class DishFormScreen extends StatefulWidget {
  final int? dishId;

  const DishFormScreen({super.key, this.dishId});

  bool get isEditing => dishId != null;

  @override
  State<DishFormScreen> createState() => _DishFormScreenState();
}

class _DishFormScreenState extends State<DishFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _articleCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _originalTitleCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  int? _regionId;
  int? _chefId;
  DishCategory _category = DishCategory.hotMains;
  int _spicinessLevel = 0;
  bool _isVegetarian = false;
  List<DishIngredientItem> _recipeItems = [];

  bool _loading = false;
  bool _saving = false;
  bool _dirty = false;
  Map<String, String> _serverErrors = {};
  Dish? _existingDish;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      _loadDish();
    } else {
      final regions = context.read<RegionRepository>().getAllSync();
      final chefs = context.read<ChefRepository>().getAllSync();
      if (regions.isNotEmpty) _regionId = regions.first.id;
      if (chefs.isNotEmpty) _chefId = chefs.first.id;
    }
  }

  Future<void> _loadDish() async {
    setState(() => _loading = true);
    final dish = await context.read<DishRepository>().findById(widget.dishId!);
    if (!mounted) return;
    if (dish != null) {
      _existingDish = dish;
      _articleCtrl.text = dish.articleCode;
      _titleCtrl.text = dish.title;
      _originalTitleCtrl.text = dish.originalTitle;
      _priceCtrl.text = '${dish.price}';
      _weightCtrl.text = '${dish.weightGrams}';
      _descriptionCtrl.text = dish.description;
      _regionId = dish.regionId;
      _chefId = dish.chefId;
      _category = dish.category;
      _spicinessLevel = dish.spicinessLevel;
      _isVegetarian = dish.isVegetarian;
      _recipeItems = [...dish.recipeItems];
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _articleCtrl.dispose();
    _titleCtrl.dispose();
    _originalTitleCtrl.dispose();
    _priceCtrl.dispose();
    _weightCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _addOrEditRecipeItem([int? editIndex]) async {
    final ingredients = context.read<IngredientRepository>().getAllSync();
    if (ingredients.isEmpty) return;

    final existing = editIndex != null ? _recipeItems[editIndex] : null;
    int selectedIngredientId = existing?.ingredientId ?? ingredients.first.id;
    MeasureUnit selectedUnit = existing?.unit ?? MeasureUnit.grams;
    final amountCtrl = TextEditingController(
      text: existing != null ? '${existing.amount}' : '100',
    );
    final itemFormKey = GlobalKey<FormState>();

    final result = await showDialog<DishIngredientItem>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            editIndex == null
                ? 'Добавить ингредиент в техкарту'
                : 'Изменить строку состава',
          ),
          content: Form(
            key: itemFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: selectedIngredientId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Ингредиент',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final ing in ingredients)
                      DropdownMenuItem(
                        value: ing.id,
                        child: Text(ing.name),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setDialogState(() => selectedIngredientId = v);
                    }
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: amountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Количество',
                          border: OutlineInputBorder(),
                        ),
                        validator: V.combine([
                          V.required('Укажите кол-во'),
                          V.positiveDouble(min: 0.1, max: 10000),
                        ]),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<MeasureUnit>(
                        initialValue: selectedUnit,
                        decoration: const InputDecoration(
                          labelText: 'Ед. изм.',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          for (final u in MeasureUnit.values)
                            DropdownMenuItem(value: u, child: Text(u.label)),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setDialogState(() => selectedUnit = v);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () {
                if (!itemFormKey.currentState!.validate()) return;
                final parsed = double.parse(
                  amountCtrl.text.trim().replaceAll(',', '.'),
                );
                Navigator.of(ctx).pop(
                  DishIngredientItem(
                    ingredientId: selectedIngredientId,
                    amount: parsed,
                    unit: selectedUnit,
                  ),
                );
              },
              child: const Text('Применить'),
            ),
          ],
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        if (editIndex != null) {
          _recipeItems[editIndex] = result;
        } else {
          final existingIdx = _recipeItems.indexWhere(
            (e) => e.ingredientId == result.ingredientId,
          );
          if (existingIdx != -1) {
            _recipeItems[existingIdx] = result;
          } else {
            _recipeItems.add(result);
          }
        }
        _dirty = true;
      });
    }
  }

  Future<void> _submit() async {
    setState(() => _serverErrors = {});
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final dish = Dish(
        id: widget.dishId ?? 0,
        articleCode: _articleCtrl.text.trim().toUpperCase(),
        title: _titleCtrl.text.trim(),
        originalTitle: _originalTitleCtrl.text.trim(),
        regionId: _regionId!,
        chefId: _chefId!,
        category: _category,
        spicinessLevel: _spicinessLevel,
        price: int.parse(_priceCtrl.text.trim()),
        weightGrams: int.parse(_weightCtrl.text.trim()),
        isVegetarian: _isVegetarian,
        description: _descriptionCtrl.text.trim(),
        recipeItems: _recipeItems,
      );

      final saved = await context.read<DishListNotifier>().save(dish);
      if (!mounted) return;
      _dirty = false;
      context.go('/dishes/${saved.id}');
    } on FieldValidationException catch (e) {
      if (!mounted) return;
      setState(() => _serverErrors = e.fieldErrors);
      _formKey.currentState!.validate();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/dishes');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: LoadingStateView());
    }
    if (widget.isEditing && _existingDish == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Редактирование блюда')),
        body: EmptyStateView(
          title: 'Блюдо не найдено',
          onResetFilters: () => context.go('/dishes'),
        ),
      );
    }

    final regions = context.read<RegionRepository>().getAllSync();
    final chefs = context.read<ChefRepository>().getAllSync();
    final ingredientRepo = context.read<IngredientRepository>();

    return EntityFormScaffold(
      title: widget.isEditing ? 'Редактирование блюда' : 'Новое блюдо в меню',
      formKey: _formKey,
      dirty: _dirty,
      saving: _saving,
      onSave: _submit,
      onCancel: _goBack,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 170,
              child: TextFormField(
                controller: _articleCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Артикул *',
                  hintText: 'DB-005',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) {
                  if (_serverErrors.containsKey('articleCode')) {
                    setState(() => _serverErrors.remove('articleCode'));
                  }
                  _markDirty();
                },
                validator: (value) {
                  final local = V.combine([
                    V.required('Укажите артикул'),
                    V.articleCode(),
                  ])(value);
                  if (local != null) return local;
                  return _serverErrors['articleCode'];
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Название блюда *',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _markDirty(),
                validator: V.combine([
                  V.required('Укажите название'),
                  V.length(min: 2, max: 120),
                ]),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _originalTitleCtrl,
          decoration: const InputDecoration(
            labelText: 'Оригинальное название (иероглифы / пиньинь) *',
            hintText: '锅包肉 (Guōbāoròu)',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => _markDirty(),
          validator: V.combine([
            V.required('Укажите оригинальное название'),
            V.length(min: 2, max: 120),
          ]),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: _regionId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Регион кухни (N:1) *',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final r in regions)
                    DropdownMenuItem(value: r.id, child: Text(r.name)),
                ],
                onChanged: (v) {
                  setState(() => _regionId = v);
                  _markDirty();
                },
                validator: (v) => v == null ? 'Выберите регион кухни' : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: _chefId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Шеф-повар (N:1) *',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final c in chefs)
                    DropdownMenuItem(value: c.id, child: Text(c.fullName)),
                ],
                onChanged: (v) {
                  setState(() => _chefId = v);
                  _markDirty();
                },
                validator: (v) => v == null ? 'Выберите шеф-повара' : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<DishCategory>(
                initialValue: _category,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Категория *',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final cat in DishCategory.values)
                    DropdownMenuItem(value: cat, child: Text(cat.label)),
                ],
                onChanged: (v) {
                  if (v != null) {
                    setState(() => _category = v);
                    _markDirty();
                  }
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Цена, ₽ *',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _markDirty(),
                validator: V.combine([
                  V.required('Укажите цену'),
                  V.integer(min: 50, max: 50000),
                ]),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _weightCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Выход, г *',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _markDirty(),
                validator: V.combine([
                  V.required('Укажите вес'),
                  V.integer(min: 20, max: 5000),
                ]),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: _spicinessLevel,
                decoration: const InputDecoration(
                  labelText: 'Острота (0–5)',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (var i = 0; i <= 5; i++)
                    DropdownMenuItem(
                      value: i,
                      child: Text(i == 0 ? '0 — Без остроты' : '$i / 5'),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) {
                    setState(() => _spicinessLevel = v);
                    _markDirty();
                  }
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                title: const Text('Вегетарианское'),
                value: _isVegetarian,
                onChanged: (v) {
                  setState(() => _isVegetarian = v);
                  _markDirty();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _descriptionCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Описание и подача',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => _markDirty(),
          validator: V.length(max: 500),
        ),
        const SizedBox(height: 20),

        // Связь M:N: Состав блюда (техкарта с количеством и единицей измерения)
        FormField<List<DishIngredientItem>>(
          initialValue: _recipeItems,
          validator: (items) => (items == null || items.isEmpty)
              ? 'Добавьте хотя бы один ингредиент в состав блюда'
              : null,
          builder: (field) {
            return InputDecorator(
              decoration: InputDecoration(
                labelText: 'Состав блюда / Техкарта (M:N) *',
                border: const OutlineInputBorder(),
                errorText: field.errorText,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_recipeItems.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('Ингредиенты ещё не добавлены.'),
                    )
                  else
                    for (var i = 0; i < _recipeItems.length; i++)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.eco_outlined, size: 20),
                        title: Text(
                          ingredientRepo
                                  .findByIdSync(_recipeItems[i].ingredientId)
                                  ?.name ??
                              'Ингредиент #${_recipeItems[i].ingredientId}',
                        ),
                        subtitle: Text(
                          '${_recipeItems[i].amount} ${_recipeItems[i].unit.label}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Изменить количество',
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              onPressed: () async {
                                await _addOrEditRecipeItem(i);
                                field.didChange(_recipeItems);
                              },
                            ),
                            IconButton(
                              tooltip: 'Удалить из состава',
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () {
                                setState(() {
                                  _recipeItems.removeAt(i);
                                  _dirty = true;
                                });
                                field.didChange(_recipeItems);
                              },
                            ),
                          ],
                        ),
                      ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await _addOrEditRecipeItem();
                      field.didChange(_recipeItems);
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Добавить ингредиент'),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}