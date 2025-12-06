import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), 'jobs_app.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE users(id INTEGER PRIMARY KEY AUTOINCREMENT, username TEXT, password TEXT)',
        );
        await db.execute(
          'CREATE TABLE favorites(id INTEGER PRIMARY KEY AUTOINCREMENT, userId INTEGER, title TEXT, company TEXT, url TEXT, location TEXT)',
        );
      },
    );
  }

  Future<int> registerUser(String user, String pass) async {
    final dbClient = await db;
    return await dbClient.insert('users', {'username': user, 'password': pass});
  }

  Future<Map<String, dynamic>?> loginUser(String user, String pass) async {
    final dbClient = await db;
    List<Map<String, dynamic>> res = await dbClient.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [user, pass],
    );
    if (res.isNotEmpty) return res.first;
    return null;
  }

  Future<int> addFavorite(int userId, String title, String company, String url, String location) async {
    final dbClient = await db;
    return await dbClient.insert('favorites', {
      'userId': userId,
      'title': title,
      'company': company,
      'url': url,
      'location': location
    });
  }

  Future<List<Map<String, dynamic>>> getFavorites(int userId) async {
    final dbClient = await db;
    return await dbClient.query('favorites', where: 'userId = ?', whereArgs: [userId]);
  }
}