import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/fos_tone.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../services/khata_service.dart';
import 'add_khata_entry_page.dart';

class KhataPage extends StatelessWidget {
  const KhataPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final khata = KhataService.instance;

    return FosScaffold(
      title: 'Khata book',
      tone: FosTone.khata,
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context, fosRoute(const AddKhataEntryPage()));
        },
        child: const Icon(Icons.add_rounded),
      ),
      body: AnimatedBuilder(
        animation: khata.listenable(),
        builder: (context, _) {
          final balances = khata.balancesByPerson();
          final entries = khata.openEntries();
          final people = balances.keys.toList()
            ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            children: [
              FosSurface(
                emphasized: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Friends ledger',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Track money you give and take',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: _miniStat(
                            theme,
                            'To receive',
                            '₹${khata.totalReceivable.toStringAsFixed(0)}',
                          ),
                        ),
                        Expanded(
                          child: _miniStat(
                            theme,
                            'To pay',
                            '₹${khata.totalPayable.toStringAsFixed(0)}',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const FosSectionHeader(
                title: 'Balances by person',
                subtitle: '+ they owe you · − you owe them',
              ),
              if (people.isEmpty)
                FosSurface(
                  child: Text(
                    'No open balances. Tap + to add an entry.',
                    style: theme.textTheme.bodyMedium,
                  ),
                )
              else
                ...people.map((person) {
                  final bal = balances[person] ?? 0;
                  final owedToYou = bal > 0;
                  return FosSurface(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      children: [
                        FosIconBadge(
                          icon: owedToYou
                              ? Icons.call_received_rounded
                              : Icons.call_made_rounded,
                          color: owedToYou ? AppColors.mint : AppColors.coral,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(person, style: theme.textTheme.titleMedium),
                              Text(
                                owedToYou
                                    ? 'They owe you'
                                    : bal < 0
                                        ? 'You owe them'
                                        : 'Settled',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '₹${bal.abs().toStringAsFixed(0)}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color:
                                owedToYou ? AppColors.mint : AppColors.coral,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Add entry',
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () {
                            Navigator.push(
                              context,
                              fosRoute(
                                AddKhataEntryPage(prefillPerson: person),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          tooltip: 'Mark settled',
                          icon: const Icon(Icons.done_all_rounded),
                          onPressed: () async {
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Settle khata?'),
                                content: Text(
                                  'Mark all open entries with $person as settled?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('Cancel'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text('Settle'),
                                  ),
                                ],
                              ),
                            );
                            if (ok == true) {
                              await khata.settlePerson(person);
                            }
                          },
                        ),
                      ],
                    ),
                  );
                }),
              const SizedBox(height: AppSpacing.lg),
              const FosSectionHeader(title: 'Recent open entries'),
              if (entries.isEmpty)
                FosSurface(
                  child: Text(
                    'No open entries yet.',
                    style: theme.textTheme.bodyMedium,
                  ),
                )
              else
                ...entries.take(20).map((e) {
                  final isGive = e['type'] == 'give';
                  final date = DateTime.tryParse('${e['date']}');
                  final dateLabel = date == null
                      ? ''
                      : '${date.day}/${date.month}/${date.year}';
                  final amount = (e['amount'] as num?)?.toDouble() ?? 0;
                  return FosSurface(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      children: [
                        FosIconBadge(
                          icon: isGive
                              ? Icons.south_west_rounded
                              : Icons.north_east_rounded,
                          color: isGive ? AppColors.mint : AppColors.coral,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${e['person']} · ${isGive ? 'Gave' : 'Took'}',
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(
                                [
                                  dateLabel,
                                  if ('${e['note']}'.isNotEmpty) '${e['note']}',
                                ].where((s) => s.isNotEmpty).join(' · '),
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '₹${amount.toStringAsFixed(0)}',
                          style: theme.textTheme.titleMedium,
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () => khata.deleteEntry(e['_key']),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }

  Widget _miniStat(ThemeData theme, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
        ),
      ],
    );
  }
}
