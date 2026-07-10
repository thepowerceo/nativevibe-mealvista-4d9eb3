import 'package:flutter/material.dart';
import 'package:macro_muse/models/meal_entry.dart';
import 'package:macro_muse/widgets/shared/shimmer_effect.dart';

class AnalysisLoadingSkeleton extends StatelessWidget {
  final MealEntry? mealEntry;
  const AnalysisLoadingSkeleton({super.key, this.mealEntry});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (mealEntry != null)
              Hero(
                tag: 'meal-image-${mealEntry!.id}',
                child: _buildPlaceholder(height: 250, radius: 16))
            else
              _buildPlaceholder(height: 250, radius: 16),
            const SizedBox(height: 24),
            _buildPlaceholder(height: 32, width: 200, radius: 8),
            const SizedBox(height: 16),
            _buildPlaceholder(height: 150, radius: 12),
            const SizedBox(height: 24),
            _buildPlaceholder(height: 100, radius: 12),
            const SizedBox(height: 32),
            _buildPlaceholder(height: 50, radius: 12),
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
        color: Colors.white, // Shimmer base color
        borderRadius: BorderRadius.circular(radius)),
      margin: const EdgeInsets.symmetric(vertical: 4.0));
  }
}