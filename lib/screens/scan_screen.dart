import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart' as dom_dart;
import 'package:http/http.dart' as http;

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool scanned = false;
  bool flashOn = false;
  String message = '';
  bool success = false;
  MobileScannerController controller = MobileScannerController();

  void onQRCodeScanned(BarcodeCapture capture) async {
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty || scanned) return;
    final response = await http.get(
      Uri.parse(barcodes.first.rawValue!),
      headers: {
        'User-Agent':
            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/114.0.0.0 Safari/537.36',
        'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9',
      },
    );

    if (response.statusCode == 200) {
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
          setState(() {
            scanned = true;
            controller.stop();
            success = true;
            message = 'QRCode Scanned !';
          });

          final vatRate =
              ((double.parse(tax)) / double.parse(totalTaxableAmount)) * 100;

          final data = {
            "controlInvoiceNumber": tableDataTrs[1].text.trim(),
            "traderSystemInvoiceNumber": tableDataTrs[3].text.trim(),
            "date": date,
            "total": totalTaxableAmount,
            "tva": vatRate.toStringAsFixed(2),
            "vatRate": tax,
            "netAmount": totalInvoiceAmount,
            "supplier": supplierName,
          };

          if (!mounted) return;
          Navigator.of(context).pushNamed(
            '/dashboard/plugins/qrcode_scanner/invoice/employee',
            arguments: data,
          );
        }
      } catch (err) {
        setState(() {
          scanned = true;
          controller.stop();
          success = false;
          message = "Invoice data not found, please fill the data manually";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cutoutSize = MediaQuery.of(context).size.width * 0.7;

    return Scaffold(
      body: Stack(
        children: [
          // Full screen scanner
          MobileScanner(controller: controller, onDetect: onQRCodeScanned),

          // Dark overlay with transparent cutout
          Center(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: Colors.black.withAlpha(128),
                ),
                Center(
                  child: Container(
                    width: cutoutSize,
                    height: cutoutSize,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      border: Border.all(color: Colors.greenAccent, width: 3),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Top instructions and flashlight toggle
          Positioned(
            top: 60,
            left: 20,
            right: 20,
            child: Column(
              children: [
                const Text(
                  'Align the QR code inside the frame',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                IconButton(
                  icon: Icon(
                    flashOn ? Icons.flash_on : Icons.flash_off,
                    color: Colors.white,
                  ),
                  onPressed: () async {
                    await controller.toggleTorch();
                    setState(() => flashOn = !flashOn);
                  },
                ),
              ],
            ),
          ),

          // Bottom scanned status
          if (scanned)
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: success ? Colors.green : Colors.redAccent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    message,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
