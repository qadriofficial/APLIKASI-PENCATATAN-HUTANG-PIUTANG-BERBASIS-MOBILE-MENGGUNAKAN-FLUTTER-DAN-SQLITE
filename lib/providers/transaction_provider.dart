import 'package:debttrack/db/app_database.dart';
import 'package:debttrack/models/debt_transaction.dart';
import 'package:flutter/foundation.dart';

class TransactionProvider extends ChangeNotifier {
  final AppDatabase _database = AppDatabase.instance;

  final List<DebtTransaction> _transactions = [];
  String _searchQuery = '';
  String _filter = 'Semua';
  bool _isLoading = false;

  List<DebtTransaction> get transactions => List.unmodifiable(_filteredTransactions);
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get filter => _filter;

  List<DebtTransaction> get _filteredTransactions {
    Iterable<DebtTransaction> items = _transactions;
    if (_filter != 'Semua') {
      items = items.where((e) => e.jenis == _filter);
    }
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      items = items.where((e) =>
          e.nama.toLowerCase().contains(query) ||
          e.keterangan.toLowerCase().contains(query) ||
          e.tanggal.toLowerCase().contains(query) ||
          e.nominal.toStringAsFixed(0).contains(query));
    }
    return items.toList();
  }

  double get totalHutang => _transactions
      .where((e) => e.jenis == 'Hutang')
      .fold(0, (sum, item) => sum + item.nominal);

  double get totalPiutang => _transactions
      .where((e) => e.jenis == 'Piutang')
      .fold(0, (sum, item) => sum + item.nominal);

  double get totalLunas => _transactions
      .where((e) => e.status == 'Sudah Lunas')
      .fold(0, (sum, item) => sum + item.nominal);

  int get totalTransaksi => _transactions.length;

  List<DebtTransaction> get recentTransactions {
    final items = List<DebtTransaction>.from(_transactions);
    items.sort((a, b) => _compareDateString(b.tanggal, a.tanggal));
    return items.take(5).toList();
  }

  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();
    _transactions
      ..clear()
      ..addAll(await _database.getTransactions());
    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }

  Future<void> addTransaction(DebtTransaction transaction) async {
    await _database.insertTransaction(transaction);
    await loadTransactions();
  }

  Future<void> updateTransaction(DebtTransaction transaction) async {
    await _database.updateTransaction(transaction);
    await loadTransactions();
  }

  Future<void> deleteTransaction(int id) async {
    await _database.deleteTransaction(id);
    await loadTransactions();
  }

  Future<void> toggleStatus(DebtTransaction transaction) async {
    final updated = transaction.copyWith(
      status: transaction.status == 'Sudah Lunas' ? 'Belum Lunas' : 'Sudah Lunas',
    );
    await updateTransaction(updated);
  }

  DebtTransaction? byId(int id) {
    for (final transaction in _transactions) {
      if (transaction.id == id) return transaction;
    }
    return null;
  }

  int _compareDateString(String left, String right) {
    DateTime? parse(String value) {
      final parts = value.split('-');
      if (parts.length != 3) return null;
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (day == null || month == null || year == null) return null;
      return DateTime(year, month, day);
    }

    final a = parse(left) ?? DateTime.fromMillisecondsSinceEpoch(0);
    final b = parse(right) ?? DateTime.fromMillisecondsSinceEpoch(0);
    return a.compareTo(b);
  }

  String formatNominal(double value) {
    final rounded = value.round();
    final buffer = StringBuffer();
    final digits = rounded.toString().split('').reversed.toList();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return buffer.toString().split('').reversed.join();
  }

  String generateSampleDate() {
    final now = DateTime.now();
    final day = now.day.toString().padLeft(2, '0');
    final month = now.month.toString().padLeft(2, '0');
    return '$day-$month-${now.year}';
  }
}
