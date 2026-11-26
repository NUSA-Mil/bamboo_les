import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:provider/provider.dart';

import 'core/router.dart';
import 'repositories/chef_repository.dart';
import 'repositories/dish_repository.dart';
import 'repositories/in_memory_chef_repository.dart';
import 'repositories/in_memory_dish_repository.dart';
import 'state/chef_list_notifier.dart';
import 'state/dish_list_notifier.dart';

void main() {
  usePathUrlStrategy();
  runApp(const BambooForestApp());
}

class BambooForestApp extends StatelessWidget {
  const BambooForestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<DishRepository>(
          create: (_) => InMemoryDishRepository(),
        ),
        Provider<ChefRepository>(
          create: (_) => InMemoryChefRepository(),
        ),
        ChangeNotifierProvider<DishListNotifier>(
          create: (context) => DishListNotifier(
            context.read<DishRepository>(),
            context.read<ChefRepository>(),
          ),
        ),
        ChangeNotifierProvider<ChefListNotifier>(
          create: (context) => ChefListNotifier(
            context.read<ChefRepository>(),
            context.read<DishRepository>(),
          ),
        ),
      ],
      child: MaterialApp.router(
        title: 'Бамбуковый Лес — Меню китайской кухни',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2E6F40), // Нефритово-бамбуковый акцент
            brightness: Brightness.light,
          ),
        ),
        routerConfig: appRouter,
      ),
    );
  }
}