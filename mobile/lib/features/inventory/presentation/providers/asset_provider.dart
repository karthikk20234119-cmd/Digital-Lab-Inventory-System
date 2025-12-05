import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/asset_repository.dart';
import '../../data/models/asset_model.dart';

final assetRepositoryProvider = Provider<AssetRepository>((ref) {
  return AssetRepository();
});

final assetListProvider = FutureProvider.family<List<AssetModel>, AssetFilters>((ref, filters) async {
  final repository = ref.watch(assetRepositoryProvider);
  return await repository.getAssets(
    departmentId: filters.departmentId,
    categoryId: filters.categoryId,
    status: filters.status,
    type: filters.type,
    searchQuery: filters.searchQuery,
    limit: filters.limit,
    offset: filters.offset,
  );
});

final assetProvider = FutureProvider.family<AssetModel?, String>((ref, assetId) async {
  final repository = ref.watch(assetRepositoryProvider);
  return await repository.getAssetById(assetId);
});

class AssetFilters {
  final String? departmentId;
  final String? categoryId;
  final AssetStatus? status;
  final AssetType? type;
  final String? searchQuery;
  final int limit;
  final int offset;

  AssetFilters({
    this.departmentId,
    this.categoryId,
    this.status,
    this.type,
    this.searchQuery,
    this.limit = 20,
    this.offset = 0,
  });

  AssetFilters copyWith({
    Object? departmentId = _sentinel,
    Object? categoryId = _sentinel,
    Object? status = _sentinel,
    Object? type = _sentinel,
    Object? searchQuery = _sentinel,
    int? limit,
    int? offset,
  }) {
    return AssetFilters(
      departmentId: departmentId == _sentinel ? this.departmentId : departmentId as String?,
      categoryId: categoryId == _sentinel ? this.categoryId : categoryId as String?,
      status: status == _sentinel ? this.status : status as AssetStatus?,
      type: type == _sentinel ? this.type : type as AssetType?,
      searchQuery: searchQuery == _sentinel ? this.searchQuery : searchQuery as String?,
      limit: limit ?? this.limit,
      offset: offset ?? this.offset,
    );
  }
}

// Sentinel value to distinguish between "not provided" and "explicitly set to null"
const _sentinel = Object();

