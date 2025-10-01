import 'package:food/data/models/cart_item.dart';
import 'package:food/data/models/menu_item.dart';
import 'package:food/data/models/restaurant.dart';

abstract class RestaurantRepository {
  Future<List<Restaurant>> getRestaurants();
  Future<List<MenuItem>> getMenuForRestaurant(String restaurantId);
  Future<bool> placeOrder(List<CartItem> items);
}