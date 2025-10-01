import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food/core/di/injection.dart' as di;
import 'package:food/core/theme/app_theme.dart';
import 'package:food/data/repositories/restaurant_repository.dart';
import 'package:food/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:food/features/checkout/presentation/bloc/order_bloc.dart';
import 'package:food/features/restaurant_listing/presentation/screens/restaurant_list_screen.dart';

void main() {
  di.init(); // Initialize Dependency Injection
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => CartBloc(),
        ),
        BlocProvider(
          create: (context) => OrderBloc(
            repository: di.locator<RestaurantRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Foodie',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const RestaurantListScreen(),
      ),
    );
  }
}