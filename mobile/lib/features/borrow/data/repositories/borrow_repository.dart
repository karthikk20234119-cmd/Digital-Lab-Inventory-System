import '../../../../core/services/supabase_service.dart';
import '../../../../core/services/sqlite_service.dart';
import '../models/borrow_request_model.dart';

class BorrowRepository {
  final SupabaseService _supabaseService = SupabaseService();
  final SqliteService _sqliteService = SqliteService();

  Future<BorrowRequestModel> createBorrowRequest({
    required String assetId,
    required String departmentId,
    String? purpose,
    DateTime? expectedReturnDate,
  }) async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final response = await _supabaseService.client
          .from('borrow_requests')
          .insert({
            'asset_id': assetId,
            'requested_by': user.id,
            'department_id': departmentId,
            'purpose': purpose,
            'expected_return_date': expectedReturnDate?.toIso8601String(),
            'status': 'Pending',
          })
          .select()
          .single();

      return BorrowRequestModel.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      // Add to sync queue for offline
      final requestId = DateTime.now().millisecondsSinceEpoch.toString();
      await _sqliteService.addToSyncQueue(
        tableName: 'borrow_requests',
        operation: 'INSERT',
        recordId: requestId,
        data: {
          'id': requestId,
          'asset_id': assetId,
          'requested_by': _supabaseService.currentUser?.id ?? '',
          'department_id': departmentId,
          'purpose': purpose,
          'expected_return_date': expectedReturnDate?.toIso8601String(),
          'status': 'Pending',
        },
      );
      rethrow;
    }
  }

  Future<List<BorrowRequestModel>> getBorrowRequests({
    String? status,
    String? departmentId,
  }) async {
    try {
      // Build query with filters first
      var queryBuilder = _supabaseService.client
          .from('borrow_requests')
          .select();

      if (status != null) {
        queryBuilder = queryBuilder.eq('status', status);
      }

      if (departmentId != null) {
        queryBuilder = queryBuilder.eq('department_id', departmentId);
      }

      // Apply ordering and execute
      final response = await queryBuilder.order('created_at', ascending: false);

      return (response as List)
          .map((json) => BorrowRequestModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> approveBorrowRequest({
    required String requestId,
    required bool approved,
    String? comments,
  }) async {
    try {
      await _supabaseService.callEdgeFunction(
        'approve_borrow',
        {
          'borrow_request_id': requestId,
          'approved': approved,
          'comments': comments,
        },
      );
    } catch (e) {
      rethrow;
    }
  }
}

