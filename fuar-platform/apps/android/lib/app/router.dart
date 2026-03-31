import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/explore/presentation/explore_screen.dart';
import '../features/search/presentation/search_screen.dart';
import '../features/favorites/presentation/favorites_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/fair_detail/presentation/fair_detail_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/account/presentation/account_screen.dart';
import '../features/recommendations/presentation/recommendations_screen.dart';
import '../shared/widgets/main_scaffold.dart';

// Router provider
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/explore',
    debugLogDiagnostics: true,

    // Redirect logic for auth
    redirect: (context, state) {
      final session = Supabase.instance.client.auth.currentSession;
      final isLoggedIn = session != null;
      final isAuthRoute = state.matchedLocation == '/login';

      // Protected routes that require auth
      final protectedRoutes = [
        '/favorites',
        '/profile',
        '/account',
        '/recommendations'
      ];
      final isProtectedRoute = protectedRoutes.any(
        (route) => state.matchedLocation.startsWith(route),
      );

      if (isProtectedRoute && !isLoggedIn) {
        return '/login?redirect=${state.matchedLocation}';
      }

      if (isAuthRoute && isLoggedIn) {
        return '/explore';
      }

      return null;
    },

    // Routes - All main routes inside ShellRoute for persistent bottom nav
    routes: [
      // Auth routes (outside shell - no bottom nav)
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),

      // Main app with bottom navigation - ALL screens inside shell
      ShellRoute(
        builder: (context, state, child) => MainScaffold(child: child),
        routes: [
          // Tab routes
          GoRoute(
            path: '/explore',
            name: 'explore',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ExploreScreen(),
            ),
          ),
          GoRoute(
            path: '/search',
            name: 'search',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SearchScreen(),
            ),
          ),
          GoRoute(
            path: '/favorites',
            name: 'favorites',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: FavoritesScreen(),
            ),
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),
          // Detail routes - inside shell for bottom nav
          GoRoute(
            path: '/fair/:slug',
            name: 'fairDetail',
            builder: (context, state) {
              final slug = state.pathParameters['slug']!;
              return FairDetailScreen(slug: slug);
            },
          ),
          // Settings & Account routes - inside shell
          GoRoute(
            path: '/settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
          GoRoute(
            path: '/account',
            name: 'account',
            builder: (context, state) => const AccountScreen(),
          ),
          // AI Recommendations route - inside shell
          GoRoute(
            path: '/recommendations',
            name: 'recommendations',
            builder: (context, state) => const RecommendationsScreen(),
          ),
        ],
      ),
    ],

    // Error handling
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Sayfa bulunamadı',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(state.error?.message ?? 'Bilinmeyen hata'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/explore'),
              child: const Text('Ana Sayfaya Dön'),
            ),
          ],
        ),
      ),
    ),
  );
});
