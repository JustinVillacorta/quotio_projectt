import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'firebase_options.dart';

import 'core/core.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/signup_page.dart';
import 'features/auth/presentation/providers/auth_providers.dart';
import 'features/debug/debug_page.dart';
import 'features/home/presentation/pages/dashboard_page.dart';
import 'features/templates/presentation/pages/templates_page.dart';
import 'features/clients/presentation/pages/clients_page.dart';
import 'features/quotes/presentation/pages/quotes_page.dart';
import 'features/themes/presentation/pages/themes_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase with proper configuration
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const ProviderScope(child: QuotioApp()));
}

class QuotioApp extends ConsumerWidget {
  const QuotioApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Quotio - Quote Generator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: _getRouter(ref),
    );
  }
}

GoRouter _getRouter(WidgetRef ref) {
  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final user = ref.read(currentUserProvider).value;
      final isLoggedIn = user != null;
      final isLoginPage = state.matchedLocation == '/login';
      final isSignupPage = state.matchedLocation == '/signup';

      // If not logged in and not on auth pages, redirect to login
      if (!isLoggedIn && !isLoginPage && !isSignupPage) {
        return '/login';
      }

      // If logged in and on auth pages, redirect to dashboard
      if (isLoggedIn && (isLoginPage || isSignupPage)) {
        return '/dashboard';
      }

      return null; // No redirect needed
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignUpPage(),
      ),
      GoRoute(
        path: '/debug',
        builder: (context, state) => const DebugPage(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: '/templates',
        builder: (context, state) => const TemplatesPage(),
      ),
      GoRoute(
        path: '/clients',
        builder: (context, state) => const ClientsPage(),
      ),
      GoRoute(
        path: '/quotes',
        builder: (context, state) => const QuotesPage(),
      ),
      GoRoute(
        path: '/themes',
        builder: (context, state) => const ThemesPage(),
      ),
    ],
  );
}
