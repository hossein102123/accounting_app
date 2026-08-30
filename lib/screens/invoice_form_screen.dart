import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/person_provider.dart';
import '../providers/invoice_provider.dart';
import '../models/person.dart';
import '../models/invoice.dart';
import '../models/invoice_form_item.dart';
import '../utils/theme.dart';

class InvoiceFormScreen extends StatefulWidget {
  const InvoiceFormScreen({super.key});

  @override
  State<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _InvoiceFormScreenState extends State<InvoiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _discountController = TextEditingController(text: '0');
  final _taxController = TextEditingController(text: '0');
  final _notesController = TextEditingController();
  Person? _selectedPerson;
  String _selectedType = 'sale';
  DateTime _selectedDate = DateTime.now();
  DateTime? _dueDate;
  List<InvoiceFormItem> _items = [];

  @override
  void initState() {
    super.initState();
    _addItem();
  }

  @override
  void dispose() {
    _discountController.dispose();
    _taxController.dispose();
    _notesController.dispose();
    for (var item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  double get _subtotal {
    double total = 0;
    for (var item in _items) {
      final qty = int.tryParse(item.quantityController.text) ?? 0;
      final price = double.tryParse(item.unitPriceController.text) ?? 0;
      total += qty * price;
    }
    return total;
  }

  double get _totalDiscount {
    double total = 0;
    for (var item in _items) {
      total += double.tryParse(item.discountController.text) ?? 0;
    }
    return total;
  }

  double get _totalTax {
    double total = 0;
    for (var item in _items) {
      total += double.tryParse(item.taxController.text) ?? 0;
    }
    return total;
  }

  double get _total => _subtotal - _totalDiscount + _totalTax;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('فاکتور جدید'),
        actions: [
          TextButton(
            onPressed: _saveInvoice,
            child: const Text(
              'ذخیره',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildTypeCard('فروش', 'sale', AppColors.success),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTypeCard('خرید', 'purchase', AppColors.error),
                  ),
                ],
              ),
              const SizedBox(height: 16),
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
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _selectDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'تاریخ',
                          prefixIcon: Icon(Icons.calendar_today_rounded),
                        ),
                        child: Text(formatDate(_selectedDate)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: _selectDueDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'سررسید',
                          prefixIcon: Icon(Icons.event_rounded),
                        ),
                        child: Text(
                          _dueDate != null ? formatDate(_dueDate!) : 'انتخاب کنید',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'اقلام فاکتور',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...List.generate(_items.length, (index) => _buildItemCard(index)),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _addItem,
                icon: const Icon(Icons.add_rounded),
                label: const Text('افزودن قلم'),
              ),
              const SizedBox(height: 24),
              _buildSummarySection(),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _discountController,
                      decoration: const InputDecoration(
                        labelText: 'تخفیف (تومان)',
                        prefixIcon: Icon(Icons.discount_rounded),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _taxController,
                      decoration: const InputDecoration(
                        labelText: 'مالیات (تومان)',
                        prefixIcon: Icon(Icons.receipt_rounded),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'توضیحات فاکتور',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'جمع کل نهایی:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      formatCurrency(
                        _total -
                            (double.tryParse(_discountController.text) ?? 0) +
                            (double.tryParse(_taxController.text) ?? 0),
                      ),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeCard(String label, String type, Color color) {
    final isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : AppColors.divider,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildItemCard(int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _items[index].descriptionController,
                    decoration: const InputDecoration(labelText: 'شرح', isDense: true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: TextFormField(
                    controller: _items[index].quantityController,
                    decoration: const InputDecoration(labelText: 'تعداد', isDense: true),
                    keyboardType: TextInputType.number,
                    onChanged: (value) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _items[index].unitPriceController,
                    decoration: const InputDecoration(labelText: 'قیمت واحد', isDense: true),
                    keyboardType: TextInputType.number,
                    onChanged: (value) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    formatCurrency(_items[index].totalPrice),
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                    textAlign: TextAlign.center,
                  ),
                ),
                if (_items.length > 1)
                  IconButton(
                    icon: const Icon(Icons.delete_rounded, color: AppColors.error, size: 20),
                    onPressed: () {
                      setState(() {
                        _items[index].dispose();
                        _items.removeAt(index);
                      });
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummarySection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          _buildSummaryRow('جمع اقلام', formatCurrency(_subtotal)),
          _buildSummaryRow('تخفیف', formatCurrency(_totalDiscount)),
          _buildSummaryRow('مالیات', formatCurrency(_totalTax)),
          const Divider(),
          _buildSummaryRow('جمع کل', formatCurrency(_total), isBold: true),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: isBold ? 16 : 14)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: isBold ? 18 : 14, color: isBold ? AppColors.primary : null)),
        ],
      ),
    );
  }

  void _addItem() {
    setState(() {
      _items.add(InvoiceFormItem());
    });
  }

  void _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1400),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _selectDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime(1400),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _saveInvoice() async {
    if (!_formKey.currentState!.validate()) return;
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حداقل یک قلم فاکتور اضافه کنید'), backgroundColor: AppColors.error),
      );
      return;
    }

    final provider = context.read<InvoiceProvider>();
    final invoiceNumber = await provider.generateInvoiceNumber();

    final invoice = Invoice(
      personId: _selectedPerson!.id!,
      invoiceNumber: invoiceNumber,
      type: _selectedType,
      totalAmount: _subtotal,
      discount: double.tryParse(_discountController.text) ?? 0,
      tax: double.tryParse(_taxController.text) ?? 0,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      date: _selectedDate,
      dueDate: _dueDate,
    );

    final items = _items.map((item) => InvoiceItem(
      invoiceId: 0,
      description: item.descriptionController.text,
      quantity: int.tryParse(item.quantityController.text) ?? 1,
      unitPrice: double.tryParse(item.unitPriceController.text) ?? 0,
      discount: double.tryParse(item.discountController.text) ?? 0,
      tax: double.tryParse(item.taxController.text) ?? 0,
    )).toList();

    await provider.addInvoice(invoice, items);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('فاکتور با موفقیت ایجاد شد'), backgroundColor: AppColors.success),
      );
    }
  }
}
