import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:food/features/checkout/presentation/bloc/order_bloc.dart';
import 'package:food/features/checkout/presentation/screens/order_confirmation_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const double deliveryFee = 30.0; // Mock delivery fee

    return Scaffold(
      body: BlocConsumer<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is OrderSuccess) {
            context.read<CartBloc>().add(ClearCart());
            Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const OrderConfirmationScreen()),
                    (route) => route.isFirst);
          }
          if (state is OrderFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.redAccent,
              ),
            );
          }
        },
        builder: (context, orderState) {
          return BlocBuilder<CartBloc, CartState>(
            builder: (context, cartState) {
              if (cartState.items.isEmpty) {
                // NEW: Enhanced empty cart view
                return _EmptyCartView();
              }

              final grandTotal = cartState.totalPrice + deliveryFee;

              // NEW: Using CustomScrollView for a consistent feel
              return CustomScrollView(
                slivers: [
                  SliverAppBar(
                    title: const Text('Your Cart'),
                    pinned: true,
                  ),
                  // NEW: Section for cart items
                  SliverPadding(
                    padding: const EdgeInsets.all(16.0),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          final item = cartState.items[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8.0),
                                child: Image.network(item.menuItem.imageUrl,
                                    width: 60, height: 60, fit: BoxFit.cover),
                              ),
                              title: Text(item.menuItem.name, style: textTheme.titleMedium),
                              subtitle: Text(
                                  '₹${item.menuItem.price.toStringAsFixed(0)}', // Correct currency
                                  style: textTheme.bodyMedium),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                      onPressed: () => context
                                          .read<CartBloc>()
                                          .add(RemoveItem(item)),
                                      icon: const Icon(CupertinoIcons.minus_circle)),
                                  Text(item.quantity.toString(),
                                      style: textTheme.titleMedium),
                                  IconButton(
                                      onPressed: () => context
                                          .read<CartBloc>()
                                          .add(AddItem(item.menuItem)),
                                      icon: const Icon(CupertinoIcons.plus_circle)),
                                ],
                              ),
                            ),
                          );
                        },
                        childCount: cartState.items.length,
                      ),
                    ),
                  ),
                  // NEW: "Apply Coupon" button
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Card(
                        child: ListTile(
                          leading: const Icon(CupertinoIcons.ticket, color: Colors.green),
                          title: const Text('Apply Coupon'),
                          trailing: const Icon(Icons.arrow_forward_ios),
                          onTap: () { /* Coupon screen navigation */ },
                        ),
                      ),
                    ),
                  ),
                  // NEW: Detailed bill summary
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Bill Details', style: textTheme.titleLarge),
                              const SizedBox(height: 16),
                              _BillRow(
                                  label: 'Item Total',
                                  amount: cartState.totalPrice,
                                  style: textTheme.bodyLarge),
                              const SizedBox(height: 8),
                              _BillRow(
                                  label: 'Delivery Fee',
                                  amount: deliveryFee,
                                  style: textTheme.bodyLarge),
                              const Divider(height: 24),
                              _BillRow(
                                  label: 'Grand Total',
                                  amount: grandTotal,
                                  style: textTheme.titleMedium),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Spacer to push the final button to the bottom if content is short
                  const SliverFillRemaining(hasScrollBody: false),
                ],
              );
            },
          );
        },
      ),
      // NEW: Bottom navigation bar for the "Place Order" button
      bottomNavigationBar: BlocBuilder<CartBloc, CartState>(
        builder: (context, cartState) {
          if (cartState.items.isEmpty) return const SizedBox.shrink();
          final grandTotal = cartState.totalPrice + deliveryFee;
          return BlocBuilder<OrderBloc, OrderState>(
            builder: (context, orderState) {
              return Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -5))
                  ],
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('₹${grandTotal.toStringAsFixed(0)}', style: textTheme.headlineSmall),
                        Text('VIEW DETAILED BILL', style: textTheme.bodySmall?.copyWith(color: Theme.of(context).primaryColor)),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: orderState is OrderPlacing
                          ? null
                          : () => context.read<OrderBloc>().add(PlaceOrder(cartState.items)),
                      child: orderState is OrderPlacing
                          ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(color: Colors.white))
                          : const Text('Place Order'),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// NEW: Helper widget for bill rows
class _BillRow extends StatelessWidget {
  const _BillRow({required this.label, required this.amount, this.style});
  final String label;
  final double amount;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text('₹${amount.toStringAsFixed(0)}', style: style),
      ],
    );
  }
}

// NEW: Helper widget for the empty cart view
class _EmptyCartView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(CupertinoIcons.shopping_cart, size: 100, color: Colors.grey),
          const SizedBox(height: 24),
          Text('Your Cart is Empty', style: textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Looks like you haven\'t added\nanything to your cart yet.',
            style: textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Browse Restaurants'),
          )
        ],
      ),
    );
  }
}