import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../../core/services/qr_service.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../inventory/data/models/asset_model.dart';
import '../../../inventory/presentation/providers/asset_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class QrGeneratorPage extends ConsumerStatefulWidget {
  final String assetId;
  
  const QrGeneratorPage({super.key, required this.assetId});

  @override
  ConsumerState<QrGeneratorPage> createState() => _QrGeneratorPageState();
}

class _QrGeneratorPageState extends ConsumerState<QrGeneratorPage> {
  String? _qrData;
  String? _signature;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _generateQrCode();
  }

  Future<void> _generateQrCode() async {
    setState(() => _isGenerating = true);

    try {
      final response = await QrService().generateQrData(widget.assetId);
      setState(() {
        _qrData = response['qr_data'] as String?;
        _signature = response['signature'] as String?;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating QR code: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  Future<void> _printQrCode() async {
    if (_qrData == null) return;

    final assetAsync = ref.read(assetProvider(widget.assetId));
    final asset = await assetAsync.value;

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Text(
                  asset?.name ?? 'Asset QR Code',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 20),
                pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(),
                  data: _qrData!,
                  width: 200,
                  height: 200,
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'Asset Code: ${asset?.assetCode ?? widget.assetId}',
                  style: const pw.TextStyle(fontSize: 16),
                ),
                if (asset?.location != null)
                  pw.Text(
                    'Location: ${asset!.location}',
                    style: const pw.TextStyle(fontSize: 14),
                  ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final assetAsync = ref.watch(assetProvider(widget.assetId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code'),
        actions: [
          if (_qrData != null)
            IconButton(
              icon: const Icon(Icons.print),
              onPressed: _printQrCode,
              tooltip: 'Print QR Code',
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _generateQrCode,
            tooltip: 'Regenerate QR Code',
          ),
        ],
      ),
      body: assetAsync.when(
        data: (asset) {
          if (_isGenerating) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_qrData == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text('Failed to generate QR code'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _generateQrCode,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (asset != null) ...[
                  Text(
                    asset.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Code: ${asset.assetCode}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 32),
                ],
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: QrImageView(
                    data: _qrData!,
                    version: QrVersions.auto,
                    size: 250,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 32),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'QR Code Information',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow('Signature', _signature ?? 'N/A'),
                        _buildInfoRow('Status', 'Valid'),
                        const SizedBox(height: 8),
                        Text(
                          'This QR code is signed with HMAC-SHA256 and can be validated for authenticity.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _printQrCode,
                    icon: const Icon(Icons.print),
                    label: const Text('Print QR Code'),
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
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(assetProvider(widget.assetId));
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
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ),
        ],
      ),
    );
  }
}

