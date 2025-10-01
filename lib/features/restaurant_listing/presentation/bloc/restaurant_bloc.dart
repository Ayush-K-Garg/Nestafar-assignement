import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:food/data/models/restaurant.dart';
import 'package:food/data/repositories/restaurant_repository.dart';

// Event
abstract class RestaurantEvent extends Equatable {
  const RestaurantEvent();
  @override
  List<Object> get props => [];
}

class FetchRestaurants extends RestaurantEvent {}

// State
abstract class RestaurantState extends Equatable {
  const RestaurantState();
  @override
  List<Object> get props => [];
}

class RestaurantInitial extends RestaurantState {}
class RestaurantLoading extends RestaurantState {}
class RestaurantLoaded extends RestaurantState {
  final List<Restaurant> restaurants;
  const RestaurantLoaded(this.restaurants);
}
class RestaurantError extends RestaurantState {
  final String message;
  const RestaurantError(this.message);
}

// BLoC
class RestaurantBloc extends Bloc<RestaurantEvent, RestaurantState> {
  final RestaurantRepository _repository;

  RestaurantBloc(this._repository) : super(RestaurantInitial()) {
    on<FetchRestaurants>((event, emit) async {
      emit(RestaurantLoading());
      try {
        final restaurants = await _repository.getRestaurants();
        emit(RestaurantLoaded(restaurants));
      } catch (e) {
        emit(RestaurantError(e.toString().replaceAll('Exception: ', '')));
      }
    });
  }
}