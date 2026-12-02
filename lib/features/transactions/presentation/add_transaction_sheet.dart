import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/formatters/currency_formatter.dart';
import '../../settings/currency_controller.dart';
import '../logic/transactions_controller.dart';

class AddTransactionSheet extends ConsumerStatefulWidget {
  const AddTransactionSheet({super.key, this.transaction});

  final Transaction? transaction;

  static Future<void> show(BuildContext context, {Transaction? transaction}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AddTransactionSheet(transaction: transaction),
    );
  }

  @override
  ConsumerState<AddTransactionSheet> createState() =>
      _AddTransactionSheetState();
}

class _AddTransactionSheetState extends ConsumerState<AddTransactionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  late CurrencyFormatter _formatter;

  late String _type;
  int? _categoryId;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    _type = transaction?.type ?? 'expense';
    _categoryId = transaction?.categoryId;
    _date = transaction?.date ?? DateTime.now();
    final currency = ref.read(currencyFormatterProvider);
    _formatter = currency;
    if (transaction != null) {
      _amountController.text = (transaction.amount / _formatter.factor)
          .toStringAsFixed(_formatter.config.decimalPlaces);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null) return;

    final controller = ref.read(transactionsControllerProvider);
    final parsed = _formatter.parse(_amountController.text);
    if (parsed.minorUnits == null) return;

    if (widget.transaction == null) {
      await controller.add(
        type: _type,
        amountMinor: parsed.minorUnits!,
        categoryId: _categoryId!,
        date: _date,
        note: '', // Note field removed
      );
    } else {
      await controller.update(
        id: widget.transaction!.id,
        type: _type,
        amountMinor: parsed.minorUnits!,
        categoryId: _categoryId!,
        date: _date,
        note: '', // Note field removed
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.transaction == null
                    ? 'Add transaction'
                    : 'Edit transaction',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'expense',
                    label: Text('Expense'),
                    icon: Icon(Icons.arrow_upward),
                  ),
                  ButtonSegment(
                    value: 'income',
                    label: Text('Income'),
                    icon: Icon(Icons.arrow_downward),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (value) =>
                    setState(() => _type = value.first),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Amount',
                  prefixText: '${_formatter.config.symbol} ',
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  final result = _formatter.parse(value ?? '');
                  return result.error;
                },
              ),
              const SizedBox(height: 16),
              categories.when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const Text('Unable to load categories'),
                data: (items) => DropdownButtonFormField<int>(
                  initialValue: _categoryId,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: items
                      .map(
                        (category) => DropdownMenuItem<int>(
                          value: category.id,
                          child: Text(category.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _categoryId = value),
                  validator: (value) =>
                      value == null ? 'Select a category' : null,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}',
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _save,
                child: Text(
                  widget.transaction == null
                      ? 'Save transaction'
                      : 'Save changes',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
