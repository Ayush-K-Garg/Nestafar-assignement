import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:food/data/models/menu_item.dart';
import 'package:food/data/repositories/restaurant_repository.dart';

// Event
abstract class MenuEvent extends Equatable {
  const MenuEvent();
  @override
  List<Object> get props => [];
}

class FetchMenu extends MenuEvent {
  final String restaurantId;
  const FetchMenu(this.restaurantId);
}

// State
abstract class MenuState extends Equatable {
  const MenuState();
  @override
  List<Object> get props => [];
}

class MenuInitial extends MenuState {}
class MenuLoading extends MenuState {}
class MenuLoaded extends MenuState {
  final List<MenuItem> menuItems;
  const MenuLoaded(this.menuItems);
}
class MenuError extends MenuState {
  final String message;
  const MenuError(this.message);
}

// BLoC
class MenuBloc extends Bloc<MenuEvent, MenuState> {
  final RestaurantRepository _repository;

  MenuBloc(this._repository) : super(MenuInitial()) {
    on<FetchMenu>((event, emit) async {
      emit(MenuLoading());
      try {
        final menu = await _repository.getMenuForRestaurant(event.restaurantId);
        emit(MenuLoaded(menu));
      } catch (e) {
        emit(MenuError(e.toString().replaceAll('Exception: ', '')));
      }
    });
  }
}