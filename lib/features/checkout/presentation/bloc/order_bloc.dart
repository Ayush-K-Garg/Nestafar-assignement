import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:food/data/models/cart_item.dart';
import 'package:food/data/repositories/restaurant_repository.dart';

// Event
abstract class OrderEvent extends Equatable {
  const OrderEvent();
  @override
  List<Object> get props => [];
}

class PlaceOrder extends OrderEvent {
  final List<CartItem> items;
  const PlaceOrder(this.items);
}

// State
abstract class OrderState extends Equatable {
  const OrderState();
  @override
  List<Object> get props => [];
}

class OrderInitial extends OrderState {}
class OrderPlacing extends OrderState {}
class OrderSuccess extends OrderState {}
class OrderFailure extends OrderState {
  final String message;
  const OrderFailure(this.message);
}

// BLoC
class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final RestaurantRepository _repository;

  OrderBloc({required RestaurantRepository repository})
      : _repository = repository,
        super(OrderInitial()) {
    on<PlaceOrder>((event, emit) async {
      emit(OrderPlacing());
      try {
        final success = await _repository.placeOrder(event.items);
        if (success) {
          emit(OrderSuccess());
        } else {
          emit(const OrderFailure('Something went wrong. Please try again.'));
        }
      } catch (e) {
        emit(OrderFailure(e.toString().replaceAll('Exception: ', '')));
      }
    });
  }
}