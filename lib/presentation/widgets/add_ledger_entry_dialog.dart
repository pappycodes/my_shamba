import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/ledger_bloc.dart';

class AddLedgerEntryDialog extends StatefulWidget {
  final String farmId;
  const AddLedgerEntryDialog({super.key, required this.farmId});

  @override
  State<AddLedgerEntryDialog> createState() => _AddLedgerEntryDialogState();
}

class _AddLedgerEntryDialogState extends State<AddLedgerEntryDialog> {
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _partyCtrl = TextEditingController();
  String _selectedCategory = 'Income';
  String? _errorText;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Transaction'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_errorText != null) ...[
              Container(
                padding: const EdgeInsets.all(8),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_errorText!, style: TextStyle(color: Colors.red.shade700, fontSize: 13)),
              ),
            ],
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              items: const [
                DropdownMenuItem(value: 'Income', child: Text('Income (+)')),
                DropdownMenuItem(value: 'Expense', child: Text('Expense (-)')),
              ],
              onChanged: (val) => setState(() => _selectedCategory = val!),
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Amount (KES)', hintText: 'e.g. 1500'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descCtrl,
              decoration: const InputDecoration(
                  labelText: 'Description (e.g. Milk Sales, Worker Wages)'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _partyCtrl,
              decoration: const InputDecoration(
                  labelText: 'Associated Person (e.g. Buyer, Supplier)'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            final amount = double.tryParse(_amountCtrl.text.trim());
            if (amount == null || amount <= 0) {
              setState(() => _errorText = 'Please enter a valid amount greater than 0');
              return;
            }
            if (_descCtrl.text.trim().isEmpty) {
              setState(() => _errorText = 'Please provide a transaction description');
              return;
            }

            context.read<LedgerBloc>().add(AddEntry(
                  farmId: widget.farmId,
                  amount: amount,
                  category: _selectedCategory,
                  description: _descCtrl.text.trim(),
                  date: DateTime.now(),
                  associatedParty: _partyCtrl.text.trim(),
                ));

            Navigator.pop(context);
          },
          child: const Text('Save Transaction'),
        )
      ],
    );
  }
}
