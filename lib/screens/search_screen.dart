import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/person_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/invoice_provider.dart';
import '../models/person.dart';
import '../models/transaction.dart';
import '../models/invoice.dart';
import '../utils/theme.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  late TabController _tabController;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('جستجوی پیشرفته'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'اشخاص'),
            Tab(text: 'تراکنش‌ها'),
            Tab(text: 'فاکتورها'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPersonsResults(),
                _buildTransactionsResults(),
                _buildInvoicesResults(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'جستجو...',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _query.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                )
              : null,
        ),
        onChanged: (value) {
          setState(() => _query = value);
        },
      ),
    );
  }

  Widget _buildPersonsResults() {
    return Consumer<PersonProvider>(
      builder: (context, provider, child) {
        if (_query.isEmpty) {
          return const Center(
            child: Text('عبارتی را جستجو کنید'),
          );
        }

        final results = provider.persons.where((p) =>
            p.name.contains(_query) ||
            (p.phone?.contains(_query) ?? false) ||
            (p.address?.contains(_query) ?? false)).toList();

        if (results.isEmpty) {
          return const Center(child: Text('نتیجه‌ای یافت نشد'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: results.length,
          itemBuilder: (context, index) {
            final person = results[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: Text(
                    person.name.substring(0, 1),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                title: Text(person.name),
                subtitle: person.phone != null ? Text(person.phone!) : null,
                trailing: Text(
                  formatCurrency(person.balance),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: person.balance >= 0
                        ? AppColors.success
                        : AppColors.error,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTransactionsResults() {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        if (_query.isEmpty) {
          return const Center(
            child: Text('عبارتی را جستجو کنید'),
          );
        }

        final results = provider.transactions.where((t) =>
            (t.description?.contains(_query) ?? false) ||
            t.type.contains(_query)).toList();

        if (results.isEmpty) {
          return const Center(child: Text('نتیجه‌ای یافت نشد'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: results.length,
          itemBuilder: (context, index) {
            final transaction = results[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(
                  transaction.isReceipt
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded,
                  color: transaction.isReceipt
                      ? AppColors.success
                      : AppColors.error,
                ),
                title: Text(transaction.typeLabel),
                subtitle: Text(formatDate(transaction.date)),
                trailing: Text(
                  formatCurrency(transaction.amount),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: transaction.isReceipt
                        ? AppColors.success
                        : AppColors.error,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInvoicesResults() {
    return Consumer<InvoiceProvider>(
      builder: (context, provider, child) {
        if (_query.isEmpty) {
          return const Center(
            child: Text('عبارتی را جستجو کنید'),
          );
        }

        final results = provider.invoices.where((i) =>
            i.invoiceNumber.contains(_query) ||
            (i.notes?.contains(_query) ?? false) ||
            i.type.contains(_query)).toList();

        if (results.isEmpty) {
          return const Center(child: Text('نتیجه‌ای یافت نشد'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: results.length,
          itemBuilder: (context, index) {
            final invoice = results[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(
                  invoice.type == 'sale'
                      ? Icons.shopping_cart_rounded
                      : Icons.shopping_bag_rounded,
                  color: invoice.type == 'sale'
                      ? AppColors.success
                      : AppColors.error,
                ),
                title: Text(invoice.invoiceNumber),
                subtitle: Text('${invoice.typeLabel} - ${invoice.statusLabel}'),
                trailing: Text(
                  formatCurrency(invoice.finalAmount),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
