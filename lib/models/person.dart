class Person {
  final int? id;
  final String name;
  final String? phone;
  final String? address;
  final String? description;
  final String type; // 'customer' or 'vendor' or 'both'
  final double balance;
  final DateTime createdAt;
  final DateTime updatedAt;

  Person({
    this.id,
    required this.name,
    this.phone,
    this.address,
    this.description,
    this.type = 'both',
    this.balance = 0.0,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'address': address,
      'description': description,
      'type': type,
      'balance': balance,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Person.fromMap(Map<String, dynamic> map) {
    return Person(
      id: map['id']?.toInt(),
      name: map['name'] ?? '',
      phone: map['phone'],
      address: map['address'],
      description: map['description'],
      type: map['type'] ?? 'both',
      balance: (map['balance'] ?? 0.0).toDouble(),
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  Person copyWith({
    int? id,
    String? name,
    String? phone,
    String? address,
    String? description,
    String? type,
    double? balance,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Person(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      description: description ?? this.description,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  String get typeLabel {
    switch (type) {
      case 'customer':
        return 'مشتری';
      case 'vendor':
        return 'فروشنده';
      default:
        return 'هر دو';
    }
  }

  bool get isDebt => balance < 0;
  bool get isCredit => balance > 0;
}
