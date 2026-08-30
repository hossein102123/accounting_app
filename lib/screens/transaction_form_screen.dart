import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/person_provider.dart';
import '../providers/transaction_provider.dart';
import '../models/person.dart';
import '../models/transaction.dart';
import '../utils/theme.dart';

class TransactionFormScreen extends StatefulWidget {
  const TransactionFormScreen({super.key});

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedType = 'receipt';
  Person? _selectedPerson;
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تراکنش جدید'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Type selector
              Row(
                children: [
                  Expanded(
                    child: _buildTypeCard(
                      'دریافت',
                      'receipt',
                      Icons.arrow_downward_rounded,
                      AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTypeCard(
                      'پرداخت',
                      'payment',
                      Icons.arrow_upward_rounded,
                      AppColors.error,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Person selector
              Consumer<PersonProvider>(
                builder: (context, provider, child) {
                  return DropdownButtonFormField<Person>(
                    value: _selectedPerson,
                    decoration: const InputDecoration(
                      labelText: 'انتخاب شخص *',
                      prefixIcon: Icon(Icons.person_rounded),
                    ),
                    items: provider.persons.map((person) {
                      return DropdownMenuItem(
                        value: person,
                        child: Text(person.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedPerson = value);
                    },
                    validator: (value) {
                      if (value == null) return 'لطفاً شخص را انتخاب کنید';
                      return null;
                    },
                  );
                },
              ),
              const SizedBox(height: 16),

              // Amount
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'مبلغ (تومان) *',
                  prefixIcon: Icon(Icons.monetization_on_rounded),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'لطفاً مبلغ را وارد کنید';
                  }
                  if (double.tryParse(value.trim()) == null) {
                    return 'مبلغ نامعتبر است';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Date
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'تاریخ',
                    prefixIcon: Icon(Icons.calendar_today_rounded),
                  ),
                  child: Text(formatDate(_selectedDate)),
                ),
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'توضیحات',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              // Save button
              ElevatedButton(
                onPressed: _saveTransaction,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'ذخیره تراکنش',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeCard(String label, String type, IconData icon, Color color) {
    final isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : AppColors.divider,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1400),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;

    final transaction = Transaction(
      personId: _selectedPerson!.id!,
      type: _selectedType,
      amount: double.parse(_amountController.text.trim()),
      description: _descriptionController.text.trim().isNotEmpty
          ? _descriptionController.text.trim()
          : null,
      date: _selectedDate,
    );

    await context.read<TransactionProvider>().addTransaction(transaction);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _selectedType == 'receipt'
                ? 'دریافت ثبت شد'
                : 'پرداخت ثبت شد',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }
}
