import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:food/data/repositories/restaurant_repository.dart';
import 'package:food/features/checkout/presentation/bloc/order_bloc.dart';

class MockRestaurantRepository extends Mock implements RestaurantRepository {}

void main() {
  late MockRestaurantRepository mockRestaurantRepository;
  late OrderBloc orderBloc;

  setUp(() {
    mockRestaurantRepository = MockRestaurantRepository();
    orderBloc = OrderBloc(repository: mockRestaurantRepository);
  });

  group('OrderBloc', () {
    test('initial state is OrderInitial', () {
      expect(orderBloc.state, OrderInitial());
    });

    blocTest<OrderBloc, OrderState>(
      'emits [OrderPlacing, OrderSuccess] when PlaceOrder is added and succeeds.',
      build: () {
        when(() => mockRestaurantRepository.placeOrder(any())).thenAnswer((_) async => true);
        return orderBloc;
      },
      act: (bloc) => bloc.add(const PlaceOrder([])),
      expect: () => <OrderState>[
        OrderPlacing(),
        OrderSuccess(),
      ],
    );

    blocTest<OrderBloc, OrderState>(
      'emits [OrderPlacing, OrderFailure] when PlaceOrder fails.',
      build: () {
        when(() => mockRestaurantRepository.placeOrder(any())).thenThrow(Exception('Payment failed'));
        return orderBloc;
      },
      act: (bloc) => bloc.add(const PlaceOrder([])),
      expect: () => <OrderState>[
        OrderPlacing(),
        const OrderFailure('Payment failed'),
      ],
    );
  });
}