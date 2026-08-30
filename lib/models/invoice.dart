class Invoice {
  final int? id;
  final int personId;
  final String invoiceNumber;
  final String type; // 'sale' or 'purchase'
  final double totalAmount;
  final double discount;
  final double tax;
  final String? notes;
  final DateTime date;
  final DateTime? dueDate;
  final String status; // 'pending', 'paid', 'partial', 'cancelled'
  final DateTime createdAt;

  Invoice({
    this.id,
    required this.personId,
    required this.invoiceNumber,
    required this.type,
    required this.totalAmount,
    this.discount = 0.0,
    this.tax = 0.0,
    this.notes,
    DateTime? date,
    this.dueDate,
    this.status = 'pending',
    DateTime? createdAt,
  })  : date = date ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now();

  double get finalAmount => totalAmount - discount + tax;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'person_id': personId,
      'invoice_number': invoiceNumber,
      'type': type,
      'total_amount': totalAmount,
      'discount': discount,
      'tax': tax,
      'notes': notes,
      'date': date.toIso8601String(),
      'due_date': dueDate?.toIso8601String(),
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Invoice.fromMap(Map<String, dynamic> map) {
    return Invoice(
      id: map['id']?.toInt(),
      personId: map['person_id']?.toInt() ?? 0,
      invoiceNumber: map['invoice_number'] ?? '',
      type: map['type'] ?? '',
      totalAmount: (map['total_amount'] ?? 0.0).toDouble(),
      discount: (map['discount'] ?? 0.0).toDouble(),
      tax: (map['tax'] ?? 0.0).toDouble(),
      notes: map['notes'],
      date: DateTime.parse(map['date']),
      dueDate: map['due_date'] != null ? DateTime.parse(map['due_date']) : null,
      status: map['status'] ?? 'pending',
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Invoice copyWith({
    int? id,
    int? personId,
    String? invoiceNumber,
    String? type,
    double? totalAmount,
    double? discount,
    double? tax,
    String? notes,
    DateTime? date,
    DateTime? dueDate,
    String? status,
    DateTime? createdAt,
  }) {
    return Invoice(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      type: type ?? this.type,
      totalAmount: totalAmount ?? this.totalAmount,
      discount: discount ?? this.discount,
      tax: tax ?? this.tax,
      notes: notes ?? this.notes,
      date: date ?? this.date,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get typeLabel => type == 'sale' ? 'فروش' : 'خرید';

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'در انتظار';
      case 'paid':
        return 'پرداخت شده';
      case 'partial':
        return 'پرداخت جزئی';
      case 'cancelled':
        return 'لغو شده';
      default:
        return status;
    }
  }
}

class InvoiceItem {
  final int? id;
  final int invoiceId;
  final String description;
  final int quantity;
  final double unitPrice;
  final double discount;
  final double tax;

  InvoiceItem({
    this.id,
    required this.invoiceId,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    this.discount = 0.0,
    this.tax = 0.0,
  });

  double get totalPrice => (quantity * unitPrice) - discount + tax;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'description': description,
      'quantity': quantity,
      'unit_price': unitPrice,
      'discount': discount,
      'tax': tax,
    };
  }

  factory InvoiceItem.fromMap(Map<String, dynamic> map) {
    return InvoiceItem(
      id: map['id']?.toInt(),
      invoiceId: map['invoice_id']?.toInt() ?? 0,
      description: map['description'] ?? '',
      quantity: map['quantity']?.toInt() ?? 1,
      unitPrice: (map['unit_price'] ?? 0.0).toDouble(),
      discount: (map['discount'] ?? 0.0).toDouble(),
      tax: (map['tax'] ?? 0.0).toDouble(),
    );
  }
}
