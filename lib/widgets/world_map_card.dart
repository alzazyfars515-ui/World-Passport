import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/country.dart';
import '../theme/app_theme.dart';
import '../providers/countries_provider.dart';

class WorldMapCard extends ConsumerStatefulWidget {
  final List<Country> countries;
  final List<String> stamps;

  const WorldMapCard({
    super.key,
    required this.countries,
    required this.stamps,
  });

  @override
  ConsumerState<WorldMapCard> createState() => _WorldMapCardState();
}

class _WorldMapCardState extends ConsumerState<WorldMapCard> {
  bool showAll = false;

  LatLng? location(Country country) {
    final coords = country.data['latlng'];

    if (coords is List &&
        coords.length >= 2 &&
        coords[0] is num &&
        coords[1] is num) {
      final lat = (coords[0] as num).toDouble();
      final lng = (coords[1] as num).toDouble();

      if (lat.isFinite && lng.isFinite && lat.abs() <= 90 && lng.abs() <= 180) {
        return LatLng(lat.clamp(-85.0, 85.0).toDouble(), lng);
      }
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    // Fetch the complete catalogue only when needed for the map.
    final all = (showAll || widget.stamps.isNotEmpty)
        ? ref.watch(countriesProvider)
        : null;
    final countries = all?.asData?.value ?? widget.countries;
    final markers = <fm.Marker>[];

    for (final country in countries) {
      final visited = widget.stamps.contains(country.code);
      final point = location(country);

      if (point == null || (!showAll && !visited)) continue;

      markers.add(
        fm.Marker(
          point: point,
          width: 38,
          height: 38,
          child: GestureDetector(
            onTap: () => context.push('/country/${country.code}', extra: country),
            child: Tooltip(
              message: country.name,
              child: Icon(
                Icons.location_on,
                size: visited ? 36 : 25,
                color: visited ? gold : navy,
                shadows: const [Shadow(color: Colors.black45, blurRadius: 5)],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [navy, navyLight]),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: gold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR WORLD JOURNEY',
            style: TextStyle(
              color: gold,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Explore the World',
            style: TextStyle(
              color: onBrand,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 300,
              child: Stack(
                children: [
                  fm.FlutterMap(
                    options: fm.MapOptions(
                      initialCenter: const LatLng(20, 10),
                      initialZoom: 1.5,
                      minZoom: 1,
                      maxZoom: 8,
                    ),
                    children: [
                      fm.TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.world_passport',
                      ),
                      fm.MarkerLayer(markers: markers),
                    ],
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Material(
                      color: onBrand,
                      child: InkWell(
                        onTap: () => launchUrl(
                          Uri.parse('https://www.openstreetmap.org/copyright'),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Text(
                            '© OpenStreetMap contributors',
                            style: TextStyle(fontSize: 10, color: Colors.black),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (all?.isLoading ?? false) const LinearProgressIndicator(),
          if (all?.hasError ?? false)
            TextButton(onPressed: () => ref.invalidate(countriesProvider), child: const Text('Retry map destinations')),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Icon(Icons.location_on, color: gold),
              Text(
                '${widget.stamps.length} destinations explored',
                style: const TextStyle(color: onBrand),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Show all destinations'),
                selected: showAll,
                onSelected: (value) {
                  setState(() => showAll = value);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
