import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../database/database_helper.dart';
import '../utils/theme.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _isCreatingBackup = false;
  bool _isRestoring = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('پشتیبان‌گیری'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Backup section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      Icons.backup_rounded,
                      size: 60,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'پشتیبان‌گیری از داده‌ها',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'یک نسخه پشتیبان از تمام داده‌های شما ایجاد می‌کند',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _isCreatingBackup ? null : _createBackup,
                      icon: _isCreatingBackup
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.backup_rounded),
                      label: Text(
                          _isCreatingBackup ? 'در حال پشتیبان‌گیری...' : 'ایجاد پشتیبان'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Restore section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      Icons.restore_rounded,
                      size: 60,
                      color: AppColors.warning,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'بازیابی داده‌ها',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'بازیابی داده‌ها از فایل پشتیبان',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _isRestoring ? null : _restoreBackup,
                      icon: _isRestoring
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.restore_rounded),
                      label: Text(
                          _isRestoring ? 'در حال بازیابی...' : 'بازیابی از فایل'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Share section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      Icons.share_rounded,
                      size: 60,
                      color: AppColors.success,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'اشتراک‌گذاری پشتیبان',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'فایل پشتیبان را با دیگران به اشتراک بگذارید',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _shareBackup,
                      icon: const Icon(Icons.share_rounded),
                      label: const Text('اشتراک‌گذاری'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createBackup() async {
    setState(() => _isCreatingBackup = true);

    try {
      final data = await DatabaseHelper.instance.getAllDataForBackup();
      final jsonStr = jsonEncode(data);

      final directory = await getApplicationDocumentsDirectory();
      final now = DateTime.now();
      final fileName =
          'backup_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}.json';
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(jsonStr);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('پشتیبان با موفقیت ایجاد شد: $fileName'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطا در ایجاد پشتیبان: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }

    setState(() => _isCreatingBackup = false);
  }

  Future<void> _restoreBackup() async {
    // In a real app, you would use file_picker to select the backup file
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('قابلیت بازیابی از فایل به زودی اضافه می‌شود'),
      ),
    );
  }

  Future<void> _shareBackup() async {
    try {
      final data = await DatabaseHelper.instance.getAllDataForBackup();
      final jsonStr = jsonEncode(data);

      final directory = await getApplicationDocumentsDirectory();
      final now = DateTime.now();
      final fileName =
          'backup_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.json';
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(jsonStr);

      await Share.shareXFiles([XFile(file.path)], text: 'پشتیبان حسابداری');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطا در اشتراک‌گذاری: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}
