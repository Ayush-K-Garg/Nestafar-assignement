import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food/core/di/injection.dart';
import 'package:food/data/repositories/restaurant_repository.dart';
import 'package:food/features/cart/presentation/screens/cart_screen.dart';
import 'package:food/features/restaurant_listing/presentation/bloc/restaurant_bloc.dart';
import 'package:food/features/restaurant_listing/presentation/widgets/restaurant_card.dart';
import 'package:food/features/restaurant_listing/presentation/widgets/restaurant_list_shimmer.dart';
import '../../../cart/presentation/widgets/cart_fab.dart';

class RestaurantListScreen extends StatelessWidget {
  const RestaurantListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // NEW: Using a softer background color for a more premium feel
    final colorScheme = Theme.of(context).colorScheme;

    return BlocProvider(
      create: (context) => RestaurantBloc(locator<RestaurantRepository>())
        ..add(FetchRestaurants()),
      child: Scaffold(
        backgroundColor: colorScheme.secondary.withOpacity(0.2),
        // NEW: The FAB is now part of the main screen stack
        floatingActionButton: CartFAB(
          onPressed: () {
            Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CartScreen())
            );
          },
        ),
        // NEW: Using CustomScrollView to orchestrate scrolling effects
        body: BlocConsumer<RestaurantBloc, RestaurantState>(
          listener: (context, state) {
            if (state is RestaurantError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.redAccent,
                ),
              );
            }
          },
          builder: (context, state) {
            return CustomScrollView(
              slivers: [
                // NEW: A modern, collapsing app bar
                SliverAppBar(
                  pinned: true,
                  floating: false,
                  expandedHeight: 200.0,
                  backgroundColor: colorScheme.surface,
                  title: const Text('Foodie'),
                  actions: [
                    IconButton(
                      icon: const Icon(CupertinoIcons.search),
                      onPressed: () { /* Search functionality */ },
                    ),
                    IconButton(
                      icon: const Icon(CupertinoIcons.heart),
                      onPressed: () { /* Favorites functionality */ },
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Image.network(
                      'https://images.pexels.com/photos/376464/pexels-photo-376464.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1',
                      fit: BoxFit.cover,
                      color: Colors.black.withOpacity(0.4),
                      colorBlendMode: BlendMode.darken,
                    ),
                    title: Text(
                      'Find your favorite food',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.white),
                    ),
                    centerTitle: true,
                    titlePadding: const EdgeInsets.only(bottom: 48), // Adjust padding
                  ),
                ),
                // NEW: Category chips section
                const _CategoryChips(),
                // NEW: Handling the body content based on BLoC state
                _buildBody(context, state),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, RestaurantState state) {
    if (state is RestaurantLoading || state is RestaurantInitial) {
      // Shimmer needs to be in a Sliver as well
      return const SliverToBoxAdapter(child: RestaurantListShimmer());
    }
    if (state is RestaurantLoaded) {
      // Using SliverList for the main content
      return SliverPadding(
        padding: const EdgeInsets.all(16.0),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
                (context, index) {
              return RestaurantCard(restaurant: state.restaurants[index]);
            },
            childCount: state.restaurants.length,
          ),
        ),
      );
    }
    if (state is RestaurantError) {
      return SliverFillRemaining( // Fills the remaining viewport
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Failed to load restaurants.', style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  context.read<RestaurantBloc>().add(FetchRestaurants());
                },
                child: const Text('Try Again'),
              )
            ],
          ),
        ),
      );
    }
    return const SliverToBoxAdapter(child: SizedBox.shrink());
  }
}

// NEW: A dedicated stateful widget for category chips
class _CategoryChips extends StatefulWidget {
  const _CategoryChips();

  @override
  State<_CategoryChips> createState() => _CategoryChipsState();
}

class _CategoryChipsState extends State<_CategoryChips> {
  final List<String> _categories = const ['All', 'North Indian', 'South Indian', 'Mughlai', 'Street Food'];
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // A sliver that adapts a normal widget into the custom scroll view
    return SliverToBoxAdapter(
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: ChoiceChip(
                label: Text(_categories[index]),
                selected: _selectedIndex == index,
                onSelected: (isSelected) {
                  if (isSelected) {
                    setState(() {
                      _selectedIndex = index;
                      // In a real app, this would trigger a BLoC event:
                      // context.read<RestaurantBloc>().add(FilterByCategory(_categories[index]));
                    });
                  }
                },
              ),
            );
          },
        ),
      ),
    );
  }
}