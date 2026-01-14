import 'package:medicine_app/model/medicine_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  /// Get database
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  /// Create DB
  Future<Database> _initDB() async {
    return await openDatabase(
      join(await getDatabasesPath(), 'medicine.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE Medicine(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            medicineName TEXT,
            dose TEXT,
            hour INTEGER,
            minute INTEGER,
            repeatDays TEXT,
            createdAt TEXT
          )
        ''');
      },
    );
  }

  /// Insert
  Future<int> insertData(MedicineModel medicine) async {
    final db = await database;
    return await db.insert(
      "Medicine",
      {
        ...medicine.toMap(),
        'repeatDays': medicine.repeatDays.join(','),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Fetch
  Future<List<MedicineModel>> getMedicineData() async {
    final db = await database;
    final List<Map<String, dynamic>> data =
        await db.query("Medicine", orderBy: 'createdAt DESC');

    return data.map((e) {
      return MedicineModel.fromMap({
        ...e,
        'repeatDays': (e['repeatDays'] as String).split(','),
      });
    }).toList();
  }

  /// Update
  Future<int> updateMedicine(MedicineModel medicine) async {
    final db = await database;
    return await db.update(
      "Medicine",
      {
        ...medicine.toMap(),
        'repeatDays': medicine.repeatDays.join(','),
      },
      where: "id = ?",
      whereArgs: [medicine.id],
    );
  }

  /// Delete
  Future<int> deleteMedicine(int id) async {
    final db = await database;
    return await db.delete(
      "Medicine",
      where: "id = ?",
      whereArgs: [id],
    );
  }
}
