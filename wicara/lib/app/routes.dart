import 'package:go_router/go_router.dart';

import '../features/back_stage/dashboard_screen.dart';
import '../features/back_stage/parental_gate_screen.dart';
import '../features/front_stage/graceful_exit_screen.dart';
import '../features/front_stage/syllable_drill_screen.dart';
import '../features/front_stage/therapy_screen.dart';
import '../features/intergenerational_handoff/handoff_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/splash/splash_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (_, __) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (_, __) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/therapy',
      builder: (_, __) => const TherapyScreen(),
    ),
    GoRoute(
      path: '/drill',
      builder: (_, __) => const SyllableDrillScreen(),
    ),
    GoRoute(
      path: '/graceful-exit',
      builder: (ctx, state) {
        final reason = state.uri.queryParameters['reason'] ?? 'sos';
        return GracefulExitScreen(reason: reason);
      },
    ),
    GoRoute(
      path: '/handoff',
      builder: (_, __) => const HandoffScreen(),
    ),
    GoRoute(
      path: '/parental-gate',
      builder: (_, __) => const ParentalGateScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (_, __) => const DashboardScreen(),
    ),
  ],
);
