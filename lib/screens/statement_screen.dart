import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/person_provider.dart';
import '../providers/transaction_provider.dart';
import '../models/person.dart';
import '../models/transaction.dart';
import '../utils/theme.dart';

class StatementScreen extends StatefulWidget {
  final Person person;
  const StatementScreen({super.key, required this.person});

  @override
  State<StatementScreen> createState() => _StatementScreenState();
}

class _StatementScreenState extends State<StatementScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<TransactionProvider>().loadTransactionsByPerson(widget.person.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('صورتحساب ${widget.person.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: _shareStatement,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildPersonHeader(),
          _buildBalanceSection(),
          Expanded(child: _buildTransactionsList()),
        ],
      ),
    );
  }

  Widget _buildPersonHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Text(
              widget.person.name.substring(0, 1),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.person.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (widget.person.phone != null && widget.person.phone!.isNotEmpty)
                  Text(
                    widget.person.phone!,
                    style: const TextStyle(
                      color: Colors.white70,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceSection() {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.person.balance >= 0
                ? AppColors.success.withOpacity(0.1)
                : AppColors.error.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: widget.person.balance >= 0
                  ? AppColors.success.withOpacity(0.3)
                  : AppColors.error.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBalanceItem(
                'دریافتی',
                formatCurrency(provider.totalReceipts),
                AppColors.success,
              ),
              Container(
                width: 1,
                height: 40,
                color: AppColors.divider,
              ),
              _buildBalanceItem(
                'پرداختی',
                formatCurrency(provider.totalPayments),
                AppColors.error,
              ),
              Container(
                width: 1,
                height: 40,
                color: AppColors.divider,
              ),
              _buildBalanceItem(
                'مانده',
                formatCurrency(widget.person.balance),
                widget.person.balance >= 0
                    ? AppColors.success
                    : AppColors.error,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBalanceItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color.withOpacity(0.8),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsList() {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final transactions = provider.transactions;

        if (transactions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.receipt_long_rounded,
                  size: 80,
                  color: AppColors.textHint,
                ),
                const SizedBox(height: 16),
                const Text(
                  'تراکنشی ثبت نشده',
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
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            final transaction = transactions[index];
            return _buildTransactionCard(transaction, index);
          },
        );
      },
    );
  }

  Widget _buildTransactionCard(Transaction transaction, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: transaction.isReceipt
                ? AppColors.success.withOpacity(0.1)
                : AppColors.error.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            transaction.isReceipt
                ? Icons.arrow_downward_rounded
                : Icons.arrow_upward_rounded,
            color: transaction.isReceipt ? AppColors.success : AppColors.error,
          ),
        ),
        title: Text(transaction.typeLabel),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (transaction.description != null && transaction.description!.isNotEmpty)
              Text(
                transaction.description!,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            Text(
              formatDate(transaction.date),
              style: const TextStyle(
                color: AppColors.textHint,
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: Text(
          '${transaction.isReceipt ? '+' : '-'} ${formatCurrency(transaction.amount)}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: transaction.isReceipt ? AppColors.success : AppColors.error,
          ),
        ),
      ),
    );
  }

  void _shareStatement() {
    final text = '''
صورتحساب ${widget.person.name}
مانده حساب: ${formatCurrency(widget.person.balance)}

تاریخ صدور: ${formatDate(DateTime.now())}
''';
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('قابلیت اشتراک‌گذاری به زودی اضافه می‌شود')),
    );
  }
}
