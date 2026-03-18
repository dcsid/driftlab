import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/debug/debug_screen.dart';
import '../features/home/home_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../screens/not_found_screen.dart';
import 'app_state.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final appState = ref.read(demoAppStateProvider);

  return GoRouter(
    initialLocation: '/onboarding',
    refreshListenable: appState,
    redirect: (context, state) {
      final isOnboarding = state.matchedLocation == '/onboarding';
      if (!appState.onboardingComplete && !isOnboarding) {
        return '/onboarding';
      }
      if (appState.onboardingComplete && isOnboarding) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/debug',
        builder: (context, state) => const DebugScreen(),
      ),
    ],
    errorBuilder: (context, state) => const NotFoundScreen(),
  );
});
