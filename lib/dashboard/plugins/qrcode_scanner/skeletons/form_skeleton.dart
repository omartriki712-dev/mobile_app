import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

class FormSkeleton extends StatelessWidget {
  const FormSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Skeleton for form fields
            const SkeletonBox(width: double.infinity, height: 60),
            const SizedBox(height: 12),
            const SkeletonBox(width: double.infinity, height: 60),
            const SizedBox(height: 12),
            const SkeletonBox(width: double.infinity, height: 60),
            const SizedBox(height: 12),
            const Row(
              children: [
                Expanded(
                  child: SkeletonBox(width: double.infinity, height: 60),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: SkeletonBox(width: double.infinity, height: 60),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const SkeletonBox(width: double.infinity, height: 60),
            const SizedBox(height: 12),
            const SkeletonBox(width: double.infinity, height: 60),
            const SizedBox(height: 12),
            const SkeletonBox(width: double.infinity, height: 60),
            const SizedBox(height: 12),
            const SkeletonBox(width: double.infinity, height: 60),
            const SizedBox(height: 12),
            const SkeletonBox(width: double.infinity, height: 60),
            const SizedBox(height: 12),
            const SkeletonBox(width: double.infinity, height: 60),
            const SizedBox(height: 12),
            const SkeletonBox(width: double.infinity, height: 100),
            const SizedBox(height: 20),

            // Skeleton for save button
            const SkeletonBox(width: double.infinity, height: 50),
          ],
        ),
      ),
    );
  }
}

class SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final bool isCircle;

  const SkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.isCircle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(20),
      ),
    );
  }
}
