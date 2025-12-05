import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/services/sqlite_service.dart';
import '../models/asset_model.dart';

class AssetRepository {
  final SupabaseService _supabaseService = SupabaseService();
  final SqliteService _sqliteService = SqliteService();

  Future<List<AssetModel>> getAssets({
    String? departmentId,
    String? categoryId,
    AssetStatus? status,
    AssetType? type,
    String? searchQuery,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      // Build query with filters first, then order and range
      var queryBuilder = _supabaseService.client
          .from('assets')
          .select();

      // Apply filters (must be before order/range)
      if (departmentId != null) {
        queryBuilder = queryBuilder.eq('department_id', departmentId);
      }

      if (categoryId != null) {
        queryBuilder = queryBuilder.eq('category_id', categoryId);
      }

      if (status != null) {
        queryBuilder = queryBuilder.eq('status', status.toString());
      }

      if (type != null) {
        queryBuilder = queryBuilder.eq('type', type.toString());
      }

      if (searchQuery != null && searchQuery.isNotEmpty) {
        queryBuilder = queryBuilder.or(
          'name.ilike.%$searchQuery%,asset_code.ilike.%$searchQuery%,description.ilike.%$searchQuery%',
        );
      }

      // Apply ordering and pagination, then execute
      final response = await queryBuilder
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final assets = (response as List)
          .map((json) => AssetModel.fromJson(json as Map<String, dynamic>))
          .toList();

      // Cache assets locally
      for (final asset in assets) {
        await _sqliteService.cacheAsset(asset.id, asset.toJson());
      }

      return assets;
    } catch (e) {
      // Try to load from cache on error
      return _loadAssetsFromCache();
    }
  }

  Future<AssetModel?> getAssetById(String id) async {
    try {
      final response = await _supabaseService.client
          .from('assets')
          .select()
          .eq('id', id)
          .single();

      final asset = AssetModel.fromJson(response as Map<String, dynamic>);
      
      // Cache asset
      await _sqliteService.cacheAsset(asset.id, asset.toJson());

      return asset;
    } catch (e) {
      // Try to load from cache
      return await _sqliteService.getCachedAsset(id)
          .then((json) => json != null ? AssetModel.fromJson(json) : null);
    }
  }

  Future<AssetModel> createAsset(AssetModel asset) async {
    try {
      final response = await _supabaseService.client
          .from('assets')
          .insert(asset.toJson())
          .select()
          .single();

      final createdAsset = AssetModel.fromJson(response as Map<String, dynamic>);
      
      // Cache asset
      await _sqliteService.cacheAsset(createdAsset.id, createdAsset.toJson());

      return createdAsset;
    } catch (e) {
      // Add to sync queue for offline
      await _sqliteService.addToSyncQueue(
        tableName: 'assets',
        operation: 'INSERT',
        recordId: asset.id,
        data: asset.toJson(),
      );
      rethrow;
    }
  }

  Future<AssetModel> updateAsset(AssetModel asset) async {
    try {
      final response = await _supabaseService.client
          .from('assets')
          .update(asset.toJson())
          .eq('id', asset.id)
          .select()
          .single();

      final updatedAsset = AssetModel.fromJson(response as Map<String, dynamic>);
      
      // Update cache
      await _sqliteService.cacheAsset(updatedAsset.id, updatedAsset.toJson());

      return updatedAsset;
    } catch (e) {
      // Add to sync queue
      await _sqliteService.addToSyncQueue(
        tableName: 'assets',
        operation: 'UPDATE',
        recordId: asset.id,
        data: asset.toJson(),
      );
      rethrow;
    }
  }

  Future<void> deleteAsset(String id) async {
    try {
      await _supabaseService.client
          .from('assets')
          .update({'deleted_at': DateTime.now().toIso8601String()})
          .eq('id', id);
    } catch (e) {
      // Add to sync queue
      await _sqliteService.addToSyncQueue(
        tableName: 'assets',
        operation: 'DELETE',
        recordId: id,
        data: {'id': id},
      );
      rethrow;
    }
  }

  Future<List<AssetModel>> _loadAssetsFromCache() async {
    // Implementation to load from SQLite cache
    return [];
  }
}

