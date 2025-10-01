import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food/features/cart/presentation/bloc/cart_bloc.dart';

class CartFAB extends StatelessWidget {
  final VoidCallback onPressed;
  const CartFAB({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        if (state.items.isEmpty) {
          return const SizedBox.shrink();
        }
        return FloatingActionButton.extended(
          onPressed: onPressed,
          icon: const Icon(CupertinoIcons.cart),
          label: Text('View Cart (${state.totalItems})'),
        );
      },
    );
  }
}