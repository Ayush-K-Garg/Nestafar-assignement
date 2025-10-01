import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food/core/di/injection.dart';
import 'package:food/data/models/restaurant.dart';
import 'package:food/data/repositories/restaurant_repository.dart';
import 'package:food/features/cart/presentation/screens/cart_screen.dart';
import 'package:food/features/cart/presentation/widgets/cart_fab.dart';
import 'package:food/features/menu/presentation/bloc/menu_bloc.dart';
import 'package:food/features/menu/presentation/widgets/menu_item_card.dart';
import 'package:shimmer/shimmer.dart';

class MenuScreen extends StatelessWidget {
  final Restaurant restaurant;
  const MenuScreen({super.key, required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MenuBloc(locator<RestaurantRepository>())
        ..add(FetchMenu(restaurant.id)),
      child: Scaffold(
        floatingActionButton: CartFAB(
          onPressed: () {
            Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CartScreen())
            );
          },
        ),
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 250.0,
              pinned: true,
              elevation: 2,
              title: Text(restaurant.name),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      restaurant.imageUrl,
                      fit: BoxFit.cover,
                      color: Colors.black.withOpacity(0.6),
                      colorBlendMode: BlendMode.darken,
                    ),
                    Positioned(
                      bottom: 16,
                      left: 16,
                      right: 16,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            restaurant.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              shadows: [Shadow(color: Colors.black, blurRadius: 8)],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(CupertinoIcons.star_fill, color: Colors.amber, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                '${restaurant.rating} • ${restaurant.cuisine}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              delegate: _SliverMenuHeaderDelegate(),
              pinned: true,
            ),
            BlocBuilder<MenuBloc, MenuState>(
              builder: (context, state) {
                if (state is MenuLoading || state is MenuInitial) {
                  return const _MenuShimmerList();
                }
                if (state is MenuLoaded) {
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          return MenuItemCard(menuItem: state.menuItems[index]);
                        },
                        childCount: state.menuItems.length,
                      ),
                    ),
                  );
                }
                if (state is MenuError) {
                  return SliverFillRemaining(child: Center(child: Text(state.message)));
                }
                return const SliverToBoxAdapter(child: SizedBox.shrink());
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuShimmerList extends StatelessWidget {
  const _MenuShimmerList();

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.all(16.0),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
              (_, __) => Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Container(width: 80, height: 80, color: Colors.white),
                title: Container(height: 20, width: 150, color: Colors.white),
                subtitle: Container(height: 16, width: 200, color: Colors.white),
              ),
            ),
          ),
          childCount: 5,
        ),
      ),
    );
  }
}

class _SliverMenuHeaderDelegate extends SliverPersistentHeaderDelegate {
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(
        'Full Menu',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
    );
  }

  @override
  double get maxExtent => 50.0;

  @override
  double get minExtent => 50.0;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}