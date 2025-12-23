import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'subscription_model.dart';
import 'subscription_store.dart';

class AddSubscriptionScreen extends StatefulWidget {
  final Subscription? subscription; // null = add, non-null = edit

  const AddSubscriptionScreen({super.key, this.subscription});

  @override
  State<AddSubscriptionScreen> createState() => _AddSubscriptionScreenState();
}

class _AddSubscriptionScreenState extends State<AddSubscriptionScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _amountController;

  BillingCycle _selectedCycle = BillingCycle.monthly;
  DateTime _startDate = DateTime.now();

  bool get isEditMode => widget.subscription != null;

  @override
  void initState() {
    super.initState();

    _nameController =
        TextEditingController(text: widget.subscription?.name ?? '');
    _amountController = TextEditingController(
      text: widget.subscription?.amount.toString() ?? '',
    );

    if (isEditMode) {
      _selectedCycle = widget.subscription!.cycle;
      _startDate = widget.subscription!.startDate;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  void _saveSubscription() async {
    if (!_formKey.currentState!.validate()) return;

    final store = SubscriptionStore();

    if (isEditMode) {
      final sub = widget.subscription!;
      sub.name = _nameController.text.trim();
      sub.amount = double.parse(_amountController.text.trim());
      sub.cycle = _selectedCycle;
      sub.startDate = _startDate;
      sub.markUpdated();

      await store.updateSubscription(sub);
    } else {
      final newSub = Subscription(
        name: _nameController.text.trim(),
        amount: double.parse(_amountController.text.trim()),
        cycle: _selectedCycle,
        startDate: _startDate,
      );

      await store.addSubscription(newSub);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Subscription' : 'Add Subscription'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              /// NAME
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Subscription Name',
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter name' : null,
              ),

              const SizedBox(height: 16),

              /// AMOUNT
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enter amount';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Enter valid number';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              /// BILLING CYCLE
              DropdownButtonFormField<BillingCycle>(
                initialValue: _selectedCycle,
                decoration: const InputDecoration(
                  labelText: 'Billing Cycle',
                ),
                items: BillingCycle.values.map((cycle) {
                  return DropdownMenuItem(
                    value: cycle,
                    child: Text(
                      cycle == BillingCycle.monthly ? 'Monthly' : 'Yearly',
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCycle = value);
                  }
                },
              ),

              const SizedBox(height: 16),

              /// START DATE
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Start Date'),
                subtitle:
                    Text(DateFormat.yMMMd().format(_startDate)),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDate,
              ),

              const SizedBox(height: 32),

              /// SAVE BUTTON
              ElevatedButton(
                onPressed: _saveSubscription,
                child: Text(isEditMode ? 'Update Subscription' : 'Add Subscription'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
