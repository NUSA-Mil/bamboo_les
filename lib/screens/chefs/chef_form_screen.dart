import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/validators.dart';
import '../../models/chef.dart';
import '../../repositories/chef_repository.dart';
import '../../repositories/region_repository.dart';
import '../../state/chef_list_notifier.dart';
import '../../widgets/entity_form_scaffold.dart';
import '../../widgets/state_views.dart';

class ChefFormScreen extends StatefulWidget {
  final int? chefId;

  const ChefFormScreen({super.key, this.chefId});

  bool get isEditing => chefId != null;

  @override
  State<ChefFormScreen> createState() => _ChefFormScreenState();
}

class _ChefFormScreenState extends State<ChefFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameCtrl = TextEditingController();
  final _hometownCtrl = TextEditingController();
  final _rankCtrl = TextEditingController();
  final _experienceCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();

  int? _specialtyRegionId;
  bool _loading = false;
  bool _saving = false;
  bool _dirty = false;
  Chef? _existingChef;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      _loadChef();
    } else {
      final regions = context.read<RegionRepository>().getAllSync();
      if (regions.isNotEmpty) _specialtyRegionId = regions.first.id;
    }
  }

  Future<void> _loadChef() async {
    setState(() => _loading = true);
    final chef = await context.read<ChefRepository>().findById(widget.chefId!);
    if (!mounted) return;
    if (chef != null) {
      _existingChef = chef;
      _fullNameCtrl.text = chef.fullName;
      _hometownCtrl.text = chef.hometown;
      _rankCtrl.text = chef.rank;
      _experienceCtrl.text = '${chef.experienceYears}';
      _bioCtrl.text = chef.bio;
      _specialtyRegionId = chef.specialtyRegionId;
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _hometownCtrl.dispose();
    _rankCtrl.dispose();
    _experienceCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final chef = Chef(
        id: widget.chefId ?? 0,
        fullName: _fullNameCtrl.text.trim(),
        hometown: _hometownCtrl.text.trim(),
        specialtyRegionId: _specialtyRegionId!,
        rank: _rankCtrl.text.trim(),
        experienceYears: int.parse(_experienceCtrl.text.trim()),
        bio: _bioCtrl.text.trim(),
      );

      final saved = await context.read<ChefListNotifier>().save(chef);
      if (!mounted) return;
      _dirty = false;
      context.go('/chefs/${saved.id}');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/chefs');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: LoadingStateView());
    }
    if (widget.isEditing && _existingChef == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Редактирование шеф-повара')),
        body: EmptyStateView(
          title: 'Шеф-повар не найден',
          onResetFilters: () => context.go('/chefs'),
        ),
      );
    }

    final regions = context.read<RegionRepository>().getAllSync();

    return EntityFormScaffold(
      title: widget.isEditing
          ? 'Редактирование шеф-повара'
          : 'Новый шеф-повар в штате',
      formKey: _formKey,
      dirty: _dirty,
      saving: _saving,
      onSave: _submit,
      onCancel: _goBack,
      children: [
        TextFormField(
          controller: _fullNameCtrl,
          decoration: const InputDecoration(
            labelText: 'ФИО шеф-повара *',
            hintText: 'Ли Вэй (李伟)',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => _markDirty(),
          validator: V.combine([
            V.required('Укажите ФИО мастера'),
            V.length(min: 2, max: 100),
          ]),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: _rankCtrl,
                decoration: const InputDecoration(
                  labelText: 'Разряд / Должность *',
                  hintText: 'Бренд-шеф вок-станции',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _markDirty(),
                validator: V.combine([
                  V.required('Укажите должность'),
                  V.length(min: 2, max: 80),
                ]),
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 170,
              child: TextFormField(
                controller: _experienceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Стаж, лет *',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _markDirty(),
                validator: V.combine([
                  V.required('Укажите стаж'),
                  V.integer(min: 1, max: 65),
                ]),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: _hometownCtrl,
                decoration: const InputDecoration(
                  labelText: 'Родной город / провинция *',
                  hintText: 'Харбин, пров. Хэйлунцзян',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _markDirty(),
                validator: V.combine([
                  V.required('Укажите родной город'),
                  V.length(min: 2, max: 100),
                ]),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: _specialtyRegionId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Регион специализации (N:1) *',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final r in regions)
                    DropdownMenuItem(value: r.id, child: Text(r.name)),
                ],
                onChanged: (v) {
                  setState(() => _specialtyRegionId = v);
                  _markDirty();
                },
                validator: (v) => v == null ? 'Выберите регион' : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _bioCtrl,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Биография и специализация *',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => _markDirty(),
          validator: V.combine([
            V.required('Заполните краткую биографию'),
            V.length(min: 10, max: 600),
          ]),
        ),
      ],
    );
  }
}