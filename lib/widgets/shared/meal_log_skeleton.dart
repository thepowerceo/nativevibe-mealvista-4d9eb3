import 'package:flutter/material.dart';
import 'package:macro_muse/widgets/shared/shimmer_effect.dart';

class MealLogSkeleton extends StatelessWidget {
  const MealLogSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: ListTile(
            leading: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8))),
            title: Container(
              height: 16,
              width: 150,
              color: Colors.white),
            subtitle: Container(
              height: 12,
              width: 100,
              color: Colors.white),
            trailing: Container(
              height: 24,
              width: 50,
              color: Colors.white))));
  }
}