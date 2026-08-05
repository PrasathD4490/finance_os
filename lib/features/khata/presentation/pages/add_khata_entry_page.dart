import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../services/khata_service.dart';

class AddKhataEntryPage extends StatefulWidget {
  const AddKhataEntryPage({super.key, this.prefillPerson});

  final String? prefillPerson;

  @override
  State<AddKhataEntryPage> createState() => _AddKhataEntryPageState();
}

class _AddKhataEntryPageState extends State<AddKhataEntryPage> {
  final _person = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String _type = 'give';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.prefillPerson != null) {
      _person.text = widget.prefillPerson!;
    }
  }

  @override
  void dispose() {
    _person.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await KhataService.instance.addEntry(
        person: _person.text,
        type: _type,
        amount: double.tryParse(_amount.text) ?? 0,
        note: _note.text,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FosScaffold(
      title: 'Add khata entry',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FosSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Who & what', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _person,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Friend / person name',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _amount,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixIcon: Icon(Icons.currency_rupee_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _note,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Type', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('I gave (they owe me)'),
                        selected: _type == 'give',
                        selectedColor: AppColors.mint.withValues(alpha: 0.25),
                        onSelected: (_) => setState(() => _type = 'give'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('I took (I owe them)'),
                        selected: _type == 'take',
                        selectedColor: AppColors.coral.withValues(alpha: 0.25),
                        onSelected: (_) => setState(() => _type = 'take'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                FosPrimaryButton(
                  label: _saving ? 'Saving…' : 'Save entry',
                  icon: Icons.save_outlined,
                  onPressed: _saving ? null : _save,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
