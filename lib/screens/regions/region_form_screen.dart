import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/exceptions.dart';
import '../../core/validators.dart';
import '../../models/region.dart';
import '../../repositories/region_repository.dart';
import '../../state/region_list_notifier.dart';
import '../../widgets/entity_form_scaffold.dart';
import '../../widgets/state_views.dart';

class RegionFormScreen extends StatefulWidget {
  final int? regionId;

  const RegionFormScreen({super.key, this.regionId});

  bool get isEditing => regionId != null;

  @override
  State<RegionFormScreen> createState() => _RegionFormScreenState();
}

class _RegionFormScreenState extends State<RegionFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _codeCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _chineseNameCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  bool _loading = false;
  bool _saving = false;
  bool _dirty = false;
  Map<String, String> _serverErrors = {};
  CuisineRegion? _existing;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      _loadRegion();
    }
  }

  Future<void> _loadRegion() async {
    setState(() => _loading = true);
    final region =
        await context.read<RegionRepository>().findById(widget.regionId!);
    if (!mounted) return;
    if (region != null) {
      _existing = region;
      _codeCtrl.text = region.code;
      _nameCtrl.text = region.name;
      _chineseNameCtrl.text = region.chineseName;
      _descriptionCtrl.text = region.description;
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _chineseNameCtrl.dispose();
    _descriptionCtrl.dispose();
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
      final region = CuisineRegion(
        id: widget.regionId ?? 0,
        code: _codeCtrl.text.trim().toLowerCase(),
        name: _nameCtrl.text.trim(),
        chineseName: _chineseNameCtrl.text.trim(),
        description: _descriptionCtrl.text.trim(),
      );

      await context.read<RegionListNotifier>().save(region);
      if (!mounted) return;
      _dirty = false;
      context.go('/regions');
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
      context.go('/regions');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: LoadingStateView());
    if (widget.isEditing && _existing == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Редактирование региона')),
        body: EmptyStateView(
          title: 'Регион не найден',
          onResetFilters: () => context.go('/regions'),
        ),
      );
    }

    return EntityFormScaffold(
      title: widget.isEditing
          ? 'Редактирование региона кухни'
          : 'Новый регион китайской кухни',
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
              width: 180,
              child: TextFormField(
                controller: _codeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Символьный код *',
                  hintText: 'dongbei',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) {
                  if (_serverErrors.containsKey('code')) {
                    setState(() => _serverErrors.remove('code'));
                  }
                  _markDirty();
                },
                validator: (value) {
                  final local = V.combine([
                    V.required('Укажите код'),
                    V.length(min: 2, max: 30),
                  ])(value);
                  if (local != null) return local;
                  return _serverErrors['code'];
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Название школы / региона *',
                  hintText: 'Харбинская / Дунбэй',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _markDirty(),
                validator: V.combine([
                  V.required('Укажите название'),
                  V.length(min: 2, max: 100),
                ]),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _chineseNameCtrl,
          decoration: const InputDecoration(
            labelText: 'Название на китайском (иероглифы) *',
            hintText: '东北菜',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => _markDirty(),
          validator: V.combine([
            V.required('Укажите китайское название'),
            V.length(min: 1, max: 40),
          ]),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _descriptionCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Кулинарная характеристика *',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => _markDirty(),
          validator: V.combine([
            V.required('Добавьте описание традиции'),
            V.length(min: 5, max: 400),
          ]),
        ),
      ],
    );
  }
}