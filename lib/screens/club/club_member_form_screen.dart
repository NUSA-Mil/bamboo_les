import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/exceptions.dart';
import '../../core/validators.dart';
import '../../models/club_member.dart';
import '../../repositories/club_member_repository.dart';
import '../../repositories/region_repository.dart';
import '../../state/club_member_list_notifier.dart';
import '../../widgets/entity_form_scaffold.dart';
import '../../widgets/state_views.dart';

class ClubMemberFormScreen extends StatefulWidget {
  final int? memberId;

  const ClubMemberFormScreen({super.key, this.memberId});

  bool get isEditing => memberId != null;

  @override
  State<ClubMemberFormScreen> createState() => _ClubMemberFormScreenState();
}

class _ClubMemberFormScreenState extends State<ClubMemberFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Поля резидента
  final _fullNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  int? _favoriteRegionId;

  // Вложенные поля клубной карты (связь 1:1)
  final _cardNumberCtrl = TextEditingController();
  ClubTier _tier = ClubTier.gold;
  late DateTime _issuedAt;
  late DateTime _expiresAt;
  bool _isBlocked = false;

  bool _loading = false;
  bool _saving = false;
  bool _dirty = false;
  Map<String, String> _serverErrors = {};
  ClubMember? _existingMember;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _issuedAt = now;
    _expiresAt = DateTime(now.year + 1, now.month, now.day);

    if (widget.isEditing) {
      _loadMember();
    } else {
      // Подсказываем следующий свободный номер карты формата BF-XXXX
      final existing = context.read<ClubMemberRepository>().getAllSync(includeDeleted: true);
      _cardNumberCtrl.text = 'BF-${1001 + existing.length}';
    }
  }

  Future<void> _loadMember() async {
    setState(() => _loading = true);
    final member =
        await context.read<ClubMemberRepository>().findById(widget.memberId!);
    if (!mounted) return;
    if (member != null) {
      _existingMember = member;
      _fullNameCtrl.text = member.fullName;
      _emailCtrl.text = member.email;
      _phoneCtrl.text = member.phone;
      _favoriteRegionId = member.favoriteRegionId;

      _cardNumberCtrl.text = member.card.cardNumber;
      _tier = member.card.tier;
      _issuedAt = member.card.issuedAt;
      _expiresAt = member.card.expiresAt;
      _isBlocked = member.card.isBlocked;
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _cardNumberCtrl.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d.$m.${dt.year}';
  }

  Future<void> _pickExpiryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiresAt.isBefore(_issuedAt) ? _issuedAt : _expiresAt,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(2035, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        _expiresAt = picked;
        _dirty = true;
      });
    }
  }

  Future<void> _submit() async {
    setState(() => _serverErrors = {});
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final member = ClubMember(
        id: widget.memberId ?? 0,
        fullName: _fullNameCtrl.text.trim(),
        email: _emailCtrl.text.trim().toLowerCase(),
        phone: _phoneCtrl.text.trim(),
        favoriteRegionId: _favoriteRegionId,
        card: ClubCard(
          cardNumber: _cardNumberCtrl.text.trim().toUpperCase(),
          tier: _tier,
          issuedAt: _issuedAt,
          expiresAt: _expiresAt,
          isBlocked: _isBlocked,
        ),
      );

      final saved = await context.read<ClubMemberListNotifier>().save(member);
      if (!mounted) return;
      _dirty = false;
      context.go('/club/${saved.id}');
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
      context.go('/club');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: LoadingStateView());
    }
    if (widget.isEditing && _existingMember == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Редактирование резидента')),
        body: EmptyStateView(
          title: 'Член клуба не найден',
          onResetFilters: () => context.go('/club'),
        ),
      );
    }

    final regions = context.read<RegionRepository>().getAllSync();
    final theme = Theme.of(context);

    return EntityFormScaffold(
      title: widget.isEditing
          ? 'Редактирование резидента клуба'
          : 'Оформление клубной карты',
      formKey: _formKey,
      dirty: _dirty,
      saving: _saving,
      onSave: _submit,
      onCancel: _goBack,
      children: [
        Text(
          'Личные данные резидента',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _fullNameCtrl,
          decoration: const InputDecoration(
            labelText: 'ФИО резидента *',
            hintText: 'Соколов Алексей Дмитриевич',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => _markDirty(),
          validator: V.combine([
            V.required('Укажите ФИО резидента'),
            V.length(min: 2, max: 120),
          ]),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Электронная почта *',
                  hintText: 'guest@example.ru',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) {
                  if (_serverErrors.containsKey('email')) {
                    setState(() => _serverErrors.remove('email'));
                  }
                  _markDirty();
                },
                validator: (value) {
                  final local = V.combine([
                    V.required('Укажите email'),
                    V.email(),
                  ])(value);
                  if (local != null) return local;
                  return _serverErrors['email'];
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Телефон *',
                  hintText: '+7 (999) 123-45-67',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _markDirty(),
                validator: V.combine([
                  V.required('Укажите телефон'),
                  V.phone(),
                ]),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int?>(
          initialValue: _favoriteRegionId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Предпочитаемая региональная кухня (необязательно)',
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text('Не выбрана'),
            ),
            for (final r in regions)
              DropdownMenuItem<int?>(
                value: r.id,
                child: Text('${r.name} (${r.chineseName})'),
              ),
          ],
          onChanged: (v) {
            setState(() => _favoriteRegionId = v);
            _markDirty();
          },
        ),
        const SizedBox(height: 24),

        // Вложенная карточка 1:1 — Клубная карта
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.card_membership,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Клубная карта (связь 1:1)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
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
                      controller: _cardNumberCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Номер карты *',
                        hintText: 'BF-1009',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) {
                        if (_serverErrors.containsKey('cardNumber')) {
                          setState(() => _serverErrors.remove('cardNumber'));
                        }
                        _markDirty();
                      },
                      validator: (value) {
                        final local = V.combine([
                          V.required('Укажите номер карты'),
                          V.clubCardNumber(),
                        ])(value);
                        if (local != null) return local;
                        return _serverErrors['cardNumber'];
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<ClubTier>(
                      initialValue: _tier,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Уровень привилегий *',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final t in ClubTier.values)
                          DropdownMenuItem(
                            value: t,
                            child: Text('${t.label} (скидка ${t.discountPercent}%)'),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => _tier = v);
                          _markDirty();
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickExpiryDate,
                      icon: const Icon(Icons.event),
                      label: Text('Срок действия до: ${_formatDate(_expiresAt)}'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                      title: const Text('Карта заблокирована'),
                      value: _isBlocked,
                      onChanged: (v) {
                        setState(() => _isBlocked = v);
                        _markDirty();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}