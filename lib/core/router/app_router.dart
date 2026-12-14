import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../features/account/presentation/account_page.dart';
import '../../features/account/presentation/auth_page.dart';
import '../../features/account/presentation/guest_data_link_prompt.dart';
import '../../features/account/presentation/privacy_policy_page.dart';
import '../../features/account/presentation/welcome_page.dart';
import '../providers.dart';
import '../theme/app_theme.dart';
import '../../features/calculator/presentation/calculator_page.dart';
import '../../features/library/presentation/library_browser_page.dart';
import '../../features/library/presentation/library_page.dart';
import '../../features/library/presentation/recipe_edit_page.dart';
import '../../features/library/presentation/recipe_detail_page.dart';
import '../../features/calculator/presentation/recipe_registration_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider);
  final router = GoRouter(
    initialLocation:
        preferences.getBool('onboardingComplete') == true ||
            FirebaseAuth.instance.currentUser != null
        ? '/calculator'
        : '/welcome',
    routes: [
      GoRoute(path: '/', redirect: (context, state) => '/welcome'),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: '/auth/sign-in',
        builder: (context, state) => const AuthPage(createAccount: false),
      ),
      GoRoute(
        path: '/auth/sign-up',
        builder: (context, state) => const AuthPage(createAccount: true),
      ),
      GoRoute(
        path: '/privacy',
        builder: (context, state) => const PrivacyPolicyPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppNavigationShell(child: child),
        routes: [
          GoRoute(
            path: '/calculator',
            builder: (context, state) => const CalculatorPage(),
          ),
          GoRoute(
            path: '/library',
            builder: (context, state) => const LibraryPage(),
          ),
          GoRoute(
            path: '/account',
            builder: (context, state) => const AccountPage(),
          ),
          GoRoute(
            path: '/collection/:id',
            builder: (context, state) => LibraryBrowserPage(
              initialCollectionId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: '/recipe/:id/edit',
            builder: (context, state) =>
                RecipeEditPage(recipeId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/recipe/:id',
            builder: (context, state) =>
                RecipeDetailPage(recipeId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/calculator/save/:id',
            builder: (context, state) => RecipeRegistrationPage(
              calculationId: state.pathParameters['id']!,
            ),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class AppNavigationShell extends ConsumerStatefulWidget {
  const AppNavigationShell({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppNavigationShell> createState() => _AppNavigationShellState();
}

class _AppNavigationShellState extends ConsumerState<AppNavigationShell> {
  String? _currentPath;
  bool? _screenShouldStayAwake;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final path = GoRouterState.of(context).uri.path;
    if (_currentPath == path) return;
    _currentPath = path;
    final shouldStayAwake =
        path.startsWith('/calculator') || path.startsWith('/recipe/');
    if (_screenShouldStayAwake != shouldStayAwake) {
      _screenShouldStayAwake = shouldStayAwake;
      unawaited(WakelockPlus.toggle(enable: shouldStayAwake));
    }
  }

  @override
  void dispose() {
    unawaited(WakelockPlus.disable());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authStateProvider, (previous, next) {
      final user = next.asData?.value;
      if (user == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(
            GuestDataLinkPrompt.offer(
              context,
              user.uid,
              ref.read(appDatabaseProvider),
              onLinked: () =>
                  ref.read(offlineSyncCoordinatorProvider).synchronize(),
            ),
          );
        }
      });
    });
    final path = GoRouterState.of(context).uri.path;
    final selectedIndex = path == '/account'
        ? 2
        : path == '/library' ||
              path.startsWith('/collection/') ||
              path.startsWith('/recipe/')
        ? 1
        : 0;
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: AppTheme.colorsOf(context).border, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            switch (index) {
              case 0:
                context.go('/calculator');
                break;
              case 1:
                context.go('/library');
                break;
              case 2:
                context.go('/account');
                break;
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.calculate_outlined),
              selectedIcon: Icon(Icons.calculate),
              label: 'Calculadora',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Librería',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Cuenta',
            ),
          ],
        ),
      ),
    );
  }
}
