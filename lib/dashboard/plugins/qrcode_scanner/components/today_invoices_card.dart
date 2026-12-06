import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/receipt.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/components/swipeable_receipt_card.dart';

const Color _overviewBlue = Color(0xFF0866F5);
const Color _overviewInk = Color(0xFF172B4D);
const Color _overviewMuted = Color(0xFF62748A);
const Color _overviewBorder = Color(0xFFE8EDF2);

class TodayInvoicesCard extends StatelessWidget {
  const TodayInvoicesCard({
    super.key,
    required this.todayInvoices,
    required this.expensesTodayLabel,
    required this.currencyCode,
    required this.showEmployee,
    required this.onViewAllInvoices,
    required this.onAddInvoice,
    required this.onEditInvoice,
  });

  final List<Receipt> todayInvoices;
  final String expensesTodayLabel;
  final String currencyCode;
  final bool showEmployee;
  final VoidCallback onViewAllInvoices;
  final VoidCallback onAddInvoice;
  final ValueChanged<Receipt> onEditInvoice;

  @override
  Widget build(BuildContext context) {
    final count = todayInvoices.length;
    final countLabel = count == 1 ? '1 invoice' : '$count invoices';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _overviewBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A172B4D),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Invoices today',
            style: TextStyle(
              color: _overviewInk,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$countLabel · $expensesTodayLabel',
            style: const TextStyle(color: _overviewMuted, fontSize: 13),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: onViewAllInvoices,
            borderRadius: BorderRadius.circular(4),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Text(
                'View all invoices',
                style: TextStyle(
                  color: _overviewBlue,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (todayInvoices.isEmpty)
            _DashedEmptyBox(
              currencyCode: currencyCode,
              onAddInvoice: onAddInvoice,
            )
          else
            Column(
              children: [
                for (var i = 0; i < todayInvoices.length; i++)
                  ReceiptListItem(
                    receipt: todayInvoices[i],
                    index: i,
                    showEmployee: showEmployee,
                    onEdit: () => onEditInvoice(todayInvoices[i]),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DashedEmptyBox extends StatelessWidget {
  const _DashedEmptyBox({
    required this.currencyCode,
    required this.onAddInvoice,
  });

  final String currencyCode;
  final VoidCallback onAddInvoice;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _DashedBorderPainter(color: Color(0xFFD5DCE4), radius: 10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              size: 28,
              color: _overviewMuted,
            ),
            const SizedBox(height: 8),
            Text(
              'No invoices submitted today ($currencyCode).',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _overviewMuted, fontSize: 13),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onAddInvoice,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add invoice'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _overviewBlue,
                side: const BorderSide(color: Color(0xFFD5DCE4)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    const dashWidth = 6.0;
    const dashSpace = 4.0;

    for (final ui.PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dashWidth, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
