import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/invoice_provider.dart';
import '../providers/person_provider.dart';
import '../models/invoice.dart';
import '../models/person.dart';
import '../utils/theme.dart';

class InvoiceDetailScreen extends StatefulWidget {
  final Invoice invoice;
  const InvoiceDetailScreen({super.key, required this.invoice});

  @override
  State<InvoiceDetailScreen> createState() => _InvoiceDetailScreenState();
}

class _InvoiceDetailScreenState extends State<InvoiceDetailScreen> {
  List<InvoiceItem> _items = [];
  Person? _person;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final items = await context
        .read<InvoiceProvider>()
        .getInvoiceItems(widget.invoice.id!);
    final person = await context
        .read<PersonProvider>()
        .getPerson(widget.invoice.personId);
    setState(() {
      _items = items;
      _person = person;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('جزئیات فاکتور'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print_rounded),
            onPressed: _printInvoice,
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: _shareInvoice,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Invoice header
            _buildInvoiceHeader(),
            const SizedBox(height: 16),

            // Items list
            _buildItemsSection(),
            const SizedBox(height: 16),

            // Summary
            _buildSummarySection(),
            const SizedBox(height: 16),

            // Notes
            if (widget.invoice.notes != null &&
                widget.invoice.notes!.isNotEmpty)
              _buildNotesSection(),

            const SizedBox(height: 16),

            // Status change buttons
            if (widget.invoice.status != 'paid')
              ElevatedButton.icon(
                onPressed: _markAsPaid,
                icon: const Icon(Icons.check_circle_rounded),
                label: const Text('علامت پرداخت شده'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              widget.invoice.type == 'sale' ? 'فاکتور فروش' : 'فاکتور خرید',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'شماره: ${widget.invoice.invoiceNumber}',
              style: const TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('تاریخ: ${formatDate(widget.invoice.date)}'),
                if (widget.invoice.dueDate != null)
                  Text('سررسید: ${formatDate(widget.invoice.dueDate!)}'),
              ],
            ),
            const SizedBox(height: 8),
            if (_person != null)
              Text(
                'شخص: ${_person!.name}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'اقلام فاکتور',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            // Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Expanded(flex: 3, child: Text('شرح', style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 1, child: Text('تعداد', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                  Expanded(flex: 2, child: Text('قیمت', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                  Expanded(flex: 2, child: Text('جمع', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ..._items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                          flex: 3,
                          child: Text(item.description)),
                      Expanded(
                          flex: 1,
                          child: Text('${item.quantity}',
                              textAlign: TextAlign.center)),
                      Expanded(
                          flex: 2,
                          child: Text(formatCurrency(item.unitPrice),
                              textAlign: TextAlign.center)),
                      Expanded(
                          flex: 2,
                          child: Text(
                              formatCurrency(item.totalPrice),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center)),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildSummarySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSummaryRow(
                'جمع اقلام', formatCurrency(widget.invoice.totalAmount)),
            _buildSummaryRow('تخفیف', formatCurrency(widget.invoice.discount)),
            _buildSummaryRow('مالیات', formatCurrency(widget.invoice.tax)),
            const Divider(),
            _buildSummaryRow(
              'جمع کل',
              formatCurrency(widget.invoice.finalAmount),
              isBold: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              )),
          Text(value,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: isBold ? AppColors.primary : null,
              )),
        ],
      ),
    );
  }

  Widget _buildNotesSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'توضیحات',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              widget.invoice.notes!,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  void _markAsPaid() async {
    final updated = widget.invoice.copyWith(status: 'paid');
    await context.read<InvoiceProvider>().updateInvoice(updated);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('فاکتور به عنوان پرداخت شده علامت‌گذاری شد'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    }
  }

  void _printInvoice() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('قابلیت چاپ به زودی اضافه می‌شود')),
    );
  }

  void _shareInvoice() {
    final text = '''
فاکتور ${widget.invoice.typeLabel}
شماره: ${widget.invoice.invoiceNumber}
تاریخ: ${formatDate(widget.invoice.date)}
شخص: ${_person?.name ?? 'نامشخص'}
جمع کل: ${formatCurrency(widget.invoice.finalAmount)}
''';
    // share_plus would be used here
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('قابلیت اشتراک‌گذاری به زودی اضافه می‌شود')),
    );
  }
}
