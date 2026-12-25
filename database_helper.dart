
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'pantryplan.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE pantry_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            quantity INTEGER NOT NULL,
            expiry TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE meals (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            date TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE groceries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            bought INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
  }

  // Pantry: add, read, update, delete

  Future<int> addPantryItem(Map<String, dynamic> item) async {
    final db = await database;
    return db.insert('pantry_items', item);
  }

  Future<List<Map<String, dynamic>>> getPantryItems() async {
    final db = await database;
    return db.query('pantry_items', orderBy: 'id DESC');
  }

  Future<int> updatePantryItem(
    int id,
    Map<String, dynamic> item,
  ) async {
    final db = await database;
    return db.update(
      'pantry_items',
      item,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deletePantryItem(int id) async {
    final db = await database;
    return db.delete(
      'pantry_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Meals: add, read, update, delete

  Future<int> addMeal(Map<String, dynamic> meal) async {
    final db = await database;
    return db.insert('meals', meal);
  }

  Future<List<Map<String, dynamic>>> getMeals() async {
    final db = await database;
    return db.query('meals', orderBy: 'date ASC');
  }

  Future<int> updateMeal(
    int id,
    Map<String, dynamic> meal,
  ) async {
    final db = await database;
    return db.update(
      'meals',
      meal,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteMeal(int id) async {
    final db = await database;
    return db.delete(
      'meals',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Groceries: add, read, update, delete

  Future<int> addGrocery(Map<String, dynamic> grocery) async {
    final db = await database;
    return db.insert('groceries', grocery);
  }

  Future<List<Map<String, dynamic>>> getGroceries() async {
    final db = await database;
    return db.query('groceries', orderBy: 'id DESC');
  }

  Future<int> updateGrocery(
    int id,
    Map<String, dynamic> grocery,
  ) async {
    final db = await database;
    return db.update(
      'groceries',
      grocery,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteGrocery(int id) async {
    final db = await database;
    return db.delete(
      'groceries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
