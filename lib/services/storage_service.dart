import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/saved_location.dart';

class StorageService {
  static const String _dbName = 'mock_gps.db';
  static const int _dbVersion = 1;
  static const String _tableName = 'locations';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            address TEXT,
            icon TEXT,
            favorite INTEGER NOT NULL,
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertLocation(SavedLocation location) async {
    final db = await database;
    return await db.insert(_tableName, location.toMap());
  }

  Future<List<SavedLocation>> getLocations() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      orderBy: 'favorite DESC, updatedAt DESC',
    );
    return List.generate(maps.length, (i) => SavedLocation.fromMap(maps[i]));
  }

  Future<int> updateLocation(SavedLocation location) async {
    final db = await database;
    return await db.update(
      _tableName,
      location.toMap(),
      where: 'id = ?',
      whereArgs: [location.id],
    );
  }

  Future<int> deleteLocation(int id) async {
    final db = await database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
