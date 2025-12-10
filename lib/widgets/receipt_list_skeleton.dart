import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ReceiptListSkeleton extends StatelessWidget {
  const ReceiptListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        itemCount: 8, // Display 8 placeholder cards
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(width: 100, height: 16, color: Colors.white),
                      const SizedBox(height: 8),
                      Container(width: double.infinity, height: 14, color: Colors.white),
                      const SizedBox(height: 4),
                      Container(width: 200, height: 14, color: Colors.white),
                      const SizedBox(height: 6),
                      Container(width: 120, height: 12, color: Colors.white),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.chevron_right, color: Colors.white, size: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}
