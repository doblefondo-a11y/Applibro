import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/book.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'applibros.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE books(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        author TEXT,
        genre TEXT,
        readDate TEXT
      )
    ''');
  }

  Future<int> insertBook(Book b) async {
    final database = await db;
    return await database.insert('books', b.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Book>> getAllBooks({String? query, DateTime? from, DateTime? to, String? genre, String? author}) async {
    final database = await db;
    List<String> whereParts = [];
    List<dynamic> args = [];

    if (query != null && query.trim().isNotEmpty) {
      whereParts.add('(title LIKE ? OR author LIKE ?)');
      args.add('%$query%');
      args.add('%$query%');
    }
    if (genre != null && genre.isNotEmpty) {
      whereParts.add('genre = ?');
      args.add(genre);
    }
    if (author != null && author.isNotEmpty) {
      whereParts.add('author = ?');
      args.add(author);
    }
    if (from != null) {
      whereParts.add("date(readDate) >= date(?)");
      args.add(from.toIso8601String());
    }
    if (to != null) {
      whereParts.add("date(readDate) <= date(?)");
      args.add(to.toIso8601String());
    }

    final where = whereParts.isNotEmpty ? whereParts.join(' AND ') : null;
    final maps = await database.query('books', where: where, whereArgs: args, orderBy: 'readDate DESC');
    return maps.map((m) => Book.fromMap(m)).toList();
  }

  Future<int> deleteAll() async {
    final database = await db;
    return await database.delete('books');
  }
}
