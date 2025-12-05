import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../config/app_config.dart';
import 'supabase_service.dart';

class QrService {
  static final QrService _instance = QrService._internal();
  factory QrService() => _instance;
  QrService._internal();

  // Generate QR code data (client-side display only)
  // Actual signing happens server-side via Edge Function
  Future<Map<String, dynamic>> generateQrData(String assetId) async {
    final response = await SupabaseService().callEdgeFunction(
      'generate_qr',
      {
        'asset_id': assetId,
      },
    );
    
    return response;
  }

  // Validate QR code signature
  Future<bool> validateQrCode(String qrData, String signature) async {
    try {
      final response = await SupabaseService().callEdgeFunction(
        'validate_qr',
        {
          'qr_data': qrData,
          'signature': signature,
        },
      );
      
      return response['valid'] == true;
    } catch (e) {
      return false;
    }
  }

  // Parse QR code data
  Map<String, dynamic>? parseQrData(String qrString) {
    try {
      return jsonDecode(qrString) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  // Create QR code string for display
  String createQrString(Map<String, dynamic> data) {
    return jsonEncode(data);
  }
}

