import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/public/view_models/maintenance_view_model.dart';
import 'package:mobile_app/services/maintenance_service.dart';
import 'package:provider/provider.dart';

/// Full-screen page displayed when the mobile application is undergoing
/// scheduled or emergency maintenance.
class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({
    super.key,
    this.title = 'Under Maintenance',
    this.message =
        'We are already working to solve the problem.\nPlease check back shortly.',
    this.badgeLabel = 'System Maintenance',
    this.retryLabel = 'Try Again',
    this.estimatedCompletion,
    this.statusMessage,
    this.isChecking = false,
    this.onRetry,
  });

  final String title;
  final String message;
  final String badgeLabel;
  final String retryLabel;
  final String? estimatedCompletion;
  final String? statusMessage;
  final bool isChecking;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MaintenanceViewModel>(
      create: (context) {
        MaintenanceService? service;
        try {
          service = context.read<MaintenanceService>();
        } catch (_) {
          service = null;
        }
        return MaintenanceViewModel(
          maintenanceService: service,
          onRetry: onRetry,
        );
      },
      child: _MaintenanceView(
        title: title,
        message: message,
        badgeLabel: badgeLabel,
        retryLabel: retryLabel,
        estimatedCompletion: estimatedCompletion,
        statusMessage: statusMessage,
        isChecking: isChecking,
      ),
    );
  }
}

class _MaintenanceView extends StatelessWidget {
  const _MaintenanceView({
    required this.title,
    required this.message,
    required this.badgeLabel,
    required this.retryLabel,
    this.estimatedCompletion,
    this.statusMessage,
    required this.isChecking,
  });

  static const Color _primaryBlue = Color(0xFF0866F5);
  static const Color _softBlueBg = Color(0xFFEAF2FF);
  static const Color _softBlueRing = Color(0xFFD6E6FF);
  static const Color _ink = Color(0xFF172B4D);
  static const Color _muted = Color(0xFF62748A);
  static const Color _canvas = Color(0xFFF7F9FC);

  final String title;
  final String message;
  final String badgeLabel;
  final String retryLabel;
  final String? estimatedCompletion;
  final String? statusMessage;
  final bool isChecking;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MaintenanceViewModel>();
    final canRetry = viewModel.hasRetryAction;
    final isBusy = isChecking || viewModel.isRetrying;

    return Scaffold(
      backgroundColor: _canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: CustomPaint(
                painter: _DashedRoundedRectPainter(
                  color: _primaryBlue.withValues(alpha: 0.45),
                  radius: 20,
                  strokeWidth: 1.8,
                  dashLength: 7,
                  gapLength: 5,
                ),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: _ink.withValues(alpha: 0.05),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _StatusBadge(label: badgeLabel),
                      const SizedBox(height: 24),
                      const _CrossedWrenchEmblem(
                        backgroundColor: _softBlueBg,
                        ringColor: _softBlueRing,
                        iconColor: _primaryBlue,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 24,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 14,
                          height: 1.55,
                        ),
                      ),
                      if (estimatedCompletion != null &&
                          estimatedCompletion!.trim().isNotEmpty) ...[
                        const SizedBox(height: 20),
                        _InfoChip(
                          icon: Icons.schedule_rounded,
                          text:
                              'Estimated return: ${estimatedCompletion!.trim()}',
                        ),
                      ],
                      if (statusMessage != null &&
                          statusMessage!.trim().isNotEmpty) ...[
                        const SizedBox(height: 18),
                        _InfoBanner(message: statusMessage!.trim()),
                      ],
                      if (canRetry) ...[
                        const SizedBox(height: 28),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: FilledButton(
                            onPressed: isBusy
                                ? null
                                : () => viewModel.retry(
                                      externalBusy: isChecking,
                                    ),
                            style: FilledButton.styleFrom(
                              backgroundColor: _primaryBlue,
                              disabledBackgroundColor: _primaryBlue.withValues(
                                alpha: 0.65,
                              ),
                              foregroundColor: Colors.white,
                              disabledForegroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: isBusy
                                ? const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        'Checking status…',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.refresh_rounded,
                                        size: 19,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        retryLabel,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _MaintenanceView._softBlueBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: _MaintenanceView._primaryBlue,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: _MaintenanceView._primaryBlue,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }
}

class _CrossedWrenchEmblem extends StatelessWidget {
  const _CrossedWrenchEmblem({
    required this.backgroundColor,
    required this.ringColor,
    required this.iconColor,
  });

  final Color backgroundColor;
  final Color ringColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Maintenance tools icon',
      child: Container(
        width: 92,
        height: 92,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          border: Border.all(color: ringColor, width: 2),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.build_rounded, size: 42, color: iconColor),
            Transform.flip(
              flipX: true,
              child: Icon(Icons.build_rounded, size: 42, color: iconColor),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _MaintenanceView._canvas,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: _MaintenanceView._muted),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(
                color: _MaintenanceView._ink,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _MaintenanceView._softBlueBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _MaintenanceView._softBlueRing),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.info_outline_rounded,
              size: 17,
              color: _MaintenanceView._primaryBlue,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: _MaintenanceView._ink,
                fontSize: 12.5,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedRoundedRectPainter extends CustomPainter {
  const _DashedRoundedRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
    required this.dashLength,
    required this.gapLength,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashLength != dashLength ||
        oldDelegate.gapLength != gapLength;
  }
}
