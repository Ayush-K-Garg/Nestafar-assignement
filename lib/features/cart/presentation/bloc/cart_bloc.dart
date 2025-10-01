import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:food/data/models/cart_item.dart';
import 'package:food/data/models/menu_item.dart';

// Event
abstract class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object> get props => [];
}

class AddItem extends CartEvent {
  final MenuItem item;
  const AddItem(this.item);
}

class RemoveItem extends CartEvent {
  final CartItem item;
  const RemoveItem(this.item);
}

class ClearCart extends CartEvent {}

// State
class CartState extends Equatable {
  final List<CartItem> items;
  const CartState({this.items = const []});

  double get totalPrice {
    return items.fold(0, (total, current) => total + current.totalPrice);
  }

  int get totalItems {
    return items.fold(0, (total, current) => total + current.quantity);
  }

  @override
  List<Object> get props => [items, totalPrice];
}


// BLoC
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState()) {
    on<AddItem>(_onAddItem);
    on<RemoveItem>(_onRemoveItem);
    on<ClearCart>(_onClearCart);
  }

  void _onAddItem(AddItem event, Emitter<CartState> emit) {
    final List<CartItem> updatedItems = List.from(state.items);
    final int index = updatedItems.indexWhere((item) => item.menuItem.id == event.item.id);

    if (index != -1) {
      // Item already in cart, increase quantity
      final existingItem = updatedItems[index];
      updatedItems[index] = existingItem.copyWith(quantity: existingItem.quantity + 1);
    } else {
      // Add new item
      updatedItems.add(CartItem(menuItem: event.item));
    }
    emit(CartState(items: updatedItems));
  }

  void _onRemoveItem(RemoveItem event, Emitter<CartState> emit) {
    final List<CartItem> updatedItems = List.from(state.items);
    final int index = updatedItems.indexWhere((item) => item.menuItem.id == event.item.menuItem.id);

    if (index != -1) {
      final existingItem = updatedItems[index];
      if (existingItem.quantity > 1) {
        updatedItems[index] = existingItem.copyWith(quantity: existingItem.quantity - 1);
      } else {
        updatedItems.removeAt(index);
      }
    }
    emit(CartState(items: updatedItems));
  }

  void _onClearCart(ClearCart event, Emitter<CartState> emit) {
    emit(const CartState(items: []));
  }
}