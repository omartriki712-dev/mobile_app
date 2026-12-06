import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:html/dom.dart' as dom_dart;
import 'package:html/parser.dart' as html_parser;
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;

class ScanScreenViewModel extends ChangeNotifier {
  ScanScreenViewModel({MobileScannerController? controller})
    : controller = controller ?? MobileScannerController();

  final MobileScannerController controller;

  bool scanned = false;
  bool flashOn = false;
  String message = '';
  bool success = false;
  bool _disposed = false;

  Future<Map<String, dynamic>?> onQRCodeScanned(
    BarcodeCapture capture,
  ) async {
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty || scanned || _disposed) return null;

    final response = await http.get(
      Uri.parse(barcodes.first.rawValue!),
      headers: {
        'User-Agent':
            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/114.0.0.0 Safari/537.36',
        'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9',
      },
    );
    if (_disposed || response.statusCode != 200) return null;

    final dom_dart.Document document = html_parser.parse(response.body);
    final tableDataTrs = document.querySelectorAll('table[width="100%"] td');
    try {
      if (tableDataTrs.isNotEmpty) {
        final totalTaxableAmount = tableDataTrs[13].text.trim();
        final tax = tableDataTrs[10].text.trim();
        final totalInvoiceAmount = tableDataTrs[7].text.trim();
        final supplierName = tableDataTrs[15].text.trim();
        final date = DateFormat('yyyy/MM/dd').format(
          DateFormat('dd/MM/yyyy').parseStrict(tableDataTrs[5].text.trim()),
        );
        _setScanResult(success: true, message: 'QRCode Scanned !');

        final vatRate =
            ((double.parse(tax)) / double.parse(totalTaxableAmount)) * 100;

        return {
          "controlInvoiceNumber": tableDataTrs[1].text.trim(),
          "traderSystemInvoiceNumber": tableDataTrs[3].text.trim(),
          "date": date,
          "total": totalTaxableAmount,
          "tva": vatRate.toStringAsFixed(2),
          "vatRate": tax,
          "netAmount": totalInvoiceAmount,
          "supplier": supplierName,
        };
      }
    } catch (err) {
      _setScanResult(
        success: false,
        message: "Invoice data not found, please fill the data manually",
      );
    }
    return null;
  }

  Future<void> toggleFlashlight() async {
    if (_disposed) return;
    await controller.toggleTorch();
    if (_disposed) return;
    flashOn = !flashOn;
    notifyListeners();
  }

  void _setScanResult({required bool success, required String message}) {
    if (_disposed) return;
    scanned = true;
    unawaited(controller.stop());
    this.success = success;
    this.message = message;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(controller.dispose());
    super.dispose();
  }
}
