import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/country.dart';
import '../providers/countries_provider.dart';
import 'country_load_error.dart';

class CountryDataPage extends ConsumerWidget {
  final Widget Function(List<Country>) builder;
  const CountryDataPage({super.key, required this.builder});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(countriesProvider).when(
      data: (items) => items.isEmpty
          ? Scaffold(appBar: AppBar(title: const Text('World Passport')), body: const Center(child: Text('No countries available')))
          : builder(items),
      loading: () => Scaffold(appBar: AppBar(title: const Text('World Passport')), body: const Center(child: CircularProgressIndicator())),
      error: (error, stack) => Scaffold(appBar: AppBar(title: const Text('World Passport')), body: CountryLoadError(error: error, onRetry: () => ref.invalidate(countriesProvider))),
    );
  }
}
