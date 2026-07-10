import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart'; // Need to add shimmer to pubspec.yaml

class ShimmerEffect extends StatelessWidget {
  final Widget child;

  const ShimmerEffect({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      highlightColor: Theme.of(context).colorScheme.surfaceContainerLow,
      child: child,
    );
  }
}