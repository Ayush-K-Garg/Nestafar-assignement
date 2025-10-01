import 'dart:math';
import 'package:food/data/models/cart_item.dart';
import 'package:food/data/models/menu_item.dart';
import 'package:food/data/models/restaurant.dart';
import 'package:food/data/repositories/restaurant_repository.dart';

class MockRestaurantRepository implements RestaurantRepository {
  @override
  Future<List<Restaurant>> getRestaurants() async {
    await Future.delayed(const Duration(seconds: 1));
    if (Random().nextDouble() < 0.1) {
      throw Exception("Could not connect to the server.");
    }
    return _restaurants;
  }

  @override
  Future<List<MenuItem>> getMenuForRestaurant(String restaurantId) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return _menuItems[restaurantId] ?? [];
  }

  @override
  Future<bool> placeOrder(List<CartItem> items) async {
    await Future.delayed(const Duration(seconds: 2));
    if (Random().nextDouble() < 0.15) {
      throw Exception("Payment failed. Please try again.");
    }
    return true;
  }
}

const List<Restaurant> _restaurants = [
  Restaurant(id: '1', name: 'Biryani Badshah', cuisine: 'Mughlai', imageUrl: 'https://images.pexels.com/photos/12737656/pexels-photo-12737656.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1', rating: 4.5, deliveryTime: 30),
  Restaurant(id: '2', name: 'Dosa Corner', cuisine: 'South Indian', imageUrl: 'https://images.pexels.com/photos/5560763/pexels-photo-5560763.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1', rating: 4.7, deliveryTime: 20),
  Restaurant(id: '3', name: 'Punjab Tadka', cuisine: 'North Indian', imageUrl: 'https://images.pexels.com/photos/2474661/pexels-photo-2474661.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1', rating: 4.4, deliveryTime: 35),
  Restaurant(id: '4', name: 'Mumbai Bites', cuisine: 'Street Food', imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTB93AJjEsiZTEiK4rziAAOmS4N4Irx0QYTxw&s', rating: 4.8, deliveryTime: 15),
];

final Map<String, List<MenuItem>> _menuItems = {
  '1': [
    MenuItem(id: '101', name: 'Hyderabadi Chicken Biryani', description: 'Aromatic basmati rice with spiced chicken.', price: 280, imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTPcdlgGqTXb-qtbAK_WgscTy2TimgPjzn9fw&s', isVeg: false),
    MenuItem(id: '102', name: 'Chicken 65', description: 'Spicy, deep-fried chicken appetizer.', price: 220, imageUrl: 'https://blogger.googleusercontent.com/img/b/R29vZ2xl/AVvXsEjj4IToB1rYOK7gZVizwWtX6PAJvi9oXPprDzNYG_h8RrKVvEHhqLFb_mrim2oCB4M2cDKIOxC5KyoM4NZDrQKxoI4nbXmchD1qc8wBCXgJPADhwke1ZCkWu6MLDlj8okEwOurD-PDQaZs/s2048/chicken+65+4.JPG', isVeg: false),
    MenuItem(id: '103', name: 'Mirchi ka Salan', description: 'Spicy chilli and peanut curry.', price: 150, imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRwC_JsDA_nBPdX0RVG1hQH0yTcdQ37brnODw&s', isVeg: true),
  ],
  '2': [
    MenuItem(id: '201', name: 'Masala Dosa', description: 'Crispy rice pancake with spiced potato filling.', price: 120, imageUrl: 'https://delishglobe.com/wp-content/uploads/2024/09/Masala-dosa-1.png', isVeg: true),
    MenuItem(id: '202', name: 'Idli Sambar', description: 'Steamed rice cakes served with lentil stew.', price: 90, imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQycAfCHffce6BXb4PrdLqifaFT60HKH5Fa8w&s', isVeg: true),
    MenuItem(id: '203', name: 'Medu Vada', description: 'Crispy, savory lentil doughnut.', price: 80, imageUrl: 'https://vaya.in/recipes/wp-content/uploads/2018/02/dreamstime_xs_44383666.jpg', isVeg: true),
  ],
  '3': [
    MenuItem(id: '301', name: 'Paneer Butter Masala', description: 'Cottage cheese in a rich tomato gravy.', price: 250, imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSZeR13Hw9yrUF4G17n-rqU9DDdowiuIMe70g&s', isVeg: true),
    MenuItem(id: '302', name: 'Dal Makhani', description: 'Creamy black lentils cooked overnight.', price: 200, imageUrl: 'https://www.pureindianfoods.com/cdn/shop/articles/Dal-Makhani.webp?v=1753479167', isVeg: true),
    MenuItem(id: '303', name: 'Garlic Naan', description: 'Soft flatbread with garlic and butter.', price: 60, imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSJw_X6_8uCue3rquLbZgEr0hOaHgMMFwOlog&s', isVeg: true),
  ],
  '4': [
    MenuItem(id: '401', name: 'Pav Bhaji', description: 'Spiced vegetable mash served with soft buns.', price: 110, imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRmRIpCChGhQI0knGdofxT4I7thSzBNXYuNTQ&s', isVeg: true),
    MenuItem(id: '402', name: 'Vada Pav', description: 'The classic Mumbai street food burger.', price: 40, imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQDmGkPbMl9EwqNvX6-kmJffgtRv2KMEEd9_A&s', isVeg: true),
    MenuItem(id: '403', name: 'Pani Puri', description: 'Hollow crisps filled with spiced water.', price: 60, imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSMJS3_5CJP4-dBNiBJNXv4bnEIfnsC_wIDYA&s', isVeg: true),
  ],
};