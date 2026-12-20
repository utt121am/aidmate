import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/ai_assistant/presentation/assistant_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/emergency/presentation/emergency_screen.dart';
import '../../features/first_aid/presentation/first_aid_detail_screen.dart';
import '../../features/first_aid/presentation/first_aid_list_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/hospitals/presentation/hospital_screen.dart';
import '../../features/labs/presentation/lab_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../shared/providers/app_providers.dart';
import '../widgets/app_shell.dart';

class Routes {
  const Routes._();
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const emergency = '/emergency';
  static const assistant = '/assistant';
  static const firstAid = '/first-aid';
  static const firstAidDetail = '/first-aid/:id';
  static const hospitals = '/hospitals';
  static const labs = '/labs';
  static const profile = '/profile';
  static const settings = '/settings';
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

class ShellTabTransitionTracker {
  static const List<String> tabs = [
    Routes.home,
    Routes.emergency,
    Routes.assistant,
    Routes.firstAid,
    Routes.profile,
  ];

  static int _currentIndex = 0;
  static int _direction = 1;

  static int indexForLocation(String location) {
    final idx = tabs.indexWhere((t) => location == t || location.startsWith('$t/'));
    return idx < 0 ? 0 : idx;
  }

  static void recordNavigationTo(int nextIndex) {
    if (nextIndex == _currentIndex) return;
    _direction = nextIndex > _currentIndex ? 1 : -1;
    _currentIndex = nextIndex;
  }

  static void syncWithLocation(String location) {
    final nextIndex = indexForLocation(location);
    if (nextIndex != _currentIndex) {
      _direction = nextIndex > _currentIndex ? 1 : -1;
      _currentIndex = nextIndex;
    }
  }

  static int get direction => _direction;
}

class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this._ref) {
    _ref.listen(authControllerProvider, (_, __) => notifyListeners());
    _ref.listen(onboardingSeenProvider, (_, __) => notifyListeners());
  }
  final Ref _ref;

  String? redirect(BuildContext context, GoRouterState state) {
    final auth = _ref.read(authControllerProvider);
    final seenOnboarding = _ref.read(onboardingSeenProvider);
    final isLoggedIn = auth.asData?.value != null;
    final loc = state.matchedLocation;
    final onAuth = loc == Routes.login || loc == Routes.register;
    final onSplash = loc == Routes.splash;
    final onOnboarding = loc == Routes.onboarding;

    // While auth is resolving, keep the user on stable screens to avoid
    // flashing the splash spinner during login/register actions.
    if (auth.isLoading) {
      return null;
    }

    if (!seenOnboarding) {
      return onOnboarding ? null : Routes.onboarding;
    }

    if (!isLoggedIn) {
      return onAuth ? null : Routes.login;
    }

    if (onAuth || onSplash || onOnboarding) return Routes.home;
    return null;
  }
}

final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  final notifier = RouterNotifier(ref);
  ref.onDispose(notifier.dispose);
  return notifier;
});

Page<void> _shellTabPage(GoRouterState state, Widget child) {
  ShellTabTransitionTracker.syncWithLocation(state.matchedLocation);
  final dir = ShellTabTransitionTracker.direction.toDouble();
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 360),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final enterCurve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      final exitCurve = CurvedAnimation(
        parent: secondaryAnimation,
        curve: Curves.easeInCubic,
      );
      final enterFade = CurvedAnimation(
        parent: animation,
        curve: const Interval(0.0, 0.78, curve: Curves.easeOut),
      );
      final enterSlide = Tween<Offset>(
        begin: Offset(dir * 0.14, 0),
        end: Offset.zero,
      ).animate(enterCurve);
      final enterScale = Tween<double>(begin: 0.975, end: 1.0).animate(enterCurve);

      final exitSlide = Tween<Offset>(
        begin: Offset.zero,
        end: Offset(-dir * 0.08, 0),
      ).animate(exitCurve);
      final exitFade = Tween<double>(begin: 1.0, end: 0.85).animate(exitCurve);

      return FadeTransition(
        opacity: exitFade,
        child: SlideTransition(
          position: exitSlide,
          child: FadeTransition(
            opacity: enterFade,
            child: SlideTransition(
              position: enterSlide,
              child: ScaleTransition(
                scale: enterScale,
                child: child,
              ),
            ),
          ),
        ),
      );
    },
  );
}

Page<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.985, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

Page<void> _detailPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.06, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: Routes.splash,
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: [
      GoRoute(path: Routes.splash, pageBuilder: (context, state) => _fadePage(state, const SplashScreen())),
      GoRoute(path: Routes.onboarding, pageBuilder: (context, state) => _fadePage(state, const OnboardingScreen())),
      GoRoute(path: Routes.login, pageBuilder: (context, state) => _fadePage(state, const LoginScreen())),
      GoRoute(path: Routes.register, pageBuilder: (context, state) => _detailPage(state, const RegisterScreen())),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(path: Routes.home, pageBuilder: (context, state) => _shellTabPage(state, const HomeScreen())),
          GoRoute(path: Routes.emergency, pageBuilder: (context, state) => _shellTabPage(state, const EmergencyScreen())),
          GoRoute(path: Routes.assistant, pageBuilder: (context, state) => _shellTabPage(state, const AssistantScreen())),
          GoRoute(
            path: Routes.firstAid,
            pageBuilder: (context, state) => _shellTabPage(
              state,
              FirstAidListScreen(initialCategory: state.uri.queryParameters['category']),
            ),
          ),
          GoRoute(path: Routes.profile, pageBuilder: (context, state) => _shellTabPage(state, const ProfileScreen())),
        ],
      ),
      GoRoute(
        path: Routes.firstAidDetail,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _detailPage(state, FirstAidDetailScreen(guideId: state.pathParameters['id'] ?? '')),
      ),
      GoRoute(
        path: Routes.hospitals,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _detailPage(state, const HospitalScreen()),
      ),
      GoRoute(
        path: Routes.labs,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _detailPage(state, const LabScreen()),
      ),
      GoRoute(
        path: Routes.settings,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _detailPage(state, const SettingsScreen()),
      ),
    ],
  );
});
