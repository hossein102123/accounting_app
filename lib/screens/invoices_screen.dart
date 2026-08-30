import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/invoice_provider.dart';
import '../providers/person_provider.dart';
import '../models/invoice.dart';
import '../models/person.dart';
import '../utils/theme.dart';
import 'invoice_form_screen.dart';
import 'invoice_detail_screen.dart';

class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key});

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  String _filterType = 'all';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('فاکتورها'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _navigateToForm(),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSummaryBar(),
          _buildFilterChips(),
          Expanded(child: _buildInvoicesList()),
        ],
      ),
    );
  }

  Widget _buildSummaryBar() {
    return Consumer<InvoiceProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'کل فاکتورها',
                  '${provider.invoices.length}',
                  AppColors.primary,
                  Icons.description_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'در انتظار',
                  '${provider.pendingCount}',
                  AppColors.warning,
                  Icons.pending_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'پرداخت شده',
                  '${provider.paidCount}',
                  AppColors.success,
                  Icons.check_circle_rounded,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildChip('همه', 'all'),
          const SizedBox(width: 8),
          _buildChip('فروش', 'sale'),
          const SizedBox(width: 8),
          _buildChip('خرید', 'purchase'),
        ],
      ),
    );
  }

  Widget _buildChip(String label, String value) {
    final isSelected = _filterType == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => _filterType = value);
      },
      selectedColor: AppColors.primary.withOpacity(0.2),
      checkmarkColor: AppColors.primary,
    );
  }

  Widget _buildInvoicesList() {
    return Consumer2<InvoiceProvider, PersonProvider>(
      builder: (context, invoiceProvider, personProvider, child) {
        if (invoiceProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        var invoices = invoiceProvider.invoices;

        if (_filterType == 'sale') {
          invoices = invoices.where((i) => i.type == 'sale').toList();
        } else if (_filterType == 'purchase') {
          invoices = invoices.where((i) => i.type == 'purchase').toList();
        }

        if (invoices.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.description_rounded,
                  size: 80,
                  color: AppColors.textHint,
                ),
                const SizedBox(height: 16),
                const Text(
                  'فاکتوری ثبت نشده',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: invoices.length,
          itemBuilder: (context, index) {
            final invoice = invoices[index];
            final person = personProvider.persons.firstWhere(
              (p) => p.id == invoice.personId,
              orElse: () => Person(name: 'نامشخص'),
            );
            return _buildInvoiceCard(invoice, person);
          },
        );
      },
    );
  }

  Widget _buildInvoiceCard(Invoice invoice, Person person) {
    Color statusColor;
    switch (invoice.status) {
      case 'paid':
        statusColor = AppColors.success;
        break;
      case 'pending':
        statusColor = AppColors.warning;
        break;
      case 'partial':
        statusColor = AppColors.info;
        break;
      default:
        statusColor = AppColors.error;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => InvoiceDetailScreen(invoice: invoice),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: (invoice.type == 'sale' ? AppColors.success : AppColors.error)
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  invoice.type == 'sale'
                      ? Icons.shopping_cart_rounded
                      : Icons.shopping_bag_rounded,
                  color: invoice.type == 'sale' ? AppColors.success : AppColors.error,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          person.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            invoice.statusLabel,
                            style: TextStyle(
                              fontSize: 11,
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          invoice.invoiceNumber,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          formatDate(invoice.date),
                          style: const TextStyle(
                            color: AppColors.textHint,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          invoice.typeLabel,
                          style: TextStyle(
                            fontSize: 12,
                            color: invoice.type == 'sale'
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          formatCurrency(invoice.finalAmount),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: invoice.type == 'sale'
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ),
                      ],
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

  void _navigateToForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const InvoiceFormScreen()),
    );
  }
}
