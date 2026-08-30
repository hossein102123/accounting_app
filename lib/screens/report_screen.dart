import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/person_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/invoice_provider.dart';
import '../models/person.dart';
import '../utils/theme.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('گزارش‌ها و نمودارها'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSummaryCards(),
            const SizedBox(height: 20),
            _buildPieChart(),
            const SizedBox(height: 20),
            _buildBarChart(),
            const SizedBox(height: 20),
            _buildTopPersons(),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Consumer3<PersonProvider, TransactionProvider, InvoiceProvider>(
      builder: (context, personProv, transProv, invoiceProv, child) {
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildReportCard(
                    'کل بدهکاران',
                    '${personProv.totalDebtors} نفر',
                    AppColors.error,
                    Icons.people_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildReportCard(
                    'کل بستانکاران',
                    '${personProv.totalCreditors} نفر',
                    AppColors.success,
                    Icons.people_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildReportCard(
                    'فاکتورهای در انتظار',
                    '${invoiceProv.pendingCount}',
                    AppColors.warning,
                    Icons.pending_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildReportCard(
                    'خالص دریافتی',
                    formatCurrency(transProv.netBalance),
                    transProv.netBalance >= 0
                        ? AppColors.success
                        : AppColors.error,
                    Icons.account_balance_wallet_rounded,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildReportCard(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChart() {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final receipts = provider.totalReceipts;
        final payments = provider.totalPayments;

        if (receipts == 0 && payments == 0) {
          return const SizedBox.shrink();
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'نسبت دریافت به پرداخت',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: PieChart(
                    PieChartData(
                      sections: [
                        PieChartSectionData(
                          value: receipts,
                          title: 'دریافتی\n${formatCurrency(receipts)}',
                          color: AppColors.success,
                          radius: 80,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        PieChartSectionData(
                          value: payments,
                          title: 'پرداختی\n${formatCurrency(payments)}',
                          color: AppColors.error,
                          radius: 80,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBarChart() {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        if (provider.transactions.isEmpty) {
          return const SizedBox.shrink();
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'گزارش ماهانه',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: _getMaxY(provider),
                      barGroups: _getBarGroups(provider),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final months = [
                                'فروردین', 'اردیبهشت', 'خرداد',
                                'تیر', 'مرداد', 'شهریور',
                                'مهر', 'آبان', 'آذر',
                                'دی', 'بهمن', 'اسفند'
                              ];
                              final monthIndex = value.toInt() - 1;
                              if (monthIndex >= 0 && monthIndex < 12) {
                                return Text(
                                  months[monthIndex],
                                  style: const TextStyle(fontSize: 10),
                                );
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 60,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                _formatCompact(value),
                                style: const TextStyle(fontSize: 10),
                              );
                            },
                          ),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: false),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLegend('دریافتی', AppColors.success),
                    const SizedBox(width: 24),
                    _buildLegend('پرداختی', AppColors.error),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  double _getMaxY(TransactionProvider provider) {
    double max = 0;
    for (var t in provider.transactions) {
      if (t.amount > max) max = t.amount;
    }
    return max * 1.2;
  }

  List<BarChartGroupData> _getBarGroups(TransactionProvider provider) {
    final Map<int, Map<String, double>> monthlyData = {};

    for (var t in provider.transactions) {
      final month = t.date.month;
      if (!monthlyData.containsKey(month)) {
        monthlyData[month] = {'receipt': 0, 'payment': 0};
      }
      if (t.isReceipt) {
        monthlyData[month]!['receipt'] =
            (monthlyData[month]!['receipt'] ?? 0) + t.amount;
      } else {
        monthlyData[month]!['payment'] =
            (monthlyData[month]!['payment'] ?? 0) + t.amount;
      }
    }

    return monthlyData.entries.map((entry) {
      return BarChartGroupData(
        x: entry.key,
        barRods: [
          BarChartRodData(
            toY: entry.value['receipt'] ?? 0,
            color: AppColors.success,
            width: 12,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
          BarChartRodData(
            toY: entry.value['payment'] ?? 0,
            color: AppColors.error,
            width: 12,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    }).toList();
  }

  String _formatCompact(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.toStringAsFixed(0);
  }

  Widget _buildLegend(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildTopPersons() {
    return Consumer<PersonProvider>(
      builder: (context, provider, child) {
        final sortedPersons = List<Person>.from(provider.persons)
          ..sort((a, b) => b.balance.abs().compareTo(a.balance.abs()));

        if (sortedPersons.isEmpty) return const SizedBox.shrink();

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'بیشترین تراکنش',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...sortedPersons.take(5).map((person) => ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                        child: Text(
                          person.name.isNotEmpty ? person.name.substring(0, 1) : '?',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      title: Text(person.name),
                      trailing: Text(
                        formatCurrency(person.balance.abs()),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: person.balance >= 0
                              ? AppColors.success
                              : AppColors.error,
                        ),
                      ),
                    )),
              ],
            ),
          ),
        );
      },
    );
  }
}
