import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_state.dart';
import '../models/country.dart';

final stampsProvider = NotifierProvider<StampsNotifier, List<String>>(
  StampsNotifier.new,
);

class StampsNotifier extends Notifier<List<String>> {
  bool saving = false;
  @override
  List<String> build() => prefs.getStringList('passport_stamps') ?? [];
  Future<bool> collect(Country country) async {
    if (saving || country.code.isEmpty || state.contains(country.code)) {
      return false;
    }
    saving = true;
    try {
      final next = [...state, country.code];
      final saved = await prefs.setStringList('passport_stamps', next);
      if (!saved) throw StateError('Could not save stamp');
      state = next;
      return true;
    } finally {
      saving = false;
    }
  }
}
