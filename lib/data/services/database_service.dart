import 'package:path/path.dart' as p;
import 'package:remoteward_feedback/data/models/feedback_entry.dart';
import 'package:remoteward_feedback/data/models/media_attachment.dart';
import 'package:sqflite/sqflite.dart';

/// Dedicated SQLite database service layer managing normalized
/// `feedback_entries` and `feedback_media` tables.
class DatabaseService {
  static const String _dbName = 'remoteward_feedback.db';
  static const int _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);

    return openDatabase(
      fullPath,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE feedback_entries (
            id TEXT PRIMARY KEY,
            device_owner_uid TEXT NOT NULL,
            device_owner_name TEXT NOT NULL,
            device_owner_email TEXT NOT NULL,
            reporter_name TEXT NOT NULL,
            reporter_email TEXT NOT NULL,
            reporter_contact TEXT NOT NULL,
            bug_title TEXT NOT NULL,
            bug_category TEXT NOT NULL,
            bug_severity TEXT NOT NULL,
            bug_description TEXT NOT NULL,
            device_manufacturer TEXT NOT NULL,
            device_model TEXT NOT NULL,
            os_version TEXT NOT NULL,
            app_version TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE feedback_media (
            id TEXT PRIMARY KEY,
            feedback_id TEXT NOT NULL,
            file_name TEXT NOT NULL,
            media_type TEXT NOT NULL,
            local_path TEXT NOT NULL,
            mediastore_uri TEXT,
            size_bytes INTEGER NOT NULL,
            created_at TEXT NOT NULL,
            FOREIGN KEY (feedback_id) REFERENCES feedback_entries(id) ON DELETE CASCADE
          )
        ''');

        await db.execute(
          'CREATE INDEX idx_feedback_created_at ON feedback_entries(created_at DESC)',
        );
        await db.execute(
          'CREATE INDEX idx_feedback_owner ON feedback_entries(device_owner_uid)',
        );
        await db.execute(
          'CREATE INDEX idx_media_feedback_id ON feedback_media(feedback_id)',
        );
      },
    );
  }

  /// Inserts a feedback entry and all attached media atomically in a transaction.
  Future<void> insertFeedback(FeedbackEntry entry) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert(
        'feedback_entries',
        entry.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      for (final media in entry.media) {
        await txn.insert(
          'feedback_media',
          media.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  /// Fetches all feedback entries (optionally scoped to a device owner UID),
  /// ordered newest-first, with hydrated media attachments.
  Future<List<FeedbackEntry>> getAllFeedback({String? ownerUid}) async {
    final db = await database;
    final entryRows = await db.query(
      'feedback_entries',
      where: ownerUid != null ? 'device_owner_uid = ?' : null,
      whereArgs: ownerUid != null ? [ownerUid] : null,
      orderBy: 'created_at DESC',
    );

    if (entryRows.isEmpty) return [];

    final mediaRows = await db.query(
      'feedback_media',
      orderBy: 'created_at ASC',
    );

    final mediaByFeedbackId = <String, List<MediaAttachment>>{};
    for (final row in mediaRows) {
      final media = MediaAttachment.fromMap(row);
      mediaByFeedbackId.putIfAbsent(media.feedbackId, () => []).add(media);
    }

    return entryRows.map((row) {
      final id = row['id'] as String;
      return FeedbackEntry.fromMap(
        row,
        media: mediaByFeedbackId[id] ?? const [],
      );
    }).toList();
  }

  Future<int> getFeedbackCount({String? ownerUid}) async {
    final db = await database;
    final result = await db.rawQuery(
      ownerUid != null
          ? 'SELECT COUNT(*) as cnt FROM feedback_entries WHERE device_owner_uid = ?'
          : 'SELECT COUNT(*) as cnt FROM feedback_entries',
      ownerUid != null ? [ownerUid] : null,
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> deleteFeedback(String id) async {
    final db = await database;
    await db.delete('feedback_entries', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
