import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/person.dart';
import '../models/transaction.dart' as app;
import '../models/invoice.dart';
import '../models/reminder.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('accounting.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE persons (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        address TEXT,
        description TEXT,
        type TEXT DEFAULT 'both',
        balance REAL DEFAULT 0.0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        person_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        description TEXT,
        date TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (person_id) REFERENCES persons(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE invoices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        person_id INTEGER NOT NULL,
        invoice_number TEXT NOT NULL,
        type TEXT NOT NULL,
        total_amount REAL NOT NULL,
        discount REAL DEFAULT 0.0,
        tax REAL DEFAULT 0.0,
        notes TEXT,
        date TEXT NOT NULL,
        due_date TEXT,
        status TEXT DEFAULT 'pending',
        created_at TEXT NOT NULL,
        FOREIGN KEY (person_id) REFERENCES persons(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE invoice_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_id INTEGER NOT NULL,
        description TEXT NOT NULL,
        quantity INTEGER DEFAULT 1,
        unit_price REAL NOT NULL,
        discount REAL DEFAULT 0.0,
        tax REAL DEFAULT 0.0,
        FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        person_id INTEGER,
        invoice_id TEXT,
        title TEXT NOT NULL,
        description TEXT,
        due_date TEXT NOT NULL,
        is_completed INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (person_id) REFERENCES persons(id) ON DELETE CASCADE
      )
    ''');
  }

  // ==================== PERSON OPERATIONS ====================

  Future<int> insertPerson(Person person) async {
    final db = await database;
    final map = person.toMap();
    map.remove('id');
    return await db.insert('persons', map);
  }

  Future<List<Person>> getAllPersons() async {
    final db = await database;
    final result = await db.query('persons', orderBy: 'name ASC');
    return result.map((map) => Person.fromMap(map)).toList();
  }

  Future<Person?> getPerson(int id) async {
    final db = await database;
    final result = await db.query('persons', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return Person.fromMap(result.first);
  }

  Future<int> updatePerson(Person person) async {
    final db = await database;
    final map = person.toMap();
    map['updated_at'] = DateTime.now().toIso8601String();
    return await db.update('persons', map, where: 'id = ?', whereArgs: [person.id]);
  }

  Future<int> deletePerson(int id) async {
    final db = await database;
    return await db.delete('persons', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updatePersonBalance(int personId, double amount) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE persons SET balance = balance + ?, updated_at = ? WHERE id = ?',
      [amount, DateTime.now().toIso8601String(), personId],
    );
  }

  Future<List<Person>> searchPersons(String query) async {
    final db = await database;
    final result = await db.query(
      'persons',
      where: 'name LIKE ? OR phone LIKE ? OR address LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'name ASC',
    );
    return result.map((map) => Person.fromMap(map)).toList();
  }

  // ==================== TRANSACTION OPERATIONS ====================

  Future<int> insertTransaction(app.Transaction transaction) async {
    final db = await database;
    final map = transaction.toMap();
    map.remove('id');
    final id = await db.insert('transactions', map);

    // Update person balance
    final balanceChange = transaction.isReceipt ? transaction.amount : -transaction.amount;
    await updatePersonBalance(transaction.personId, balanceChange);

    return id;
  }

  Future<List<app.Transaction>> getAllTransactions() async {
    final db = await database;
    final result = await db.query('transactions', orderBy: 'date DESC');
    return result.map((map) => app.Transaction.fromMap(map)).toList();
  }

  Future<List<app.Transaction>> getTransactionsByPerson(int personId) async {
    final db = await database;
    final result = await db.query(
      'transactions',
      where: 'person_id = ?',
      whereArgs: [personId],
      orderBy: 'date DESC',
    );
    return result.map((map) => app.Transaction.fromMap(map)).toList();
  }

  Future<List<app.Transaction>> getTransactionsByDateRange(DateTime start, DateTime end) async {
    final db = await database;
    final result = await db.query(
      'transactions',
      where: 'date >= ? AND date <= ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'date DESC',
    );
    return result.map((map) => app.Transaction.fromMap(map)).toList();
  }

  Future<int> deleteTransaction(app.Transaction transaction) async {
    final db = await database;
    // Reverse the balance change
    final balanceChange = transaction.isReceipt ? -transaction.amount : transaction.amount;
    await updatePersonBalance(transaction.personId, balanceChange);
    return await db.delete('transactions', where: 'id = ?', whereArgs: [transaction.id]);
  }

  // ==================== INVOICE OPERATIONS ====================

  Future<int> insertInvoice(Invoice invoice, List<InvoiceItem> items) async {
    final db = await database;
    final map = invoice.toMap();
    map.remove('id');
    final invoiceId = await db.insert('invoices', map);

    for (var item in items) {
      final itemMap = item.toMap();
      itemMap.remove('id');
      itemMap['invoice_id'] = invoiceId;
      await db.insert('invoice_items', itemMap);
    }

    return invoiceId;
  }

  Future<List<Invoice>> getAllInvoices() async {
    final db = await database;
    final result = await db.query('invoices', orderBy: 'date DESC');
    return result.map((map) => Invoice.fromMap(map)).toList();
  }

  Future<List<Invoice>> getInvoicesByPerson(int personId) async {
    final db = await database;
    final result = await db.query(
      'invoices',
      where: 'person_id = ?',
      whereArgs: [personId],
      orderBy: 'date DESC',
    );
    return result.map((map) => Invoice.fromMap(map)).toList();
  }

  Future<Invoice?> getInvoice(int id) async {
    final db = await database;
    final result = await db.query('invoices', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return Invoice.fromMap(result.first);
  }

  Future<List<InvoiceItem>> getInvoiceItems(int invoiceId) async {
    final db = await database;
    final result = await db.query(
      'invoice_items',
      where: 'invoice_id = ?',
      whereArgs: [invoiceId],
    );
    return result.map((map) => InvoiceItem.fromMap(map)).toList();
  }

  Future<int> updateInvoice(Invoice invoice) async {
    final db = await database;
    return await db.update('invoices', invoice.toMap(), where: 'id = ?', whereArgs: [invoice.id]);
  }

  Future<int> deleteInvoice(int id) async {
    final db = await database;
    return await db.delete('invoices', where: 'id = ?', whereArgs: [id]);
  }

  Future<String> generateInvoiceNumber() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM invoices');
    final count = (result.first['count'] as int) + 1;
    final now = DateTime.now();
    return '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${count.toString().padLeft(4, '0')}';
  }

  // ==================== REMINDER OPERATIONS ====================

  Future<int> insertReminder(Reminder reminder) async {
    final db = await database;
    final map = reminder.toMap();
    map.remove('id');
    return await db.insert('reminders', map);
  }

  Future<List<Reminder>> getAllReminders() async {
    final db = await database;
    final result = await db.query('reminders', orderBy: 'due_date ASC');
    return result.map((map) => Reminder.fromMap(map)).toList();
  }

  Future<List<Reminder>> getPendingReminders() async {
    final db = await database;
    final result = await db.query(
      'reminders',
      where: 'is_completed = 0',
      orderBy: 'due_date ASC',
    );
    return result.map((map) => Reminder.fromMap(map)).toList();
  }

  Future<int> updateReminder(Reminder reminder) async {
    final db = await database;
    return await db.update('reminders', reminder.toMap(), where: 'id = ?', whereArgs: [reminder.id]);
  }

  Future<int> deleteReminder(int id) async {
    final db = await database;
    return await db.delete('reminders', where: 'id = ?', whereArgs: [id]);
  }

  // ==================== REPORT OPERATIONS ====================

  Future<Map<String, dynamic>> getFinancialSummary() async {
    final db = await database;

    final totalBalance = await db.rawQuery('SELECT SUM(balance) as total FROM persons');
    final totalReceipts = await db.rawQuery(
      "SELECT SUM(amount) as total FROM transactions WHERE type = 'receipt'",
    );
    final totalPayments = await db.rawQuery(
      "SELECT SUM(amount) as total FROM transactions WHERE type = 'payment'",
    );
    final totalInvoices = await db.rawQuery('SELECT COUNT(*) as count FROM invoices');
    final pendingInvoices = await db.rawQuery(
      "SELECT COUNT(*) as count FROM invoices WHERE status = 'pending'",
    );

    return {
      'totalBalance': (totalBalance.first['total'] as double?) ?? 0.0,
      'totalReceipts': (totalReceipts.first['total'] as double?) ?? 0.0,
      'totalPayments': (totalPayments.first['total'] as double?) ?? 0.0,
      'totalInvoices': (totalInvoices.first['count'] as int?) ?? 0,
      'pendingInvoices': (pendingInvoices.first['count'] as int?) ?? 0,
    };
  }

  Future<List<Map<String, dynamic>>> getMonthlyReport(int year, int month) async {
    final db = await database;
    final startDate = DateTime(year, month, 1).toIso8601String();
    final endDate = DateTime(year, month + 1, 0).toIso8601String();

    final receipts = await db.rawQuery(
      "SELECT SUM(amount) as total FROM transactions WHERE type = 'receipt' AND date >= ? AND date <= ?",
      [startDate, endDate],
    );

    final payments = await db.rawQuery(
      "SELECT SUM(amount) as total FROM transactions WHERE type = 'payment' AND date >= ? AND date <= ?",
      [startDate, endDate],
    );

    return [
      {'type': 'دریافت', 'total': (receipts.first['total'] as double?) ?? 0.0},
      {'type': 'پرداخت', 'total': (payments.first['total'] as double?) ?? 0.0},
    ];
  }

  // ==================== BACKUP OPERATIONS ====================

  Future<Map<String, dynamic>> getAllDataForBackup() async {
    final db = await database;
    return {
      'persons': await db.query('persons'),
      'transactions': await db.query('transactions'),
      'invoices': await db.query('invoices'),
      'invoice_items': await db.query('invoice_items'),
      'reminders': await db.query('reminders'),
      'backup_date': DateTime.now().toIso8601String(),
    };
  }
}
