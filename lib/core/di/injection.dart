import 'package:food/data/repositories/mock_restaurant_repository.dart';
import 'package:food/data/repositories/restaurant_repository.dart';
import 'package:get_it/get_it.dart';

final locator = GetIt.instance;

void init() {
  // Repositories
  locator.registerLazySingleton<RestaurantRepository>(
        () => MockRestaurantRepository(),
  );
}