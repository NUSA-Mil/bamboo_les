import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:provider/provider.dart';

import 'core/router.dart';
import 'repositories/chef_repository.dart';
import 'repositories/club_member_repository.dart';
import 'repositories/dish_repository.dart';
import 'repositories/in_memory_chef_repository.dart';
import 'repositories/in_memory_club_member_repository.dart';
import 'repositories/in_memory_dish_repository.dart';
import 'repositories/in_memory_ingredient_repository.dart';
import 'repositories/in_memory_region_repository.dart';
import 'repositories/ingredient_repository.dart';
import 'repositories/region_repository.dart';
import 'state/chef_list_notifier.dart';
import 'state/club_member_list_notifier.dart';
import 'state/dish_list_notifier.dart';
import 'state/ingredient_list_notifier.dart';
import 'state/region_list_notifier.dart';

void main() {
  usePathUrlStrategy();
  runApp(const BambooForestApp());
}

class BambooForestApp extends StatefulWidget {
  const BambooForestApp({super.key});

  @override
  State<BambooForestApp> createState() => _BambooForestAppState();
}

class _BambooForestAppState extends State<BambooForestApp> {
  late final RegionRepository _regionRepo;
  late final DishRepository _dishRepo;
  late final ChefRepository _chefRepo;
  late final IngredientRepository _ingredientRepo;
  late final ClubMemberRepository _clubRepo;

  @override
  void initState() {
    super.initState();
    _regionRepo = InMemoryRegionRepository(
      dishesProvider: () => _dishRepo.getAllSync(),
      chefsProvider: () => _chefRepo.getAllSync(),
    );
    _dishRepo = InMemoryDishRepository(_regionRepo);
    _chefRepo = InMemoryChefRepository(
      dishesProvider: () => _dishRepo.getAllSync(),
    );
    _ingredientRepo = InMemoryIngredientRepository(
      dishesProvider: () => _dishRepo.getAllSync(),
    );
    _clubRepo = InMemoryClubMemberRepository();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<RegionRepository>.value(value: _regionRepo),
        Provider<DishRepository>.value(value: _dishRepo),
        Provider<ChefRepository>.value(value: _chefRepo),
        Provider<IngredientRepository>.value(value: _ingredientRepo),
        Provider<ClubMemberRepository>.value(value: _clubRepo),
        ChangeNotifierProvider<DishListNotifier>(
          create: (_) => DishListNotifier(_dishRepo, _chefRepo),
        ),
        ChangeNotifierProvider<ChefListNotifier>(
          create: (_) => ChefListNotifier(_chefRepo, _dishRepo),
        ),
        ChangeNotifierProvider<RegionListNotifier>(
          create: (_) => RegionListNotifier(_regionRepo),
        ),
        ChangeNotifierProvider<IngredientListNotifier>(
          create: (_) => IngredientListNotifier(_ingredientRepo),
        ),
        ChangeNotifierProvider<ClubMemberListNotifier>(
          create: (_) => ClubMemberListNotifier(_clubRepo, _regionRepo),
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