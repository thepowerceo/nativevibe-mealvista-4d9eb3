import 'package:flutter/material.dart';
import 'package:meal_mirror/widgets/shared/shimmer_effect.dart'; // Assuming this exists

class HistoryLoadingSkeleton extends StatelessWidget {
  const HistoryLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: 5, // Show a few skeleton items
        itemBuilder: (context, index) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date Header Skeleton
              Container(
                width: 120,
                height: 24,
                color: Colors.white,
                margin: const EdgeInsets.symmetric(vertical: 8.0)),
              const SizedBox(height: 8.0),
              // Meal Card Skeleton
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  color: Colors.white, // Shimmer will apply over this
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8.0))),
                        const SizedBox(width: 12.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(width: double.infinity, height: 16, color: Colors.white),
                              const SizedBox(height: 8.0),
                              Container(width: 80, height: 12, color: Colors.white),
                            ])),
                        const SizedBox(width: 12.0),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(width: 70, height: 16, color: Colors.white),
                            const SizedBox(height: 8.0),
                            Container(width: 100, height: 12, color: Colors.white),
                          ]),
                      ])))),
            ]);
        });
  }
}