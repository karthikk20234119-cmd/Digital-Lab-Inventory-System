import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/asset_provider.dart';
import '../../data/models/asset_model.dart';
import '../../../../core/router/app_router.dart';

class AssetListPage extends ConsumerStatefulWidget {
  const AssetListPage({super.key});

  @override
  ConsumerState<AssetListPage> createState() => _AssetListPageState();
}

class _AssetListPageState extends ConsumerState<AssetListPage> {
  final _searchController = TextEditingController();
  AssetFilters _filters = AssetFilters();
  bool _showFilters = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final assetsAsync = ref.watch(assetListProvider(_filters));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              setState(() => _showFilters = !_showFilters);
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/inventory/add'),
            tooltip: 'Add Asset',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search assets...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _filters = _filters.copyWith(searchQuery: null);
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _filters = _filters.copyWith(searchQuery: value.isEmpty ? null : value);
                });
              },
            ),
          ),

          // Filters
          if (_showFilters)
            Container(
              padding: const EdgeInsets.all(8.0),
              color: Theme.of(context).colorScheme.surfaceVariant,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: const Text('Available'),
                    selected: _filters.status == AssetStatus.available,
                    onSelected: (selected) {
                      setState(() {
                        _filters = _filters.copyWith(
                          status: selected ? AssetStatus.available : null,
                        );
                      });
                    },
                  ),
                  FilterChip(
                    label: const Text('Issued'),
                    selected: _filters.status == AssetStatus.issued,
                    onSelected: (selected) {
                      setState(() {
                        _filters = _filters.copyWith(
                          status: selected ? AssetStatus.issued : null,
                        );
                      });
                    },
                  ),
                  FilterChip(
                    label: const Text('Durable'),
                    selected: _filters.type == AssetType.durable,
                    onSelected: (selected) {
                      setState(() {
                        _filters = _filters.copyWith(
                          type: selected ? AssetType.durable : null,
                        );
                      });
                    },
                  ),
                  FilterChip(
                    label: const Text('Consumable'),
                    selected: _filters.type == AssetType.consumable,
                    onSelected: (selected) {
                      setState(() {
                        _filters = _filters.copyWith(
                          type: selected ? AssetType.consumable : null,
                        );
                      });
                    },
                  ),
                ],
              ),
            ),

          // Asset list
          Expanded(
            child: assetsAsync.when(
              data: (assets) {
                if (assets.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No assets found',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your filters',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    // Invalidate the provider to trigger a refresh
                    ref.invalidate(assetListProvider(_filters));
                    // Wait for the provider to actually load the new data
                    await ref.read(assetListProvider(_filters).future);
                  },
                  child: ListView.builder(
                    itemCount: assets.length,
                    padding: const EdgeInsets.all(8),
                    itemBuilder: (context, index) {
                      final asset = assets[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _getStatusColor(asset.status),
                            child: Icon(
                              _getStatusIcon(asset.status),
                              color: Colors.white,
                            ),
                          ),
                          title: Text(asset.name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Code: ${asset.assetCode}'),
                              if (asset.type == AssetType.consumable)
                                Text(
                                  'Stock: ${asset.stockQuantity} ${asset.unitOfMeasure ?? 'units'}',
                                  style: TextStyle(
                                    color: asset.stockQuantity <= asset.minStockLevel
                                        ? Colors.red
                                        : null,
                                  ),
                                ),
                              Text(
                                'Status: ${asset.status.toString()}',
                                style: TextStyle(
                                  color: _getStatusColor(asset.status),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push('/inventory/${asset.id}'),
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error loading assets'),
                    const SizedBox(height: 8),
                    Text(
                      error.toString(),
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        ref.invalidate(assetListProvider(_filters));
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(AssetStatus status) {
    switch (status) {
      case AssetStatus.available:
        return Colors.green;
      case AssetStatus.issued:
        return Colors.blue;
      case AssetStatus.maintenance:
        return Colors.orange;
      case AssetStatus.disposed:
        return Colors.grey;
      case AssetStatus.reserved:
        return Colors.purple;
    }
  }

  IconData _getStatusIcon(AssetStatus status) {
    switch (status) {
      case AssetStatus.available:
        return Icons.check_circle;
      case AssetStatus.issued:
        return Icons.assignment;
      case AssetStatus.maintenance:
        return Icons.build;
      case AssetStatus.disposed:
        return Icons.delete;
      case AssetStatus.reserved:
        return Icons.bookmark;
    }
  }
}

