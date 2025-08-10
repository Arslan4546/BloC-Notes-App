import 'package:notes/features/note.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class NotesRepository {
  static const String dbName = 'notes_app.db';
  static NotesRepository? _instance;
  Database? _database;

  NotesRepository._();

  factory NotesRepository() {
    return _instance ??= NotesRepository._();
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, dbName);

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute(Note.createTable);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE ${Note.tableName} ADD COLUMN ${Note.colColor} INTEGER',
          );
          // Set default color for existing notes
          await db.update(Note.tableName, {
            Note.colColor: 0xFFFFFFFF,
          }, where: '${Note.colColor} IS NULL');
        }
      },
    );
  }

  Future<List<Note>> getNotes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      Note.tableName,
      orderBy: '${Note.colDateTime} DESC',
    );

    return List.generate(maps.length, (i) => Note.fromMap(maps[i]));
  }

  Future<Note> insertNote(Note note) async {
    final db = await database;
    final id = await db.insert(Note.tableName, note.toMap());
    return note.copyWith(id: id);
  }

  Future<bool> updateNote(Note note) async {
    final db = await database;
    final rowsAffected = await db.update(
      Note.tableName,
      note.toMap(),
      where: '${Note.colId} = ?',
      whereArgs: [note.id],
    );
    return rowsAffected > 0;
  }

  Future<bool> deleteNote(int id) async {
    final db = await database;
    final rowsAffected = await db.delete(
      Note.tableName,
      where: '${Note.colId} = ?',
      whereArgs: [id],
    );
    return rowsAffected > 0;
  }

  Future<List<Note>> searchNotes(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      Note.tableName,
      where: '${Note.colTitle} LIKE ? OR ${Note.colSubtitle} LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: '${Note.colDateTime} DESC',
    );

    return List.generate(maps.length, (i) => Note.fromMap(maps[i]));
  }
}
