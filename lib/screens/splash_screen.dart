import 'package:material_ui/material_ui.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final imageSize = (constraints.maxWidth * 0.84)
                .clamp(0.0, 440.0)
                .clamp(0.0, constraints.maxHeight * 0.72)
                .toDouble();

            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/qrcode_scanner.png',
                    width: imageSize,
                    height: imageSize,
                    fit: BoxFit.contain,
                    semanticLabel: 'QR Code Scanner',
                  ),
                  const SizedBox(height: 20),
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Color(0xFF0866F5),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Loading your workspace…',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF62748A),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
