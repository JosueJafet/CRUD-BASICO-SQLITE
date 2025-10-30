import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/note.dart';

class NotesDb {
  NotesDb._();
  static final NotesDb db = NotesDb._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'demo_crud.db');

    _db = await openDatabase(
      path,
      version: 2, // 🔹 Aumentamos la versión por los nuevos campos
      onCreate: (db, v) async {
        await db.execute('''
          CREATE TABLE notes(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            text TEXT NOT NULL,
            fecha TEXT NOT NULL,
            categoria TEXT NOT NULL
          );
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // 🔹 Migración para agregar nuevas columnas si la BD ya existía
        if (oldVersion == 1) {
          await db.execute('ALTER TABLE notes ADD COLUMN fecha TEXT;');
          await db.execute('ALTER TABLE notes ADD COLUMN categoria TEXT;');
        }
      },
    );

    return _db!;
  }

  static get instance => null;

  // CREATE
  Future<int> create(Note n) async {
    final db = await database;
    return db.insert('notes', n.toMap()..remove('id'));
  }

  // UPDATE
  Future<int> update(Note n) async {
    final db = await database;
    return db.update(
      'notes',
      {
        'text': n.text,
        'fecha': n.fecha,
        'categoria': n.categoria,
      },
      where: 'id = ?',
      whereArgs: [n.id],
    );
  }

  // DELETE
  Future<int> delete(int id) async {
    final db = await database;
    return db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // READ - Listar todas las notas
  Future<List<Note>> readAll() async {
    final db = await database;
    final res = await db.query('notes', orderBy: 'id DESC');
    return res.map((e) => Note.fromMap(e)).toList();
  }
}

