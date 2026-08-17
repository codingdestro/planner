import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

abstract final class AppDatabase {
  static const int schemaVersion = 1;
  static const String tasksTable = 'tasks';
  static const String logEntriesTable = 'log_entries';

  static Future<Database> open({DatabaseFactory? factory, String? path}) async {
    final effectiveFactory = factory ?? databaseFactory;
    final dbPath = path ?? p.join(await effectiveFactory.getDatabasesPath(), 'planner.db');

    return effectiveFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await _createSchema(db);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          for (var v = oldVersion + 1; v <= newVersion; v++) {
            await _migrate(db, v);
          }
        },
      ),
    );
  }

  static Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE $tasksTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        notes TEXT NOT NULL DEFAULT '',
        due_date INTEGER,
        is_completed INTEGER NOT NULL DEFAULT 0,
        completed_at INTEGER,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $logEntriesTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        task_id INTEGER,
        title TEXT NOT NULL,
        completed_at INTEGER NOT NULL,
        duration_minutes INTEGER,
        notes TEXT,
        FOREIGN KEY (task_id) REFERENCES $tasksTable (id) ON DELETE SET NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_tasks_due_date ON $tasksTable (due_date)',
    );
    await db.execute(
      'CREATE INDEX idx_log_entries_completed_at ON $logEntriesTable (completed_at)',
    );
  }

  static Future<void> _migrate(Database db, int version) async {
    // Future migrations are handled here, one version at a time.
  }
}
