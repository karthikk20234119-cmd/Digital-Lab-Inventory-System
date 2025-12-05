import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/asset_provider.dart';
import '../../data/models/asset_model.dart';
import '../../../../core/services/qr_service.dart';

class AssetDetailPage extends ConsumerWidget {
  final String assetId;
  
  const AssetDetailPage({super.key, required this.assetId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assetAsync = ref.watch(assetProvider(assetId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Asset Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code),
            onPressed: () => context.push('/qr/generator/$assetId'),
            tooltip: 'Generate QR Code',
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // Navigate to edit
            },
            tooltip: 'Edit Asset',
          ),
        ],
      ),
      body: assetAsync.when(
        data: (asset) {
          if (asset == null) {
            return const Center(child: Text('Asset not found'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Asset image
                if (asset.imageUrl != null)
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        image: NetworkImage(asset.imageUrl!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                else
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.inventory_2,
                      size: 64,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: 16),

                // Basic info
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          asset.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow('Asset Code', asset.assetCode),
                        if (asset.description != null)
                          _buildInfoRow('Description', asset.description!),
                        _buildInfoRow('Type', asset.type.toString()),
                        _buildInfoRow('Status', asset.status.toString()),
                        if (asset.location != null)
                          _buildInfoRow('Location', asset.location!),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Stock information (for consumables)
                if (asset.type == AssetType.consumable)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Stock Information',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          _buildInfoRow(
                            'Current Stock',
                            '${asset.stockQuantity} ${asset.unitOfMeasure ?? 'units'}',
                          ),
                          _buildInfoRow(
                            'Minimum Level',
                            '${asset.minStockLevel} ${asset.unitOfMeasure ?? 'units'}',
                          ),
                          if (asset.maxStockLevel != null)
                            _buildInfoRow(
                              'Maximum Level',
                              '${asset.maxStockLevel} ${asset.unitOfMeasure ?? 'units'}',
                            ),
                          if (asset.stockQuantity <= asset.minStockLevel)
                            Container(
                              margin: const EdgeInsets.only(top: 8),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.red.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.warning, color: Colors.red),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Low Stock Alert',
                                    style: TextStyle(color: Colors.red.shade900),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                // Additional details
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Additional Details',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        if (asset.manufacturer != null)
                          _buildInfoRow('Manufacturer', asset.manufacturer!),
                        if (asset.modelNumber != null)
                          _buildInfoRow('Model Number', asset.modelNumber!),
                        if (asset.serialNumber != null)
                          _buildInfoRow('Serial Number', asset.serialNumber!),
                        if (asset.purchaseDate != null)
                          _buildInfoRow(
                            'Purchase Date',
                            asset.purchaseDate!.toString().split(' ')[0],
                          ),
                        if (asset.purchaseCost != null)
                          _buildInfoRow(
                            'Purchase Cost',
                            '\$${asset.purchaseCost!.toStringAsFixed(2)}',
                          ),
                        if (asset.expiryDate != null)
                          _buildInfoRow(
                            'Expiry Date',
                            asset.expiryDate!.toString().split(' ')[0],
                          ),
                        if (asset.warrantyExpiry != null)
                          _buildInfoRow(
                            'Warranty Expiry',
                            asset.warrantyExpiry!.toString().split(' ')[0],
                          ),
                      ],
                    ),
                  ),
                ),

                // Action buttons
                const SizedBox(height: 16),
                if (asset.status == AssetStatus.available)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.push('/borrow?assetId=$assetId');
                      },
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Text('Request to Borrow'),
                    ),
                  ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => context.push('/qr/generator/$assetId'),
                    icon: const Icon(Icons.qr_code),
                    label: const Text('View QR Code'),
                  ),
                ),
              ],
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
              Text('Error loading asset'),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(assetProvider(assetId));
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}

