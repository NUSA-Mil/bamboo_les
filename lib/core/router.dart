import 'package:go_router/go_router.dart';

import '../models/chef_query.dart';
import '../models/club_member_query.dart';
import '../models/dish_query.dart';
import '../models/ingredient_query.dart';
import '../models/region_query.dart';
import '../screens/chefs/chef_detail_screen.dart';
import '../screens/chefs/chef_form_screen.dart';
import '../screens/chefs/chef_list_screen.dart';
import '../screens/club/club_member_detail_screen.dart';
import '../screens/club/club_member_form_screen.dart';
import '../screens/club/club_member_list_screen.dart';
import '../screens/dishes/dish_detail_screen.dart';
import '../screens/dishes/dish_form_screen.dart';
import '../screens/dishes/dish_list_screen.dart';
import '../screens/ingredients/ingredient_form_screen.dart';
import '../screens/ingredients/ingredient_list_screen.dart';
import '../screens/regions/region_form_screen.dart';
import '../screens/regions/region_list_screen.dart';
import '../widgets/app_scaffold.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/dishes',
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppScaffold(child: child),
      routes: [
        // 1. Блюда (основная сущность + N:1 + M:N)
        GoRoute(
          path: '/dishes',
          pageBuilder: (context, state) {
            final query =
                DishQuery.fromQueryParameters(state.uri.queryParameters);
            return NoTransitionPage(
              child: DishListScreen(query: query),
            );
          },
          routes: [
            GoRoute(
              path: 'new',
              builder: (context, state) => const DishFormScreen(),
            ),
            GoRoute(
              path: ':id',
              builder: (context, state) {
                final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
                return DishDetailScreen(dishId: id);
              },
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (context, state) {
                    final id =
                        int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
                    return DishFormScreen(dishId: id);
                  },
                ),
              ],
            ),
          ],
        ),

        // 2. Шеф-повара
        GoRoute(
          path: '/chefs',
          pageBuilder: (context, state) {
            final query =
                ChefQuery.fromQueryParameters(state.uri.queryParameters);
            return NoTransitionPage(
              child: ChefListScreen(query: query),
            );
          },
          routes: [
            GoRoute(
              path: 'new',
              builder: (context, state) => const ChefFormScreen(),
            ),
            GoRoute(
              path: ':id',
              builder: (context, state) {
                final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
                return ChefDetailScreen(chefId: id);
              },
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (context, state) {
                    final id =
                        int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
                    return ChefFormScreen(chefId: id);
                  },
                ),
              ],
            ),
          ],
        ),

        // 3. Регионы кухни (справочник)
        GoRoute(
          path: '/regions',
          pageBuilder: (context, state) {
            final query =
                RegionQuery.fromQueryParameters(state.uri.queryParameters);
            return NoTransitionPage(
              child: RegionListScreen(query: query),
            );
          },
          routes: [
            GoRoute(
              path: 'new',
              builder: (context, state) => const RegionFormScreen(),
            ),
            GoRoute(
              path: ':id/edit',
              builder: (context, state) {
                final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
                return RegionFormScreen(regionId: id);
              },
            ),
          ],
        ),

        // 4. Ингредиенты (справочник для техкарт M:N)
        GoRoute(
          path: '/ingredients',
          pageBuilder: (context, state) {
            final query =
                IngredientQuery.fromQueryParameters(state.uri.queryParameters);
            return NoTransitionPage(
              child: IngredientListScreen(query: query),
            );
          },
          routes: [
            GoRoute(
              path: 'new',
              builder: (context, state) => const IngredientFormScreen(),
            ),
            GoRoute(
              path: ':id/edit',
              builder: (context, state) {
                final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
                return IngredientFormScreen(ingredientId: id);
              },
            ),
          ],
        ),

        // 5. Закрытый клуб Costco-формата (связь 1:1 с ClubCard)
        GoRoute(
          path: '/club',
          pageBuilder: (context, state) {
            final query =
                ClubMemberQuery.fromQueryParameters(state.uri.queryParameters);
            return NoTransitionPage(
              child: ClubMemberListScreen(query: query),
            );
          },
          routes: [
            GoRoute(
              path: 'new',
              builder: (context, state) => const ClubMemberFormScreen(),
            ),
            GoRoute(
              path: ':id',
              builder: (context, state) {
                final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
                return ClubMemberDetailScreen(memberId: id);
              },
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (context, state) {
                    final id =
                        int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
                    return ClubMemberFormScreen(memberId: id);
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);