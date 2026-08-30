import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/person.dart';

class PersonProvider with ChangeNotifier {
  List<Person> _persons = [];
  bool _isLoading = false;
  String _searchQuery = '';

  List<Person> get persons => _persons;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  List<Person> get filteredPersons {
    if (_searchQuery.isEmpty) return _persons;
    return _persons.where((p) =>
      p.name.contains(_searchQuery) ||
      (p.phone?.contains(_searchQuery) ?? false) ||
      (p.address?.contains(_searchQuery) ?? false)
    ).toList();
  }

  int get totalDebtors => _persons.where((p) => p.balance < 0).length;
  int get totalCreditors => _persons.where((p) => p.balance > 0).length;

  double get totalDebt => _persons
      .where((p) => p.balance < 0)
      .fold(0.0, (sum, p) => sum + p.balance.abs());

  double get totalCredit => _persons
      .where((p) => p.balance > 0)
      .fold(0.0, (sum, p) => sum + p.balance);

  Future<void> loadPersons() async {
    _isLoading = true;
    notifyListeners();

    try {
      _persons = await DatabaseHelper.instance.getAllPersons();
    } catch (e) {
      debugPrint('Error loading persons: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addPerson(Person person) async {
    try {
      final id = await DatabaseHelper.instance.insertPerson(person);
      _persons.add(person.copyWith(id: id));
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding person: $e');
    }
  }

  Future<void> updatePerson(Person person) async {
    try {
      await DatabaseHelper.instance.updatePerson(person);
      final index = _persons.indexWhere((p) => p.id == person.id);
      if (index != -1) {
        _persons[index] = person;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating person: $e');
    }
  }

  Future<void> deletePerson(int id) async {
    try {
      await DatabaseHelper.instance.deletePerson(id);
      _persons.removeWhere((p) => p.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting person: $e');
    }
  }

  Future<Person?> getPerson(int id) async {
    return await DatabaseHelper.instance.getPerson(id);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }
}
