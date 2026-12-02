import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final root = await getDatabasesPath();
    final path = p.join(root, 'crazy_photo_360.db');
    _database = await openDatabase(
      path,
      version: 5,
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );
    return _database!;
  }

  Future<void> _createDatabase(Database db, int version) async {
    await _createUsersTable(db);

    await db.execute('''
      CREATE TABLE events (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        event_type TEXT NOT NULL,
        location TEXT NOT NULL,
        date_iso TEXT NOT NULL,
        duration_seconds INTEGER NOT NULL DEFAULT 8,
        speed_preset TEXT NOT NULL DEFAULT 'Normal',
        overlay_path TEXT,
        music_path TEXT,
        cover_image_path TEXT,
        final_image_path TEXT,
        created_by INTEGER,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL,
        password_hash TEXT NOT NULL,
        role TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE events ADD COLUMN booth_mode TEXT NOT NULL DEFAULT 'Cabina 360'",
      );
      await db.execute(
        "ALTER TABLE events ADD COLUMN speed_preset TEXT NOT NULL DEFAULT 'Normal (1.0x)'",
      );
      await db.execute(
        'ALTER TABLE events ADD COLUMN boomerang_enabled INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute(
        'ALTER TABLE events ADD COLUMN motion_sensor_enabled INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute('ALTER TABLE events ADD COLUMN overlay_path TEXT');
      await db.execute('ALTER TABLE events ADD COLUMN music_path TEXT');
      await db.execute('ALTER TABLE events ADD COLUMN cover_image_path TEXT');
      await db.execute('ALTER TABLE events ADD COLUMN final_image_path TEXT');
    }
    if (oldVersion < 3) {
      await db.execute(
        "UPDATE events SET booth_mode = 'Cabina 360' WHERE booth_mode != 'Cabina 360'",
      );
    }
    if (oldVersion < 4) {
      await db.execute(
        "UPDATE events SET speed_preset = 'Normal' "
        "WHERE speed_preset NOT IN ('Normal', 'Lento')",
      );
    }
    if (oldVersion < 5) {
      final columns = await db.rawQuery('PRAGMA table_info(users)');
      if (columns.any((column) => column['name'] == 'email')) {
        await db.execute('ALTER TABLE users RENAME TO users_with_email');
        await _createUsersTable(db);
        await db.execute('''
          INSERT INTO users (
            id, first_name, last_name, password_hash, role, is_active, created_at
          )
          SELECT id, first_name, last_name, password_hash, role, is_active, created_at
          FROM users_with_email
        ''');
        await db.execute('DROP TABLE users_with_email');
      }
    }
  }
}
