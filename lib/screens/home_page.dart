import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/country.dart';
import '../providers/app_state.dart';
import '../providers/countries_provider.dart';
import '../providers/stamps_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/world_map_card.dart';
import '../widgets/country_list_tile.dart';
import '../widgets/country_load_error.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  String _search = '', _region = 'All';

  bool get _filtering => _search.isNotEmpty || _region != 'All';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_filtering || !_scrollController.hasClients || _scrollController.position.extentAfter > 350) return;
    final page = ref.read(catalogueProvider).asData?.value;
    if (page != null && page.hasMore && !page.loadingMore && page.error == null) {
      ref.read(catalogueProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogue = ref.watch(catalogueProvider);
    final stamps = ref.watch(stampsProvider);
    final full = _filtering ? ref.watch(countriesProvider) : null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('World Passport'),
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: gold),
            onPressed: () => context.push('/passport'),
            icon: const Icon(Icons.book),
            label: Text(MediaQuery.sizeOf(context).width < 600 ? '${stamps.length}' : 'My Passport (${stamps.length})'),
          ),
          IconButton(
            tooltip: 'Change Theme',
            icon: Icon(Theme.of(context).brightness == Brightness.dark ? Icons.light_mode : Icons.dark_mode, color: gold),
            onPressed: () => toggleTheme(context),
          ),
          IconButton(tooltip: 'Logout', icon: const Icon(Icons.logout, color: gold), onPressed: () => logoutDemo(context)),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: catalogue.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => CountryLoadError(error: error, onRetry: () => ref.invalidate(catalogueProvider)),
            data: (page) => _buildCatalogue(page, stamps, full),
          ),
        ),
      ),
    );
  }

  Widget _buildCatalogue(CountryCatalogue page, List<String> stamps, AsyncValue<List<Country>>? full) {
    final source = full?.asData?.value ?? page.countries;
    final regions = ['All', ...(<String>{'Africa', 'Americas', 'Asia', 'Europe', 'Oceania', 'Polar', 'Antarctic', 'Antarctica', for (final c in source) c.region}.toList()..sort())];
    final items = source.where((c) =>
      (_region == 'All' || c.region == _region) &&
      (c.name.toLowerCase().contains(_search) || c.capital.toLowerCase().contains(_search))
    ).toList();
    final filterLoading = full?.isLoading ?? false;
    final filterError = full?.hasError ?? false;

    final headers = <Widget>[
      WorldMapCard(countries: source, stamps: stamps),
      const SizedBox(height: 16),
      FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy, minimumSize: const Size(0, 50)),
        onPressed: () => context.push('/quiz'),
        icon: const Icon(Icons.quiz),
        label: const Text('Play Flag Challenge'),
      ),
      const SizedBox(height: 16),
      OutlinedButton.icon(onPressed: () => context.push('/achievements'), icon: const Icon(Icons.emoji_events), label: const Text('My Achievements')),
      const SizedBox(height: 16),
      TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _search = value.trim().toLowerCase()),
        decoration: InputDecoration(
          hintText: 'Search country or capital...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surface,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        children: [
          for (final region in regions)
            ChoiceChip(label: Text(region), selected: _region == region,
                onSelected: (_) => setState(() => _region = region)),
        ],
      ),
      const SizedBox(height: 12),
      if (filterLoading)
        const Center(child: CircularProgressIndicator())
      else if (filterError)
        CountryLoadError(error: full!.error!, onRetry: () => ref.invalidate(countriesProvider))
      else
        Text(_filtering ? '${items.length} matching destinations' :
          '${items.length} destinations loaded${page.hasMore ? " — scroll for more" : ""}'),
    ];
    final shown = filterError || filterLoading ? <Country>[] : items;
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: headers.length + shown.length + 1,
      itemBuilder: (context, index) {
        if (index < headers.length) return headers[index];
        final itemIndex = index - headers.length;
        if (itemIndex < shown.length) {
          final country = shown[itemIndex];
          return CountryListTile(country: country, visited: stamps.contains(country.code));
        }
        if (filterError || filterLoading) return const SizedBox.shrink();
        if (shown.isEmpty && (_filtering || !page.hasMore)) {
          return const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No countries found')));
        }
        if (_filtering || !page.hasMore) return const SizedBox.shrink();
        if (page.loadingMore) return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()));
        if (page.error != null) return CountryLoadError(error: page.error!, onRetry: () => ref.read(catalogueProvider.notifier).loadMore());
        // Accessible fallback for keyboards / short lists, in addition to automatic scrolling.
        return Center(child: FilledButton.icon(
          onPressed: () => ref.read(catalogueProvider.notifier).loadMore(),
          icon: const Icon(Icons.expand_more),
          label: const Text('Load More'),
        ));
      },
    );
  }
}
