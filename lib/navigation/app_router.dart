import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../providers/app_state.dart';
import '../models/country.dart';
import '../screens/login_page.dart';
import '../screens/home_page.dart';
import '../screens/passport_page.dart';
import '../screens/achievements_page.dart';
import '../screens/flag_quiz_page.dart';
import '../screens/country_details_page.dart';
import '../widgets/country_data_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  refreshListenable: signedIn,
  redirect: (context, state) {
    final login = state.uri.path == '/';

    if (!signedIn.value && !login) return '/';
    if (signedIn.value && login) return '/home';

    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (_, _) => const LoginPage()),
    GoRoute(path: '/home', builder: (_, _) => const HomePage()),
    GoRoute(path: '/passport', builder: (_, _) => const PassportPage()),
    GoRoute(
      path: '/achievements',
      builder: (_, _) => const AchievementsPage(),
    ),
    GoRoute(
      path: '/quiz',
      builder: (_, _) =>
          CountryDataPage(builder: (items) => FlagQuizPage(countries: items)),
    ),
    GoRoute(
      path: '/country/:code',
      builder: (_, state) {
        final extra = state.extra;
        if (extra is Country && extra.code == state.pathParameters['code']) {
          return CountryDetailsPage(country: extra);
        }
        return CountryDataPage(
        builder: (items) {
          for (final country in items) {
            if (country.code == state.pathParameters['code']) {
              return CountryDetailsPage(country: country);
            }
          }

          return Scaffold(
            appBar: AppBar(title: const Text('Country')),
            body: const Center(child: Text('Country not found')),
          );
        },
        );
      },
    ),
  ],
);
