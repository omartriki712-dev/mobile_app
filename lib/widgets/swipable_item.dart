import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../schema/receipt.dart';

class SwipeableReceiptCard extends StatefulWidget {
  final Receipt receipt;
  final int index;

  const SwipeableReceiptCard({
    super.key,
    required this.receipt,
    required this.index,
  });

  @override
  State<SwipeableReceiptCard> createState() => _SwipeableReceiptCardState();
}

class _SwipeableReceiptCardState extends State<SwipeableReceiptCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  double _dragExtent = 0.0;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    _offsetAnimation = Tween<Offset>(
      begin: Offset.zero,
      // Inverted swipe: slide card to the RIGHT to reveal left action
      end: const Offset(0.3, 0.0),
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleDragStart(DragStartDetails details) {
    _isDragging = true;
    _controller.stop();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!_isDragging) return;

    final delta = details.primaryDelta ?? 0;
    _dragExtent += delta;

    // Inverted swipe: respond to RIGHT drag to reveal left action
    if (_dragExtent > 0) {
      final screenWidth = MediaQuery.of(context).size.width;
      final newValue = (_dragExtent / screenWidth).clamp(0.0, 0.3);
      _controller.value = newValue / 0.3;
    }
  }

  void _handleDragEnd(DragEndDetails details) {
    if (!_isDragging) return;
    _isDragging = false;

    final velocity = details.primaryVelocity ?? 0;

    // Inverted swipe: complete if dragged right enough or with rightward velocity
    if (_dragExtent > 80 || velocity > 300) {
      _controller.forward();
    } else {
      _controller.reverse();
    }

    _dragExtent = 0.0;
  }

  void _handleDelete() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onHorizontalDragStart: _handleDragStart,
      onHorizontalDragUpdate: _handleDragUpdate,
      onHorizontalDragEnd: _handleDragEnd,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              // Inverted swipe background: show action on the LEFT
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 24),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Opacity(
                  opacity: _controller.value,
                  child: child,
                ),
                child: GestureDetector(
                  onTap: _handleDelete,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.error,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.delete_outline,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SlideTransition(
            position: _offsetAnimation,
            child: ReceiptListItem(receipt: widget.receipt, index: widget.index),
          ),
        ],
      ),
    );
  }
}

class ReceiptListItem extends StatelessWidget {
  final Receipt receipt;
  final int index;

  const ReceiptListItem({
    super.key,
    required this.receipt,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dateFormatter = DateFormat('yyyy-MM-dd');

    final cardBg = isDark
        ? const Color(0xFF1E2430)
        : const Color(0xFFFAFBFC);
    final borderColor = isDark
        ? const Color(0xFF2A3340)
        : const Color(0xFFE8EDF2);
    final textSecondary = isDark
        ? const Color(0xFF8A96A3)
        : const Color(0xFF6B7684);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        border: Border.all(color: borderColor, width: 1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Receipt ${index + 1}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Vendor: ${receipt.supplier} · Net: \$${receipt.netAmount.toStringAsFixed(2)} · VAT Rate: \$${receipt.vatRate.toStringAsFixed(2)} · Category: ${receipt.category}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: textSecondary,
                    height: 1.5,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  'Date: ${dateFormatter.format(receipt.dateInvoice)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: textSecondary.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            Icons.chevron_right,
            color: textSecondary,
            size: 24,
          ),
        ],
      ),
    );
  }
}
