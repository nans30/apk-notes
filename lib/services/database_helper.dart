import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/category_model.dart';
import '../models/note_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  static DatabaseHelper get instance => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'notes_database.db');
    return await openDatabase(
      path,
      version: 6, // Naikkan versi database ke 6
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute(
        '''
      CREATE TABLE categories(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    await _createNotesTable(db);
    await _seedDefaultCategories(db); // <-- seeding default categories
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 4) {
      // Migrasi dari penggunaan 'color' ke 'backgroundImagePath'
      var tableInfo = await db.rawQuery('PRAGMA table_info(notes)');
      var hasColorColumn = tableInfo.any((col) => col['name'] == 'color');
      var hasBgPathColumn = tableInfo.any((col) => col['name'] == 'backgroundImagePath');

      if (hasColorColumn && !hasBgPathColumn) {
        // Jika ada kolom 'color' tapi tidak ada 'backgroundImagePath', ganti namanya.
        await db.execute('ALTER TABLE notes RENAME COLUMN color TO backgroundImagePath');
      } else if (!hasColorColumn && !hasBgPathColumn) {
        // Jika tidak ada keduanya, tambahkan kolom baru (kasus upgrade dari v2).
        await db.execute('ALTER TABLE notes ADD COLUMN backgroundImagePath TEXT');
      }
    }
    if (oldVersion < 5) {
      await db.execute('ALTER TABLE notes ADD COLUMN is_archived INTEGER NOT NULL DEFAULT 0');
    }
    if (oldVersion < 6) {
      await db.execute('ALTER TABLE notes ADD COLUMN is_locked INTEGER NOT NULL DEFAULT 0');
    }
  }

  Future<void> _createNotesTable(Database db) async {
    await db.execute(
        '''
      CREATE TABLE notes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        categoryId INTEGER NOT NULL,
        imagePath TEXT,
        audioPath TEXT,
        createdAt TEXT NOT NULL,
        backgroundImagePath TEXT, // Ganti 'color' menjadi 'backgroundImagePath'
        is_archived INTEGER NOT NULL DEFAULT 0,
        is_locked INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _seedDefaultCategories(Database db) async {
    final defaultCategories = [
      'Interesting Idea',
      'Buying Something',
      'Goals',
      'Guidance',
      'Routine Tasks',
    ];

    for (var name in defaultCategories) {
      await db.insert('categories', {'name': name});
    }
  }

  // ... (Sisa kode tetap sama)

  // Category CRUD
  Future<int> insertCategory(Category category) async {
    Database db = await database;
    return await db.insert('categories', category.toMap());
  }

  Future<List<Category>> getCategories() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('categories');

    if (maps.isEmpty) {
      await _seedDefaultCategories(db); // ← tambahkan ini
      final reseeded = await db.query('categories'); // fetch ulang
      return List.generate(reseeded.length, (i) {
        return Category.fromMap(reseeded[i]);
      });
    }

    return List.generate(maps.length, (i) {
      return Category.fromMap(maps[i]);
    });
  }

  Future<Category?> getCategoryByName(String name) async {
    final db = await database;
    final result = await db.query(
      'categories',
      where: 'name = ?',
      whereArgs: [name],
      limit: 1,
    );
    if (result.isNotEmpty) {
      return Category.fromMap(result.first);
    }
    return null;
  }

  Future<int> updateCategory(Category category) async {
    Database db = await database;
    return await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> deleteCategory(int id) async {
    Database db = await database;
    return await db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Note CRUD
  Future<int> insertNote(Note note) async {
    Database db = await database;
    return await db.insert('notes', note.toMap());
  }

  Future<List<Note>> getNotes() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'notes',
      where: 'is_archived = 0',
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) {
      return Note.fromMap(maps[i]);
    });
  }

  Future<List<Note>> getArchivedNotes() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'notes',
      where: 'is_archived = 1',
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) {
      return Note.fromMap(maps[i]);
    });
  }

  Future<int> updateNote(Note note) async {
    Database db = await database;
    return await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNote(int id) async {
    Database db = await database;
    return await db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> toggleArchiveStatus(int id, bool isArchived) async {
    Database db = await database;
    return await db.update(
      'notes',
      {'is_archived': isArchived ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
