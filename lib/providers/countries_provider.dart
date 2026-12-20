import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/country.dart';
import '../services/countries_service.dart';

final countriesServiceProvider = Provider<CountriesService>((ref) {
  final service = CountriesService();
  ref.onDispose(service.close);
  return service;
});

// The map, quiz, passport, search and deep links may need the whole catalogue.
final countriesProvider = FutureProvider<List<Country>>((ref) {
  return ref.watch(countriesServiceProvider).fetchAll();
});

class CountryCatalogue {
  final List<Country> countries;
  final int nextOffset;
  final bool hasMore;
  final bool loadingMore;
  final Object? error;

  const CountryCatalogue({
    required this.countries, required this.nextOffset, required this.hasMore,
    this.loadingMore = false, this.error,
  });

  factory CountryCatalogue.first(CountryPage page) => CountryCatalogue(
    countries: page.countries, nextOffset: page.nextOffset, hasMore: page.hasMore,
  );
}

final catalogueProvider = AsyncNotifierProvider<CatalogueNotifier, CountryCatalogue>(
  CatalogueNotifier.new,
);

class CatalogueNotifier extends AsyncNotifier<CountryCatalogue> {
  @override
  Future<CountryCatalogue> build() async {
    final service = ref.watch(countriesServiceProvider);
    return CountryCatalogue.first(await service.fetchPage(0));
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(CountryCatalogue(
      countries: current.countries, nextOffset: current.nextOffset,
      hasMore: current.hasMore, loadingMore: true,
    ));
    try {
      final service = ref.read(countriesServiceProvider);
      final page = await service.fetchPage(current.nextOffset);
      final merged = <String, Country>{
        for (final country in current.countries) country.code: country,
        for (final country in page.countries) country.code: country,
      };
      if (page.countries.isNotEmpty && merged.length == current.countries.length) {
        service.forgetPage(current.nextOffset);
        throw const CountryRequestException('The server repeated a page. Please retry.');
      }
      if (page.hasMore && (page.nextOffset <= current.nextOffset || page.nextOffset > 1000)) {
        service.forgetPage(current.nextOffset);
        throw const CountryRequestException('Unexpected pagination response.');
      }
      state = AsyncData(CountryCatalogue(
        countries: merged.values.toList(), nextOffset: page.nextOffset, hasMore: page.hasMore,
      ));
    } catch (error) {
      state = AsyncData(CountryCatalogue(
        countries: current.countries, nextOffset: current.nextOffset,
        hasMore: true, error: error,
      ));
    }
  }
}
