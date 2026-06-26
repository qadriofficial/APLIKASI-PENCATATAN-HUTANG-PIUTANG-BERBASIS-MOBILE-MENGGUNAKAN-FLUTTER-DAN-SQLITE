import 'package:debttrack/models/debt_transaction.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  static const _dbName = 'debttrack.db';
  static const _dbVersion = 1;
  static const tableTransactions = 'transactions';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _openDatabase();
    return _database!;
  }

  Future<Database> _openDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableTransactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            jenis TEXT NOT NULL,
            nominal REAL NOT NULL,
            tanggal TEXT NOT NULL,
            keterangan TEXT NOT NULL,
            status TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertTransaction(DebtTransaction transaction) async {
    final db = await database;
    return db.insert(
      tableTransactions,
      transaction.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<DebtTransaction>> getTransactions() async {
    final db = await database;
    final rows = await db.query(
      tableTransactions,
      orderBy: 'id DESC',
    );
    return rows.map(DebtTransaction.fromMap).toList();
  }

  Future<int> updateTransaction(DebtTransaction transaction) async {
    final db = await database;
    return db.update(
      tableTransactions,
      transaction.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return db.delete(
      tableTransactions,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
