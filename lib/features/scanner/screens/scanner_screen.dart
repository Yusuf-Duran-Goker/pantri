import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pantri/features/scanner/widgets/scan_result_sheet.dart';
import 'package:pantri/services/food_api/open_food_facts_service.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final _controller = MobileScannerController();
  bool _scanned = false;
  bool _loading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onBarcodeDetected(String barcode) async {
    if (_scanned) return;
    setState(() { _scanned = true; _loading = true; });
    _controller.stop();

    final product = await OpenFoodFactsService.instance.lookupBarcode(barcode).catchError((_) => null);

    if (!mounted) return;
    setState(() => _loading = false);
    await _showResultSheet(barcode, product?.name);
  }

  Future<void> _showResultSheet(String barcode, String? productName) async {
    final result = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ScanResultSheet(barcode: barcode, productName: productName),
    );

    if (!mounted) return;
    if (result != null) {
      Navigator.pop(context, result);
    } else {
      setState(() => _scanned = false);
      _controller.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: (capture) {
              final barcode = capture.barcodes.firstOrNull;
              if (barcode?.rawValue == null) return;
              _onBarcodeDetected(barcode!.rawValue!);
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context)),
                  const Text('Scan Barcode', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
                  IconButton(icon: const Icon(Icons.flash_on, color: Colors.white), onPressed: _controller.toggleTorch),
                ],
              ),
            ),
          ),
          Center(
            child: Container(
              width: 260,
              height: 180,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF386641), width: 2.5),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Center(
              child: _loading
                  ? const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: Colors.white),
                        SizedBox(height: 12),
                        Text('Looking up product...', style: TextStyle(color: Colors.white)),
                      ],
                    )
                  : const Text('Point camera at a barcode', style: TextStyle(color: Colors.white70, fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}
