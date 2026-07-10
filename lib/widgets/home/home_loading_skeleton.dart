import 'package:flutter/material.dart';
import 'package:macro_muse/widgets/shared/shimmer_effect.dart';

class HomeLoadingSkeleton extends StatelessWidget {
  const HomeLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPlaceholder(height: 130, radius: 12),
            const SizedBox(height: 32),
            _buildPlaceholder(height: 24, width: 150, radius: 8),
            const SizedBox(height: 16),
            _buildPlaceholder(height: 100, radius: 12),
            const SizedBox(height: 12),
            _buildPlaceholder(height: 100, radius: 12),
            const SizedBox(height: 12),
            _buildPlaceholder(height: 100, radius: 12),
          ]));
  }

  Widget _buildPlaceholder({
    required double height,
    double? width,
    double radius = 8.0,
  }) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: Colors.white, // Base color for shimmer
        borderRadius: BorderRadius.circular(radius)));
  }
}