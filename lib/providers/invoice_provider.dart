import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/invoice.dart';

class InvoiceProvider with ChangeNotifier {
  List<Invoice> _invoices = [];
  bool _isLoading = false;

  List<Invoice> get invoices => _invoices;
  bool get isLoading => _isLoading;

  int get pendingCount => _invoices.where((i) => i.status == 'pending').length;
  int get paidCount => _invoices.where((i) => i.status == 'paid').length;

  Future<void> loadInvoices() async {
    _isLoading = true;
    notifyListeners();

    try {
      _invoices = await DatabaseHelper.instance.getAllInvoices();
    } catch (e) {
      debugPrint('Error loading invoices: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadInvoicesByPerson(int personId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _invoices = await DatabaseHelper.instance.getInvoicesByPerson(personId);
    } catch (e) {
      debugPrint('Error loading invoices: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<int> addInvoice(Invoice invoice, List<InvoiceItem> items) async {
    try {
      final id = await DatabaseHelper.instance.insertInvoice(invoice, items);
      _invoices.insert(0, invoice.copyWith(id: id));
      notifyListeners();
      return id;
    } catch (e) {
      debugPrint('Error adding invoice: $e');
      return -1;
    }
  }

  Future<void> updateInvoice(Invoice invoice) async {
    try {
      await DatabaseHelper.instance.updateInvoice(invoice);
      final index = _invoices.indexWhere((i) => i.id == invoice.id);
      if (index != -1) {
        _invoices[index] = invoice;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating invoice: $e');
    }
  }

  Future<void> deleteInvoice(int id) async {
    try {
      await DatabaseHelper.instance.deleteInvoice(id);
      _invoices.removeWhere((i) => i.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting invoice: $e');
    }
  }

  Future<String> generateInvoiceNumber() async {
    return await DatabaseHelper.instance.generateInvoiceNumber();
  }

  Future<List<InvoiceItem>> getInvoiceItems(int invoiceId) async {
    return await DatabaseHelper.instance.getInvoiceItems(invoiceId);
  }
}
