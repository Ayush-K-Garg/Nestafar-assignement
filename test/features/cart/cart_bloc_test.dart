import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:food/data/models/cart_item.dart';
import 'package:food/data/models/menu_item.dart';
import 'package:food/features/cart/presentation/bloc/cart_bloc.dart';

const mockMenuItem1 = MenuItem(id: '1', name: 'Test Food 1', description: '', price: 100, imageUrl: '', isVeg: true);
const mockMenuItem2 = MenuItem(id: '2', name: 'Test Food 2', description: '', price: 200, imageUrl: '', isVeg: false);

void main() {
  group('CartBloc', () {
    test('initial state is CartState with empty items', () {
      expect(CartBloc().state, const CartState(items: []));
    });

    blocTest<CartBloc, CartState>(
      'emits [CartState with 1 item] when AddItem is called on an empty cart.',
      build: () => CartBloc(),
      act: (bloc) => bloc.add(const AddItem(mockMenuItem1)),
      expect: () => <CartState>[
        const CartState(items: [CartItem(menuItem: mockMenuItem1, quantity: 1)])
      ],
    );

    blocTest<CartBloc, CartState>(
      'emits [CartState with incremented quantity] when AddItem is called for an existing item.',
      build: () => CartBloc(),
      seed: () => const CartState(items: [CartItem(menuItem: mockMenuItem1, quantity: 1)]),
      act: (bloc) => bloc.add(const AddItem(mockMenuItem1)),
      expect: () => <CartState>[
        const CartState(items: [CartItem(menuItem: mockMenuItem1, quantity: 2)])
      ],
    );

    blocTest<CartBloc, CartState>(
      'emits [CartState with decremented quantity] when RemoveItem is called and quantity > 1.',
      build: () => CartBloc(),
      seed: () => const CartState(items: [CartItem(menuItem: mockMenuItem1, quantity: 3)]),
      act: (bloc) => bloc.add(const RemoveItem(CartItem(menuItem: mockMenuItem1, quantity: 3))),
      expect: () => <CartState>[
        const CartState(items: [CartItem(menuItem: mockMenuItem1, quantity: 2)])
      ],
    );

    blocTest<CartBloc, CartState>(
      'emits [CartState with item removed] when RemoveItem is called and quantity is 1.',
      build: () => CartBloc(),
      seed: () => const CartState(items: [
        CartItem(menuItem: mockMenuItem1, quantity: 1),
        CartItem(menuItem: mockMenuItem2, quantity: 2),
      ]),
      act: (bloc) => bloc.add(const RemoveItem(CartItem(menuItem: mockMenuItem1, quantity: 1))),
      expect: () => <CartState>[
        const CartState(items: [CartItem(menuItem: mockMenuItem2, quantity: 2)])
      ],
    );

    blocTest<CartBloc, CartState>(
      'emits [CartState with empty items] when ClearCart is called.',
      build: () => CartBloc(),
      seed: () => const CartState(items: [
        CartItem(menuItem: mockMenuItem1, quantity: 1),
        CartItem(menuItem: mockMenuItem2, quantity: 2),
      ]),
      act: (bloc) => bloc.add(ClearCart()),
      expect: () => <CartState>[
        const CartState(items: [])
      ],
    );
  });
}