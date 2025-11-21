import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';

abstract class UserDataLocalDataSource {
  Future<int> insertUserData(UserModel user);
  Future<UserModel?> getUserData(int id);
  Future<List<UserModel>> getAllUserData();
}

class UserDataLocalDataSourceImpl implements UserDataLocalDataSource {
  static Database? _database;
  static const String _dbName = 'wellness_companion_db.db';
  static const String _tableName = 'user_data';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        dateOfBirth TEXT NOT NULL,
        gender TEXT NOT NULL,
        height REAL NOT NULL,
        weight REAL NOT NULL,
        primaryRole TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  @override
  Future<int> insertUserData(UserModel user) async {
    try {
      final db = await database;
      return await db.insert(_tableName, user.toDatabase());
    } catch (e) {
      throw Exception('Failed to insert user data: $e');
    }
  }

  @override
  Future<UserModel?> getUserData(int id) async {
    try {
      final db = await database;
      final results = await db.query(
        _tableName,
        where: 'id = ?',
        whereArgs: [id],
      );

      if (results.isEmpty) return null;
      return UserModel.fromDatabase(results.first);
    } catch (e) {
      throw Exception('Failed to get user data: $e');
    }
  }

  @override
  Future<List<UserModel>> getAllUserData() async {
    try {
      final db = await database;
      final results = await db.query(_tableName, orderBy: 'createdAt DESC');
      return results.map((data) => UserModel.fromDatabase(data)).toList();
    } catch (e) {
      throw Exception('Failed to get all user data: $e');
    }
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}