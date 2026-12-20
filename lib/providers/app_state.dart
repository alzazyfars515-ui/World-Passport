import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

late final SharedPreferences prefs;
late final ValueNotifier<bool> signedIn;
late final ValueNotifier<ThemeMode> appTheme;

Future<void> toggleTheme(BuildContext context) async {
  final dark = appTheme.value != ThemeMode.dark;

  try {
    final ok = await prefs.setBool('dark_mode', dark);
    if (!ok) throw StateError('Save failed');

    appTheme.value = dark ? ThemeMode.dark : ThemeMode.light;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Could not save theme')));
    }
  }
}
Future<void> logoutDemo(BuildContext context) async {
  try {
    final ok = await prefs.setBool('remember_login', false);
    if (!ok) throw StateError('Logout failed');

    signedIn.value = false;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Could not log out')));
    }
  }
}
