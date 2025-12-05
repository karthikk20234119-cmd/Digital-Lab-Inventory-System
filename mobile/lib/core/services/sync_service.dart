
import 'dart:async';
import 'dart:convert';
import '../config/app_config.dart';
import 'sqlite_service.dart';
import 'supabase_service.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  Timer? _syncTimer;
  bool _isSyncing = false;

  Future<void> startAutoSync() async {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(
      AppConfig.syncInterval,
      (_) => syncPendingItems(),
    );
  }

  Future<void> stopAutoSync() async {
    _syncTimer?.cancel();
    _syncTimer = null;
  }

  Future<void> syncPendingItems() async {
    if (_isSyncing) return;
    
    _isSyncing = true;
    try {
      final pendingItems = await SqliteService().getPendingSyncItems();
      
      for (final item in pendingItems) {
        await _syncItem(item);
      }
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _syncItem(Map<String, dynamic> item) async {
    try {
      final tableName = item['table_name'] as String;
      final operation = item['operation'] as String;
      final recordId = item['record_id'] as String;
      final dataString = item['data'] as String;
      
      // Parse JSON data string back to Map
      Map<String, dynamic> dataMap;
      try {
        dataMap = jsonDecode(dataString) as Map<String, dynamic>;
      } catch (e) {
        throw Exception('Failed to parse sync data: $e');
      }
      
      final supabase = SupabaseService().client;
      
      switch (operation) {
        case 'INSERT':
          await supabase.from(tableName).insert(dataMap);
          break;
        case 'UPDATE':
          await supabase.from(tableName).update(dataMap).eq('id', recordId);
          break;
        case 'DELETE':
          await supabase.from(tableName).delete().eq('id', recordId);
          break;
      }
      
      // Mark as synced
      await SqliteService().updateSyncQueueStatus(
        id: item['id'] as String,
        status: 'synced',
      );
    } catch (e) {
      // Mark as failed and increment retry count
      final retryCount = (item['retry_count'] as int) + 1;
      
      if (retryCount < AppConfig.maxRetryAttempts) {
        await SqliteService().updateSyncQueueStatus(
          id: item['id'] as String,
          status: 'pending',
          errorMessage: e.toString(),
          retryCount: retryCount,
        );
      } else {
        await SqliteService().updateSyncQueueStatus(
          id: item['id'] as String,
          status: 'failed',
          errorMessage: e.toString(),
          retryCount: retryCount,
        );
      }
    }
  }

  Future<void> syncNow() async {
    await syncPendingItems();
  }
}

