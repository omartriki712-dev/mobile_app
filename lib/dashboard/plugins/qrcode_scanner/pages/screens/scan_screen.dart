import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/viewmodels/scan_screen_viewmodel.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  late final ScanScreenViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ScanScreenViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _onQRCodeScanned(BarcodeCapture capture) async {
    final data = await _viewModel.onQRCodeScanned(capture);
    if (!mounted || data == null) return;
    Navigator.of(context).pushNamed(
      '/dashboard/plugins/qrcode-scanner/invoice/employee',
      arguments: data,
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _viewModel,
    builder: (context, _) {
      final cutoutSize = MediaQuery.of(context).size.width * 0.7;

      return Scaffold(
        body: Stack(
          children: [
            // Full screen scanner
            MobileScanner(
              controller: _viewModel.controller,
              onDetect: _onQRCodeScanned,
            ),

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
                      _viewModel.flashOn ? Icons.flash_on : Icons.flash_off,
                      color: Colors.white,
                    ),
                    onPressed: _viewModel.toggleFlashlight,
                  ),
                ],
              ),
            ),

            // Bottom scanned status
            if (_viewModel.scanned)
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
                      color: _viewModel.success
                          ? Colors.green
                          : Colors.redAccent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _viewModel.message,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}
