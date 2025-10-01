import 'package:equatable/equatable.dart';

class Restaurant extends Equatable {
  final String id;
  final String name;
  final String cuisine;
  final String imageUrl;
  final double rating;
  final int deliveryTime; // in minutes

  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.imageUrl,
    required this.rating,
    required this.deliveryTime,
  });

  @override
  List<Object> get props => [id, name, cuisine, imageUrl, rating, deliveryTime];
}