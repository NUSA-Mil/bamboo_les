import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/club_member.dart';
import '../../repositories/club_member_repository.dart';
import '../../repositories/region_repository.dart';
import '../../state/club_member_list_notifier.dart';
import '../../widgets/state_views.dart';

class ClubMemberDetailScreen extends StatefulWidget {
  final int memberId;

  const ClubMemberDetailScreen({
    super.key,
    required this.memberId,
  });

  @override
  State<ClubMemberDetailScreen> createState() => _ClubMemberDetailScreenState();
}

class _ClubMemberDetailScreenState extends State<ClubMemberDetailScreen> {
  ClubMember? _member;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final member =
        await context.read<ClubMemberRepository>().findById(widget.memberId);
    if (mounted) {
      setState(() {
        _member = member;
        _loading = false;
      });
    }
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d.$m.${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final regionRepo = context.read<RegionRepository>();
    final notifier = context.read<ClubMemberListNotifier>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Назад',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/club');
            }
          },
        ),
        title: Text(_member?.fullName ?? 'Карточка резидента клуба'),
        actions: [
          if (_member != null)
            IconButton(
              tooltip: 'Редактировать анкету и карту',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await context.push('/club/${_member!.id}/edit');
                if (mounted) _loadData();
              },
            ),
        ],
      ),
      body: _loading
          ? const LoadingStateView()
          : _member == null
              ? EmptyStateView(
                  title: 'Резидент клуба не найден',
                  onResetFilters: () => context.go('/club'),
                )
              : _buildContent(context, _member!, regionRepo, notifier),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ClubMember member,
    RegionRepository regionRepo,
    ClubMemberListNotifier notifier,
  ) {
    final theme = Theme.of(context);
    final region = member.favoriteRegionId != null
        ? regionRepo.findByIdSync(member.favoriteRegionId!)
        : null;
    final card = member.card;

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
                          Icons.card_membership,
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
                              member.fullName,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${member.email} • ${member.phone}',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (member.isDeleted)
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
                        avatar: const Icon(Icons.restaurant, size: 18),
                        label: Text(
                          region != null
                              ? 'Любимая кухня: ${region.name}'
                              : 'Любимая кухня не выбрана',
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 32),

                  // Блок клубной карты (связь 1:1)
                  Text(
                    'Персональная клубная карта (связь 1:1)',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.dividerColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              card.cardNumber,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Chip(
                              label: Text(
                                '${card.tier.label} • Скидка ${card.tier.discountPercent}%',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 24,
                          runSpacing: 8,
                          children: [
                            Text('Выдана: ${_formatDate(card.issuedAt)}'),
                            Text(
                              'Действует до: ${_formatDate(card.expiresAt)}',
                              style: TextStyle(
                                color: card.isExpired
                                    ? theme.colorScheme.error
                                    : null,
                                fontWeight: card.isExpired
                                    ? FontWeight.bold
                                    : null,
                              ),
                            ),
                            Text(
                              card.isBlocked
                                  ? 'Статус: Заблокирована'
                                  : card.isExpired
                                      ? 'Статус: Истёк срок действия'
                                      : 'Статус: Активна',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: (card.isBlocked || card.isExpired)
                                    ? theme.colorScheme.error
                                    : Colors.green.shade700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () async {
                          await context.push('/club/${member.id}/edit');
                          if (mounted) _loadData();
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Редактировать анкету и карту'),
                      ),
                      if (!member.isDeleted)
                        OutlinedButton.icon(
                          onPressed: () async {
                            await notifier.softDelete(member.id);
                            await _loadData();
                          },
                          icon: const Icon(Icons.archive_outlined),
                          label: const Text('Перевести в архив'),
                        )
                      else
                        FilledButton.icon(
                          onPressed: () async {
                            await notifier.restore(member.id);
                            await _loadData();
                          },
                          icon: const Icon(Icons.restore),
                          label: const Text('Восстановить членство'),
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