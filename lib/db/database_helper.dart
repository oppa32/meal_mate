import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:path/path.dart';
import '../models/food_item.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('mealmate_v1.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    String path;
    if (kIsWeb) {
      path = filePath;
    } else {
      final dbPath = await getDatabasesPath();
      path = join(dbPath, filePath);
    }

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // 0 = Stored, 1 = Consumed, 2 = Wasted
    await db.execute('''
    CREATE TABLE food_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      category TEXT NOT NULL,
      expiryDate TEXT NOT NULL,
      quantity TEXT NOT NULL,
      status INTEGER DEFAULT 0
    )
    ''');
  }

  // --- CRUD OPERATIONS ---

  Future<int> insertFood(FoodItem item) async {
    final db = await instance.database;
    return await db.insert('food_items', item.toMap());
  }

  // Get Active Items (Status 0)
  Future<List<FoodItem>> getActiveFoodItems() async {
    final db = await instance.database;
    final result = await db.query(
      'food_items',
      where: 'status = ?',
      whereArgs: [0],
      orderBy: 'expiryDate ASC',
    );
    return result.map((json) => FoodItem.fromMap(json)).toList();
  }

  // --- NEW FUNCTION: Get History Items (Status != 0) ---
  Future<List<FoodItem>> getHistoryItems() async {
    final db = await instance.database;
    final result = await db.query(
      'food_items',
      where: 'status != ?',
      whereArgs: [0], // Fetch everything that is NOT stored
      orderBy: 'expiryDate DESC', // Show newest history first
    );
    return result.map((json) => FoodItem.fromMap(json)).toList();
  }

  Future<int> updateFood(FoodItem item) async {
    final db = await instance.database;
    return await db.update(
      'food_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteFood(int id) async {
    final db = await instance.database;
    return await db.delete('food_items', where: 'id = ?', whereArgs: [id]);
  }
}
