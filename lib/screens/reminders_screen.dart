import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/person_provider.dart';
import '../models/reminder.dart';
import '../models/person.dart';
import '../utils/theme.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('یادآوری‌ها'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddReminderDialog(),
          ),
        ],
      ),
      body: Consumer<ReminderProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.reminders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_active_rounded,
                    size: 80,
                    color: AppColors.textHint,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'یادآوری ثبت نشده',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _showAddReminderDialog(),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('افزودن یادآوری'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              if (provider.overdueReminders.isNotEmpty)
                _buildOverdueSection(provider.overdueReminders),
              Expanded(
                child: _buildRemindersList(provider.reminders),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOverdueSection(List<Reminder> overdue) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.error.withOpacity(0.1),
      child: Row(
        children: [
          const Icon(Icons.warning_rounded, color: AppColors.error),
          const SizedBox(width: 8),
          Text(
            '${overdue.length} یادآوری سررسید گذشته',
            style: const TextStyle(
              color: AppColors.error,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRemindersList(List<Reminder> reminders) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reminders.length,
      itemBuilder: (context, index) {
        final reminder = reminders[index];
        return _buildReminderCard(reminder);
      },
    );
  }

  Widget _buildReminderCard(Reminder reminder) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: reminder.isCompleted
                ? AppColors.success.withOpacity(0.1)
                : reminder.isOverdue
                    ? AppColors.error.withOpacity(0.1)
                    : AppColors.warning.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            reminder.isCompleted
                ? Icons.check_circle_rounded
                : reminder.isOverdue
                    ? Icons.warning_rounded
                    : Icons.notifications_active_rounded,
            color: reminder.isCompleted
                ? AppColors.success
                : reminder.isOverdue
                    ? AppColors.error
                    : AppColors.warning,
          ),
        ),
        title: Text(
          reminder.title,
          style: TextStyle(
            decoration:
                reminder.isCompleted ? TextDecoration.lineThrough : null,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (reminder.description != null &&
                reminder.description!.isNotEmpty)
              Text(
                reminder.description!,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            Text(
              'سررسید: ${formatDate(reminder.dueDate)}',
              style: TextStyle(
                color: reminder.isOverdue ? AppColors.error : AppColors.textHint,
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                reminder.isCompleted
                    ? Icons.undo_rounded
                    : Icons.check_circle_outline_rounded,
                color: reminder.isCompleted
                    ? AppColors.warning
                    : AppColors.success,
              ),
              onPressed: () {
                context.read<ReminderProvider>().toggleComplete(reminder);
              },
            ),
            IconButton(
              icon: const Icon(
                Icons.delete_rounded,
                color: AppColors.error,
                size: 20,
              ),
              onPressed: () {
                _deleteReminder(reminder);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddReminderDialog() {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    Person? selectedPerson;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('یادآوری جدید'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'عنوان *',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'توضیحات',
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<Person>(
                    value: selectedPerson,
                    decoration: const InputDecoration(
                      labelText: 'مرتبط با شخص',
                    ),
                    items: context.read<PersonProvider>().persons.map((person) {
                      return DropdownMenuItem(
                        value: person,
                        child: Text(person.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() => selectedPerson = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setDialogState(() => selectedDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'تاریخ سررسید',
                      ),
                      child: Text(formatDate(selectedDate)),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('لغو'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (titleController.text.trim().isEmpty) return;

                  final reminder = Reminder(
                    personId: selectedPerson?.id,
                    title: titleController.text.trim(),
                    description: descriptionController.text.trim().isNotEmpty
                        ? descriptionController.text.trim()
                        : null,
                    dueDate: selectedDate,
                  );

                  context.read<ReminderProvider>().addReminder(reminder);
                  Navigator.pop(context);
                },
                child: const Text('افزودن'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _deleteReminder(Reminder reminder) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف یادآوری'),
        content: Text('آیا از حذف "${reminder.title}" اطمینان دارید؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('لغو'),
          ),
          TextButton(
            onPressed: () {
              context.read<ReminderProvider>().deleteReminder(reminder.id!);
              Navigator.pop(context);
            },
            child: const Text(
              'حذف',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
