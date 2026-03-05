import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_strings.dart';
import '../domain/providers/language_provider.dart';
import '../presentation/screens/auth/login_screen.dart';
import '../presentation/screens/auth/register_screen.dart';
import '../presentation/screens/dashboard/dashboard_screen.dart';
import '../presentation/screens/map/farmer_map_screen.dart';
import '../presentation/screens/orders/orders_screen.dart';
import '../presentation/screens/products/add_product_screen.dart';
import '../presentation/screens/products/my_products_screen.dart';
import '../presentation/screens/profile/profile_screen.dart';
import '../presentation/screens/splash/splash_screen.dart';
import '../presentation/screens/videos/my_videos_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final auth = FirebaseAuth.instance;

  return GoRouter(
    debugLogDiagnostics: true,
    initialLocation: SplashScreen.routePath,
    refreshListenable: GoRouterRefreshStream(auth.authStateChanges()),
    redirect: (context, state) {
      final isLoggedIn = auth.currentUser != null;
      final loc = state.matchedLocation;

      final isInAuth =
          loc == LoginScreen.routePath || loc == RegisterScreen.routePath;
      final isSplash = loc == SplashScreen.routePath;

      if (!isLoggedIn && !(isInAuth || isSplash)) {
        return LoginScreen.routePath;
      }

      if (isLoggedIn && (isInAuth || isSplash)) {
        return DashboardScreen.routePath;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: SplashScreen.routePath,
        name: SplashScreen.routeName,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: LoginScreen.routePath,
        name: LoginScreen.routeName,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RegisterScreen.routePath,
        name: RegisterScreen.routeName,
        builder: (context, state) => const RegisterScreen(),
      ),

      // ── Add Product (full screen, outside shell) ──
      GoRoute(
        path: AddProductScreen.routePath,
        name: AddProductScreen.routeName,
        builder: (context, state) => const AddProductScreen(),
      ),

      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return FarmerShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: DashboardScreen.routePath,
                name: DashboardScreen.routeName,
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: OrdersScreen.routePath,
                name: OrdersScreen.routeName,
                builder: (context, state) => const OrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: MyProductsScreen.routePath,
                name: MyProductsScreen.routeName,
                builder: (context, state) => const MyProductsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: MyVideosScreen.routePath,
                name: MyVideosScreen.routeName,
                builder: (context, state) => const MyVideosScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: ProfileScreen.routePath,
                name: ProfileScreen.routeName,
                builder: (context, state) => const ProfileScreen(),
              ),
              GoRoute(
                path: FarmerMapScreen.routePath,
                name: FarmerMapScreen.routeName,
                builder: (context, state) => const FarmerMapScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class FarmerShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const FarmerShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(index),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: AppStrings.get(lang, 'nav_home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.list_alt),
            label: AppStrings.get(lang, 'nav_orders'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.spa),
            label: AppStrings.get(lang, 'nav_products'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.movie),
            label: AppStrings.get(lang, 'nav_videos'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: AppStrings.get(lang, 'nav_profile'),
          ),
        ],
      ),
    );
  }
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
