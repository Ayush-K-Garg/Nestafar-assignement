import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class RestaurantListShimmer extends StatelessWidget {
  const RestaurantListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        // FIX: shrinkWrap tells the ListView to be exactly as tall as its children.
        shrinkWrap: true,
        // FIX: NeverScrollableScrollPhysics disables this ListView's scrolling,
        // allowing the parent CustomScrollView to handle it.
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        itemCount: 5,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.only(bottom: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 180,
                  width: double.infinity,
                  color: Colors.white,
                ),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(height: 24, width: 200, color: Colors.white),
                      const SizedBox(height: 8),
                      Container(height: 16, width: 100, color: Colors.white),
                    ],
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}