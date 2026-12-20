import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/app_state.dart';
import 'theme/app_theme.dart';
import 'navigation/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  prefs = await SharedPreferences.getInstance();

  appTheme = ValueNotifier(
    (prefs.getBool('dark_mode') ?? false) ? ThemeMode.dark : ThemeMode.light,
  );
  signedIn = ValueNotifier(prefs.getBool('remember_login') ?? false);
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appTheme,
      builder: (context, mode, child) {
        return MaterialApp.router(
          title: 'World Passport',
          debugShowCheckedModeBanner: false,
          routerConfig: appRouter,
          themeMode: mode,
          theme: buildAppTheme(Brightness.light),
          darkTheme: buildAppTheme(Brightness.dark),
        );
      },
    );
  }
}
