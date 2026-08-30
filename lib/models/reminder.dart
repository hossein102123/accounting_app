class Reminder {
  final int? id;
  final int? personId;
  final String? invoiceId;
  final String title;
  final String? description;
  final DateTime dueDate;
  final bool isCompleted;
  final DateTime createdAt;

  Reminder({
    this.id,
    this.personId,
    this.invoiceId,
    required this.title,
    this.description,
    required this.dueDate,
    this.isCompleted = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'person_id': personId,
      'invoice_id': invoiceId,
      'title': title,
      'description': description,
      'due_date': dueDate.toIso8601String(),
      'is_completed': isCompleted ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Reminder.fromMap(Map<String, dynamic> map) {
    return Reminder(
      id: map['id']?.toInt(),
      personId: map['person_id']?.toInt(),
      invoiceId: map['invoice_id'],
      title: map['title'] ?? '',
      description: map['description'],
      dueDate: DateTime.parse(map['due_date']),
      isCompleted: map['is_completed'] == 1,
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Reminder copyWith({
    int? id,
    int? personId,
    String? invoiceId,
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
    DateTime? createdAt,
  }) {
    return Reminder(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      invoiceId: invoiceId ?? this.invoiceId,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isOverdue => dueDate.isBefore(DateTime.now()) && !isCompleted;

  int get daysUntilDue => dueDate.difference(DateTime.now()).inDays;
}
