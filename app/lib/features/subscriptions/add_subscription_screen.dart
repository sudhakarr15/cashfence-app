import 'package:flutter/material.dart';
import 'subscription_model.dart';
import 'subscription_store.dart';

class AddSubscriptionScreen extends StatefulWidget {
  const AddSubscriptionScreen({super.key});

  @override
  State<AddSubscriptionScreen> createState() =>
      _AddSubscriptionScreenState();
}

class _AddSubscriptionScreenState extends State<AddSubscriptionScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _amountController = TextEditingController();

  String _cycle = 'Monthly';
  DateTime _startDate = DateTime.now();

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2010),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  void _saveSubscription() {
    if (_formKey.currentState!.validate()) {
      final subscription = Subscription(
        name: _nameController.text.trim(),
        amount: double.parse(_amountController.text),
        cycle: _cycle,
        startDate: _startDate,
      );

      // Save using Hive-backed store
      SubscriptionStore.add(subscription);

      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Subscription'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              /// Service Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Service Name',
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Enter service name'
                        : null,
              ),

              const SizedBox(height: 16),

              /// Amount
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount (₹)',
                ),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value == null || value.isEmpty
                        ? 'Enter amount'
                        : null,
              ),

              const SizedBox(height: 16),

              /// Billing Cycle
              DropdownButtonFormField<String>(
                initialValue: _cycle,
                decoration: const InputDecoration(
                  labelText: 'Billing Cycle',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Monthly',
                    child: Text('Monthly'),
                  ),
                  DropdownMenuItem(
                    value: 'Yearly',
                    child: Text('Yearly'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _cycle = value);
                  }
                },
              ),

              const SizedBox(height: 16),

              /// Start Date Picker
              InkWell(
                onTap: _pickStartDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Start Date',
                  ),
                  child: Text(
                    '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                  ),
                ),
              ),

              const SizedBox(height: 24),

              /// Save Button
              ElevatedButton(
                onPressed: _saveSubscription,
                child: const Text('Save Subscription'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
