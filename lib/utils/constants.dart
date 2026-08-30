import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'حسابداری هوشمند';
  static const String appVersion = '1.0.0';
  
  static const List<Map<String, dynamic>> menuItems = [
    {
      'title': 'اشخاص',
      'icon': Icons.people_rounded,
      'color': Color(0xFF6C63FF),
      'route': '/persons',
    },
    {
      'title': 'دریافت و پرداخت',
      'icon': Icons.receipt_long_rounded,
      'color': Color(0xFF00C853),
      'route': '/transactions',
    },
    {
      'title': 'فاکتور',
      'icon': Icons.description_rounded,
      'color': Color(0xFF00D2FF),
      'route': '/invoices',
    },
    {
      'title': 'صورتحساب',
      'icon': Icons.account_balance_rounded,
      'color': Color(0xFFFFB300),
      'route': '/statement',
    },
    {
      'title': 'گزارش‌ها',
      'icon': Icons.analytics_rounded,
      'color': Color(0xFFFF6584),
      'route': '/reports',
    },
    {
      'title': 'جستجو',
      'icon': Icons.search_rounded,
      'color': Color(0xFF2196F3),
      'route': '/search',
    },
    {
      'title': 'یادآوری',
      'icon': Icons.notifications_active_rounded,
      'color': Color(0xFFFF9800),
      'route': '/reminders',
    },
    {
      'title': 'پشتیبانی',
      'icon': Icons.backup_rounded,
      'color': Color(0xFF9C27B0),
      'route': '/backup',
    },
  ];

  static const List<String> personTypes = [
    'هر دو',
    'مشتری',
    'فروشنده',
  ];

  static const List<String> transactionTypes = [
    'دریافت',
    'پرداخت',
  ];

  static const List<String> invoiceStatuses = [
    'در انتظار',
    'پرداخت شده',
    'پرداخت جزئی',
    'لغو شده',
  ];
}
