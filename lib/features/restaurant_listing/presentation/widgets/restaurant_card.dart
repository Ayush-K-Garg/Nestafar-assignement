import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:food/data/models/restaurant.dart';
import 'package:food/features/menu/presentation/screens/menu_screen.dart';
import 'package:shimmer/shimmer.dart';

class RestaurantCard extends StatelessWidget {
  final Restaurant restaurant;
  const RestaurantCard({super.key, required this.restaurant});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => MenuScreen(restaurant: restaurant),
        ));
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 20.0),
        clipBehavior: Clip.antiAlias, // Ensures the child respects the card's border radius
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // NEW: Using Stack to overlay widgets on the image
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16.0)),
                  child: Image.network(
                    restaurant.imageUrl,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    // NEW: Graceful loading builder with shimmer
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Shimmer.fromColors(
                        baseColor: Colors.grey[300]!,
                        highlightColor: Colors.grey[100]!,
                        child: Container(
                          height: 180,
                          color: Colors.white,
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 180,
                      color: Colors.grey[200],
                      child: const Center(
                        child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
                // NEW: Bestseller Tag (conditional)
                if (restaurant.rating > 4.5)
                  Positioned(
                    top: 12,
                    left: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: const BorderRadius.horizontal(right: Radius.circular(12)),
                      ),
                      child: Text('🔥 Bestseller', style: textTheme.labelLarge),
                    ),
                  ),
                // NEW: Delivery Time Tag
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: _InfoTag(
                    icon: CupertinoIcons.time_solid,
                    text: '~${restaurant.deliveryTime} min',
                  ),
                ),
                // NEW: Rating Tag
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: _InfoTag(
                    icon: CupertinoIcons.star_fill,
                    text: restaurant.rating.toString(),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(restaurant.name, style: textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(restaurant.cuisine, style: textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

// NEW: Extracted a private widget for the overlay tags to avoid code repetition
class _InfoTag extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoTag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}