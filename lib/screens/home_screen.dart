import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/person_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/invoice_provider.dart';
import '../providers/reminder_provider.dart';
import '../utils/theme.dart';
import '../utils/constants.dart';
import 'persons_screen.dart';
import 'transactions_screen.dart';
import 'invoices_screen.dart';
import 'report_screen.dart';
import 'search_screen.dart';
import 'reminders_screen.dart';
import 'backup_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    Future.microtask(() {
      context.read<PersonProvider>().loadPersons();
      context.read<TransactionProvider>().loadTransactions();
      context.read<InvoiceProvider>().loadInvoices();
      context.read<ReminderProvider>().loadReminders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                AppConstants.appName,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      _buildSummaryCards(),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.9,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = AppConstants.menuItems[index];
                  return _buildMenuItem(item);
                },
                childCount: AppConstants.menuItems.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Consumer2<PersonProvider, TransactionProvider>(
      builder: (context, personProv, transProv, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildSummaryItem(
              'مانده کل',
              formatCurrency(personProv.totalCredit - personProv.totalDebt),
              Icons.account_balance_wallet_rounded,
            ),
            _buildSummaryItem(
              'دریافتی',
              formatCurrency(transProv.totalReceipts),
              Icons.arrow_downward_rounded,
            ),
            _buildSummaryItem(
              'پرداختی',
              formatCurrency(transProv.totalPayments),
              Icons.arrow_upward_rounded,
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem(Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () => _navigateToScreen(item['route']),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: item['color'].withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: item['color'].withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                item['icon'],
                color: item['color'],
                size: 28,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item['title'],
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToScreen(String route) {
    Widget screen;
    switch (route) {
      case '/persons':
        screen = const PersonsScreen();
        break;
      case '/transactions':
        screen = const TransactionsScreen();
        break;
      case '/invoices':
        screen = const InvoicesScreen();
        break;
      case '/statement':
        screen = const PersonsScreen(showStatement: true);
        break;
      case '/reports':
        screen = const ReportScreen();
        break;
      case '/search':
        screen = const SearchScreen();
        break;
      case '/reminders':
        screen = const RemindersScreen();
        break;
      case '/backup':
        screen = const BackupScreen();
        break;
      default:
        return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
  }
}
