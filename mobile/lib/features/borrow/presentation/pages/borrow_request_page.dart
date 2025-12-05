import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/repositories/borrow_repository.dart';
import '../../data/models/borrow_request_model.dart';
import '../../../inventory/presentation/providers/asset_provider.dart';
import '../../../../core/services/supabase_service.dart';

final borrowRepositoryProvider = Provider<BorrowRepository>((ref) {
  return BorrowRepository();
});

class BorrowRequestPage extends ConsumerStatefulWidget {
  const BorrowRequestPage({super.key});

  @override
  ConsumerState<BorrowRequestPage> createState() => _BorrowRequestPageState();
}

class _BorrowRequestPageState extends ConsumerState<BorrowRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _purposeController = TextEditingController();
  DateTime? _expectedReturnDate;
  String? _selectedAssetId;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _purposeController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _expectedReturnDate = picked);
    }
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAssetId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an asset')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final repository = ref.read(borrowRepositoryProvider);
      final user = SupabaseService().currentUser;
      
      if (user == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('You must be logged in to submit a borrow request'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
      
      // Get user's department (would come from user profile)
      final userProfile = await SupabaseService().client
          .from('user_profiles')
          .select('department_id')
          .eq('id', user.id)
          .single();

      await repository.createBorrowRequest(
        assetId: _selectedAssetId!,
        departmentId: userProfile['department_id'] as String,
        purpose: _purposeController.text.trim().isEmpty
            ? null
            : _purposeController.text.trim(),
        expectedReturnDate: _expectedReturnDate,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Borrow request submitted successfully'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get assetId from GoRouter query parameters if provided
    final routerState = GoRouterState.of(context);
    final assetIdParam = routerState.uri.queryParameters['assetId'];
    if (assetIdParam != null && _selectedAssetId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _selectedAssetId = assetIdParam;
          });
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Borrow Request'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Asset selection
              if (_selectedAssetId != null)
                Consumer(
                  builder: (context, ref, child) {
                    final assetAsync = ref.watch(assetProvider(_selectedAssetId!));
                    return assetAsync.when(
                      data: (asset) {
                        if (asset == null) return const SizedBox();
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.inventory_2),
                            title: Text(asset.name),
                            subtitle: Text('Code: ${asset.assetCode}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(() => _selectedAssetId = null),
                            ),
                          ),
                        );
                      },
                      loading: () => const LinearProgressIndicator(),
                      error: (_, __) => const SizedBox(),
                    );
                  },
                )
              else
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.inventory_2),
                    title: const Text('Select Asset'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      // Navigate to asset selection
                      final result = await context.push('/inventory');
                      if (result != null && result is String) {
                        setState(() => _selectedAssetId = result);
                      }
                    },
                  ),
                ),

              const SizedBox(height: 16),

              // Purpose
              TextFormField(
                controller: _purposeController,
                decoration: const InputDecoration(
                  labelText: 'Purpose (Optional)',
                  hintText: 'Describe why you need this item',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),

              const SizedBox(height: 16),

              // Expected return date
              Card(
                child: ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Expected Return Date'),
                  subtitle: Text(
                    _expectedReturnDate != null
                        ? '${_expectedReturnDate!.day}/${_expectedReturnDate!.month}/${_expectedReturnDate!.year}'
                        : 'Select date (optional)',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _selectDate,
                ),
              ),

              const SizedBox(height: 32),

              // Submit button
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitRequest,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Submit Request'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

