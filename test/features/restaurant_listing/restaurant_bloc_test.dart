import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:food/data/models/restaurant.dart';
import 'package:food/data/repositories/restaurant_repository.dart';
import 'package:food/features/restaurant_listing/presentation/bloc/restaurant_bloc.dart';

class MockRestaurantRepository extends Mock implements RestaurantRepository {}

void main() {
  late MockRestaurantRepository mockRestaurantRepository;
  late RestaurantBloc restaurantBloc;

  setUp(() {
    mockRestaurantRepository = MockRestaurantRepository();
    restaurantBloc = RestaurantBloc(mockRestaurantRepository);
  });

  const tRestaurant = Restaurant(id: '1', name: 'Test Cafe', cuisine: 'Italian', imageUrl: '', rating: 4.5, deliveryTime: 30);

  group('RestaurantBloc', () {
    test('initial state is RestaurantInitial', () {
      expect(restaurantBloc.state, RestaurantInitial());
    });

    blocTest<RestaurantBloc, RestaurantState>(
      'emits [RestaurantLoading, RestaurantLoaded] when FetchRestaurants is added and succeeds.',
      build: () {
        when(() => mockRestaurantRepository.getRestaurants())
            .thenAnswer((_) async => [tRestaurant]);
        return restaurantBloc;
      },
      act: (bloc) => bloc.add(FetchRestaurants()),
      expect: () => <RestaurantState>[
        RestaurantLoading(),
        const RestaurantLoaded([tRestaurant]),
      ],
    );

    blocTest<RestaurantBloc, RestaurantState>(
      'emits [RestaurantLoading, RestaurantError] when FetchRestaurants fails.',
      build: () {
        when(() => mockRestaurantRepository.getRestaurants())
            .thenThrow(Exception('Failed to fetch'));
        return restaurantBloc;
      },
      act: (bloc) => bloc.add(FetchRestaurants()),
      expect: () => <RestaurantState>[
        RestaurantLoading(),
        const RestaurantError('Failed to fetch'),
      ],
    );
  });
}