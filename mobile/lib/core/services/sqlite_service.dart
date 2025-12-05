import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../core/config/app_config.dart';

class SqliteService {
  static final SqliteService _instance = SqliteService._internal();
  factory SqliteService() => _instance;
  SqliteService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<void> initialize() async {
    await database;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'lab_inventory.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Sync queue table
    await db.execute('''
      CREATE TABLE sync_queue (
        id TEXT PRIMARY KEY,
        table_name TEXT NOT NULL,
        operation TEXT NOT NULL,
        record_id TEXT NOT NULL,
        data TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        retry_count INTEGER DEFAULT 0,
        error_message TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    // Offline cache tables
    await db.execute('''
      CREATE TABLE cached_assets (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL,
        synced_at INTEGER,
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cached_transactions (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL,
        synced_at INTEGER,
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cached_borrow_requests (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL,
        synced_at INTEGER,
        created_at INTEGER NOT NULL
      )
    ''');

    // Indexes
    await db.execute('CREATE INDEX idx_sync_queue_status ON sync_queue(status)');
    await db.execute('CREATE INDEX idx_sync_queue_table ON sync_queue(table_name)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database migrations
  }

  // Sync queue methods
  Future<void> addToSyncQueue({
    required String tableName,
    required String operation,
    required String recordId,
    required Map<String, dynamic> data,
  }) async {
    final db = await database;
    await db.insert('sync_queue', {
      'id': recordId,
      'table_name': tableName,
      'operation': operation,
      'record_id': recordId,
      'data': jsonEncode(data), // Proper JSON serialization
      'status': 'pending',
      'retry_count': 0,
      'created_at': DateTime.now().millisecondsSinceEpoch,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<Map<String, dynamic>>> getPendingSyncItems() async {
    final db = await database;
    return await db.query(
      'sync_queue',
      where: 'status = ?',
      whereArgs: ['pending'],
      orderBy: 'created_at ASC',
    );
  }

  Future<void> updateSyncQueueStatus({
    required String id,
    required String status,
    String? errorMessage,
    int? retryCount,
  }) async {
    final db = await database;
    final updateData = <String, dynamic>{
      'status': status,
      'error_message': errorMessage,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    };
    
    if (retryCount != null) {
      updateData['retry_count'] = retryCount;
    }
    
    await db.update(
      'sync_queue',
      updateData,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Cache methods
  Future<void> cacheAsset(String id, Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(
      'cached_assets',
      {
        'id': id,
        'data': jsonEncode(data), // Proper JSON serialization
        'synced_at': DateTime.now().millisecondsSinceEpoch,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getCachedAsset(String id) async {
    final db = await database;
    final result = await db.query(
      'cached_assets',
      where: 'id = ?',
      whereArgs: [id],
    );
    
    if (result.isEmpty) return null;
    
    // Parse the JSON string back to Map
    try {
      final dataString = result.first['data'] as String;
      return jsonDecode(dataString) as Map<String, dynamic>;
    } catch (e) {
      // If JSON parsing fails, return null
      return null;
    }
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}

