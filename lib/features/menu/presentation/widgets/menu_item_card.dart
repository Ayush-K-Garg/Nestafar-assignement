import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food/data/models/cart_item.dart';
import 'package:food/data/models/menu_item.dart';
import 'package:food/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:shimmer/shimmer.dart';

const String vegIconUrl = 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/78/Indian-vegetarian-mark.svg/2048px-Indian-vegetarian-mark.svg.png';
const String nonVegIconUrl = 'https://upload.wikimedia.org/wikipedia/commons/thumb/b/ba/Non_veg_symbol.svg/2048px-Non_veg_symbol.svg.png';

class MenuItemCard extends StatelessWidget {
  final MenuItem menuItem;
  const MenuItemCard({super.key, required this.menuItem});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bool isNonVeg = !menuItem.isVeg;

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4.0, right: 8.0),
              child: Image.network(
                isNonVeg ? nonVegIconUrl : vegIconUrl,
                height: 20,
                width: 20,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(menuItem.name, style: textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    '₹${menuItem.price.toStringAsFixed(0)}',
                    style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    menuItem.description,
                    style: textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 90,
              height: 100,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12.0),
                    child: Image.network(
                      menuItem.imageUrl,
                      height: 90,
                      width: 90,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Shimmer.fromColors(
                          baseColor: Colors.grey[300]!,
                          highlightColor: Colors.grey[100]!,
                          child: Container(height: 90, width: 90, color: Colors.white),
                        );
                      },
                      errorBuilder: (context, err, stack) => const Icon(Icons.image_not_supported_outlined),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: _AddButton(menuItem: menuItem),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final MenuItem menuItem;
  const _AddButton({required this.menuItem});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        final cartItem = state.items.firstWhere(
              (item) => item.menuItem.id == menuItem.id,
          orElse: () => CartItem(menuItem: menuItem, quantity: 0),
        );
        final quantity = cartItem.quantity;

        if (quantity == 0) {
          return ElevatedButton(
            onPressed: () => context.read<CartBloc>().add(AddItem(menuItem)),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('ADD'),
          );
        } else {
          return Container(
            height: 36,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            // DEFINITIVE FIX: Using Expanded to force children to share space and prevent overflow.
            child: Row(
              children: [
                Expanded(
                  child: IconButton(
                    onPressed: () => context.read<CartBloc>().add(RemoveItem(cartItem)),
                    icon: const Icon(CupertinoIcons.minus, color: Colors.white, size: 16),
                    padding: EdgeInsets.zero,
                  ),
                ),
                Expanded(
                  child: Text(
                    quantity.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: IconButton(
                    onPressed: () => context.read<CartBloc>().add(AddItem(menuItem)),
                    icon: const Icon(CupertinoIcons.plus, color: Colors.white, size: 16),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          );
        }
      },
    );
  }
}