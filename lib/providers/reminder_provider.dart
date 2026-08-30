import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/reminder.dart';

class ReminderProvider with ChangeNotifier {
  List<Reminder> _reminders = [];
  bool _isLoading = false;

  List<Reminder> get reminders => _reminders;
  bool get isLoading => _isLoading;

  List<Reminder> get pendingReminders =>
      _reminders.where((r) => !r.isCompleted).toList();

  List<Reminder> get overdueReminders =>
      _reminders.where((r) => r.isOverdue).toList();

  int get pendingCount => pendingReminders.length;

  Future<void> loadReminders() async {
    _isLoading = true;
    notifyListeners();

    try {
      _reminders = await DatabaseHelper.instance.getAllReminders();
    } catch (e) {
      debugPrint('Error loading reminders: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addReminder(Reminder reminder) async {
    try {
      final id = await DatabaseHelper.instance.insertReminder(reminder);
      _reminders.add(reminder.copyWith(id: id));
      _reminders.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding reminder: $e');
    }
  }

  Future<void> updateReminder(Reminder reminder) async {
    try {
      await DatabaseHelper.instance.updateReminder(reminder);
      final index = _reminders.indexWhere((r) => r.id == reminder.id);
      if (index != -1) {
        _reminders[index] = reminder;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating reminder: $e');
    }
  }

  Future<void> toggleComplete(Reminder reminder) async {
    final updated = reminder.copyWith(isCompleted: !reminder.isCompleted);
    await updateReminder(updated);
  }

  Future<void> deleteReminder(int id) async {
    try {
      await DatabaseHelper.instance.deleteReminder(id);
      _reminders.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting reminder: $e');
    }
  }
}
