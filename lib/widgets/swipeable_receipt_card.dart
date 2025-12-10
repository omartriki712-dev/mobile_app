import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../schema/receipt.dart';

class SwipeableReceiptCard extends StatefulWidget {
  final Receipt receipt;
  final int index;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const SwipeableReceiptCard({
    super.key,
    required this.receipt,
    required this.index,
    required this.onDelete,
    required this.onTap,
  });

  @override
  State<SwipeableReceiptCard> createState() => _SwipeableReceiptCardState();
}

class _SwipeableReceiptCardState extends State<SwipeableReceiptCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _offsetAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0.3, 0.0), // Slide to the right to reveal the left-side action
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

  void _showDeleteConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: const Text('Are you sure you want to delete this receipt?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                _controller.reverse(); // Slide the card back
              },
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                widget.onDelete(); // Execute the delete action
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        if (details.primaryDelta! > 0) { // Swiping right
          _controller.value += details.primaryDelta! / (MediaQuery.of(context).size.width * 0.5);
        }
      },
      onHorizontalDragEnd: (details) {
        if (_controller.value > 0.5 || (details.primaryVelocity ?? 0) > 300) {
          _controller.forward();
        } else {
          _controller.reverse();
        }
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Delete Action Background
          Positioned.fill(
            child: Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 24),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Opacity(opacity: _controller.value, child: child),
                child: GestureDetector(
                  onTap: _showDeleteConfirmationDialog, // Show confirmation on tap
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.delete_outline, color: Colors.white, size: 24),
                  ),
                ),
              ),
            ),
          ),
          // Front Card
          SlideTransition(
            position: _offsetAnimation,
            child: GestureDetector(
              onTap: widget.onTap, // Pass the onTap to the main card
              child: ReceiptListItem(receipt: widget.receipt, index: widget.index),
            ),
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
    final dateFormatter = DateFormat('yyyy-MM-dd');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE8EDF2), width: 1),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(25), // Replaced withOpacity
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Receipt ${index + 1}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1E2430)),
                ),
                const SizedBox(height: 8),
                Text(
                  'Vendor: ${receipt.supplier.name} · Net: \$${receipt.netAmount.toStringAsFixed(2)} · VAT: \$${receipt.vatRate.toStringAsFixed(2)}',
                  style: const TextStyle(color: Color(0xFF6B7684), height: 1.5),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                 Text(
                  'Category: ${receipt.category.name}',
                  style: const TextStyle(color: Color(0xFF6B7684), height: 1.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  'Date: ${dateFormatter.format(receipt.dateInvoice)}',
                  style: const TextStyle(color: Color(0xFF8A96A3), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.chevron_right, color: Color(0xFF8A96A3), size: 24),
        ],
      ),
    );
  }
}
