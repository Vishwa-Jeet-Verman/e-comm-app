import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/pages.dart';
import '../widgets/app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (context, state) => const DashboardScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/buy', builder: (context, state) => const BuyMobileScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/sell', builder: (context, state) => const SellMobileScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/wishlist', builder: (context, state) => const WishlistScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/cart', builder: (context, state) => const CartScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/wallet', builder: (context, state) => const WalletScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/orders', builder: (context, state) => const OrderHistoryScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen())]),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/listing/:listingId',
        builder: (context, state) => ListingDetailScreen(listingId: state.pathParameters['listingId']!),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/checkout/:listingId',
        builder: (context, state) => CheckoutScreen(listingId: state.pathParameters['listingId']!),
      ),
    ],
  );
});