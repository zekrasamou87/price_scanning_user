import 'dart:convert';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._();
  static Database? _db;

  DatabaseHelper._();

  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, "price_survey.db");

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Cities
    await db.execute('''
    CREATE TABLE cities (
      id INTEGER PRIMARY KEY,
      name TEXT NOT NULL,
      created_at TEXT
    );
    ''');

    // Sections
    await db.execute('''
    CREATE TABLE sections (
      id INTEGER PRIMARY KEY,
      city_id INTEGER NOT NULL,
      name TEXT NOT NULL,
      created_at TEXT,
      FOREIGN KEY(city_id) REFERENCES cities(id)
    );
    ''');

    // Categories
    await db.execute('''
    CREATE TABLE categories (
      id INTEGER PRIMARY KEY,
      name TEXT NOT NULL,
      created_at TEXT
    );
    ''');

    // Types
    await db.execute('''
    CREATE TABLE types (
      id INTEGER PRIMARY KEY,
      category_id INTEGER NOT NULL,
      name TEXT NOT NULL,
      created_at TEXT,
      FOREIGN KEY(category_id) REFERENCES categories(id)
    );
    ''');

    // Products
    await db.execute('''
    CREATE TABLE products (
      id INTEGER PRIMARY KEY,
      type_id INTEGER NOT NULL,
      name TEXT NOT NULL,
      unit TEXT NOT NULL,
      created_at TEXT,
      FOREIGN KEY(type_id) REFERENCES types(id)
    );
    ''');

    // Vendors
    await db.execute(''''
    CREATE TABLE vendors (
      id INTEGER PRIMARY KEY,
      name TEXT NOT NULL,
      address TEXT,
      phone TEXT,
      created_at TEXT
    );
    ''');  

    // Price Samples
    await db.execute('''
    CREATE TABLE price_samples (
      id INTEGER PRIMARY KEY,
      city_id INTEGER NOT NULL,
      section_id INTEGER NOT NULL,
      category_id INTEGER NOT NULL,
      type_id INTEGER NOT NULL,
      sample_date TEXT NOT NULL,
      vendor1_id INTEGER,
      vendor2_id INTEGER,
      vendor3_id INTEGER,
      submitted_by INTEGER,
      status TEXT DEFAULT 'draft',
      created_at TEXT,
      FOREIGN KEY(city_id) REFERENCES cities(id),
      FOREIGN KEY(section_id) REFERENCES sections(id),
      FOREIGN KEY(category_id) REFERENCES categories(id),
      FOREIGN KEY(type_id) REFERENCES types(id),
      FOREIGN KEY(vendor1_id) REFERENCES vendors(id),
      FOREIGN KEY(vendor2_id) REFERENCES vendors(id),
      FOREIGN KEY(vendor3_id) REFERENCES vendors(id)
    );
    ''');

    // Product Prices
    await db.execute('''
    CREATE TABLE product_prices (
      id INTEGER PRIMARY KEY,
      sample_id INTEGER NOT NULL,
      product_id INTEGER NOT NULL,
      vendor_number INTEGER NOT NULL,
      price_min REAL,
      price_max REAL,
      created_at TEXT,
      FOREIGN KEY(sample_id) REFERENCES price_samples(id) ON DELETE CASCADE,
      FOREIGN KEY(product_id) REFERENCES products(id)
    );
    ''');

    // Sync Queue
    await db.execute('''
    CREATE TABLE sync_queue (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      endpoint TEXT NOT NULL,
      method TEXT NOT NULL,
      payload TEXT NOT NULL,
      created_at TEXT
    );
    ''');
  }

  // -----------------------------------------------------------------
  // INSERT / UPDATE / DELETE FUNCTIONS
  // -----------------------------------------------------------------

  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(table, data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> update(String table, Map<String, dynamic> data, String where, List<dynamic> whereArgs) async {
    final db = await database;
    return await db.update(table, data, where: where, whereArgs: whereArgs);
  }

  Future<int> delete(String table, String where, List<dynamic> whereArgs) async {
    final db = await database;
    return await db.delete(table, where: where, whereArgs: whereArgs);
  }

  Future<List<Map<String, dynamic>>> getAll(String table) async {
    final db = await database;
    return await db.query(table);
  }

  Future<Map<String, dynamic>?> getById(String table, int id) async {
    final db = await database;
    final res = await db.query(table, where: 'id = ?', whereArgs: [id]);
    return res.isNotEmpty ? res.first : null;
  }

  // -----------------------------------------------------------------
  // Price Sample: Insert with product_prices
  // -----------------------------------------------------------------

  Future<void> insertFullPriceSample({
    required Map<String, dynamic> sample,
    required List<Map<String, dynamic>> prices,
  }) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.insert("price_samples", sample, conflictAlgorithm: ConflictAlgorithm.replace);

      for (var price in prices) {
        await txn.insert("product_prices", price, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  // -----------------------------------------------------------------
  // SYNC QUEUE (Offline Support)
  // -----------------------------------------------------------------

  Future<int> addToSyncQueue({
    required String endpoint,
    required String method,
    required Map<String, dynamic> payload,
  }) async {
    final db = await database;

    return await db.insert("sync_queue", {
      "endpoint": endpoint,
      "method": method,
      "payload": jsonEncode(payload),
      "created_at": DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getSyncQueue() async {
    final db = await database;
    return await db.query("sync_queue", orderBy: "id ASC");
  }

  Future<void> removeFromSyncQueue(int id) async {
    final db = await database;
    await db.delete("sync_queue", where: "id = ?", whereArgs: [id]);
  }
}
