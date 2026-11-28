import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: Center(
        child: SingleChildScrollView(
          physics:
          const NeverScrollableScrollPhysics(), // Disable scrolling in skeleton
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Container(
              width: 400,
              padding: const EdgeInsets.all(30.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15.0),
              ),
              child: Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[100]!,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSkeletonBox(width: 200, height: 24),
                    const SizedBox(height: 20),
                    Center(
                      child: Column(
                        children: [
                          _buildSkeletonBox(
                            width: 100,
                            height: 100,
                            isCircle: true,
                          ),
                          const SizedBox(height: 20),
                          _buildSkeletonBox(width: 200, height: 28),
                          const SizedBox(height: 10),
                          _buildSkeletonBox(width: 250, height: 20),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Divider(),
                    const SizedBox(height: 20),
                    _buildSkeletonBox(width: 150, height: 24),
                    const SizedBox(height: 20),
                    _buildEditProfileFormSkeleton(),
                    const SizedBox(height: 30),
                    const Divider(),
                    const SizedBox(height: 20),
                    _buildSkeletonBox(width: 200, height: 24),
                    const SizedBox(height: 20),
                    _buildEditPasswordFormSkeleton(),
                    const SizedBox(height: 30),
                    _buildSkeletonBox(width: double.infinity, height: 50),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSkeletonBox({
    required double width,
    required double height,
    bool isCircle = false,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white, // Color is driven by Shimmer
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(8),
      ),
    );
  }

  Widget _buildEditProfileFormSkeleton() {
    return Column(
      children: [
        _buildSkeletonBox(width: double.infinity, height: 50),
        const SizedBox(height: 20),
        _buildSkeletonBox(width: double.infinity, height: 50),
        const SizedBox(height: 20),
        _buildSkeletonBox(width: double.infinity, height: 50),
        const SizedBox(height: 30),
        _buildSkeletonBox(width: double.infinity, height: 50),
      ],
    );
  }

  Widget _buildEditPasswordFormSkeleton() {
    return Column(
      children: [
        _buildSkeletonBox(width: double.infinity, height: 50),
        const SizedBox(height: 20),
        _buildSkeletonBox(width: double.infinity, height: 50),
        const SizedBox(height: 20),
        _buildSkeletonBox(width: double.infinity, height: 50),
        const SizedBox(height: 30),
        _buildSkeletonBox(width: double.infinity, height: 50),
      ],
    );
  }
}
