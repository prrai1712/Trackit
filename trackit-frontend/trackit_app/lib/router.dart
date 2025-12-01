// lib/router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/splash/splash_page.dart';
import 'screens/auth/login_page.dart';
import 'screens/auth/signup_page.dart';
import 'screens/home/home_page.dart';
import 'screens/entries/entry_detail_page.dart';
import 'screens/dashboard/dashboard_page.dart';
import 'screens/repayment/repayment_page.dart';

final GoRouter router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/signup', builder: (_, __) => const SignupPage()),

    GoRoute(path: '/home', builder: (_, __) => const HomePage()),
    GoRoute(
      path: '/entry/:entryId',
      builder: (context, state) {
        return EntryDetailPage(entryId: state.pathParameters["entryId"]!);
      },
    ),
    GoRoute(path: '/dashboard', builder: (_, __) => const DashboardPage()),
    GoRoute(path: '/repayment', builder: (_, __) => const RepaymentPage()),
  ],
);
