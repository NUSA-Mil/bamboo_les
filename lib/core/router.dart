import 'package:go_router/go_router.dart';

import '../models/chef_query.dart';
import '../models/dish_query.dart';
import '../screens/chefs/chef_detail_screen.dart';
import '../screens/chefs/chef_list_screen.dart';
import '../screens/dishes/dish_detail_screen.dart';
import '../screens/dishes/dish_list_screen.dart';
import '../widgets/app_scaffold.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/dishes',
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppScaffold(child: child),
      routes: [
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
              path: ':id',
              builder: (context, state) {
                final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
                return DishDetailScreen(dishId: id);
              },
            ),
          ],
        ),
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
              path: ':id',
              builder: (context, state) {
                final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
                return ChefDetailScreen(chefId: id);
              },
            ),
          ],
        ),
      ],
    ),
  ],
);