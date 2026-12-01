import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/exceptions.dart';
import '../../core/validators.dart';
import '../../models/ingredient.dart';
import '../../repositories/ingredient_repository.dart';
import '../../state/ingredient_list_notifier.dart';
import '../../widgets/entity_form_scaffold.dart';
import '../../widgets/state_views.dart';

class IngredientFormScreen extends StatefulWidget {
  final int? ingredientId;

  const IngredientFormScreen({super.key, this.ingredientId});

  bool get isEditing => ingredientId != null;

  @override
  State<IngredientFormScreen> createState() => _IngredientFormScreenState();
}

class _IngredientFormScreenState extends State<IngredientFormScreen> {
  static const _categories = [
    'Мясо и птица',
    'Морепродукты',
    'Овощи и грибы',
    'Соусы и пасты',
    'Специи и масла',
    'Зерновые и бобовые',
  ];

  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _chineseNameCtrl = TextEditingController();
  String _category = _categories.first;
  bool _isAllergen = false;

  bool _loading = false;
  bool _saving = false;
  bool _dirty = false;
  Map<String, String> _serverErrors = {};
  Ingredient? _existing;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      _loadIngredient();
    }
  }

  Future<void> _loadIngredient() async {
    setState(() => _loading = true);
    final item = await context
        .read<IngredientRepository>()
        .findById(widget.ingredientId!);
    if (!mounted) return;
    if (item != null) {
      _existing = item;
      _nameCtrl.text = item.name;
      _chineseNameCtrl.text = item.chineseName;
      _category = _categories.contains(item.category)
          ? item.category
          : _categories.first;
      _isAllergen = item.isAllergen;
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _chineseNameCtrl.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _submit() async {
    setState(() => _serverErrors = {});
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final item = Ingredient(
        id: widget.ingredientId ?? 0,
        name: _nameCtrl.text.trim(),
        chineseName: _chineseNameCtrl.text.trim(),
        category: _category,
        isAllergen: _isAllergen,
      );

      await context.read<IngredientListNotifier>().save(item);
      if (!mounted) return;
      _dirty = false;
      context.go('/ingredients');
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
      context.go('/ingredients');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: LoadingStateView());
    if (widget.isEditing && _existing == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Редактирование ингредиента')),
        body: EmptyStateView(
          title: 'Ингредиент не найден',
          onResetFilters: () => context.go('/ingredients'),
        ),
      );
    }

    return EntityFormScaffold(
      title: widget.isEditing
          ? 'Редактирование ингредиента'
          : 'Новый ингредиент в справочнике',
      formKey: _formKey,
      dirty: _dirty,
      saving: _saving,
      onSave: _submit,
      onCancel: _goBack,
      children: [
        TextFormField(
          controller: _nameCtrl,
          decoration: const InputDecoration(
            labelText: 'Название ингредиента *',
            hintText: 'Сычуаньский перец хуадзяо',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) {
            if (_serverErrors.containsKey('name')) {
              setState(() => _serverErrors.remove('name'));
            }
            _markDirty();
          },
          validator: (value) {
            final local = V.combine([
              V.required('Укажите название'),
              V.length(min: 2, max: 100),
            ])(value);
            if (local != null) return local;
            return _serverErrors['name'];
          },
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: _chineseNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Название на китайском *',
                  hintText: '花椒',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _markDirty(),
                validator: V.combine([
                  V.required('Укажите китайское название'),
                  V.length(min: 1, max: 40),
                ]),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _category,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Категория *',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final cat in _categories)
                    DropdownMenuItem(value: cat, child: Text(cat)),
                ],
                onChanged: (v) {
                  if (v != null) {
                    setState(() => _category = v);
                    _markDirty();
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          title: const Text('Потенциальный пищевой аллерген'),
          subtitle: const Text(
            'Отметьте, если продукт содержит сою, арахис, кунжут, глютен или морепродукты',
          ),
          value: _isAllergen,
          onChanged: (v) {
            setState(() => _isAllergen = v);
            _markDirty();
          },
        ),
      ],
    );
  }
}