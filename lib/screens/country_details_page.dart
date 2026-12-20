import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/country.dart';
import '../providers/stamps_provider.dart';
import '../widgets/flag_image.dart';
import '../theme/app_theme.dart';
import '../widgets/landmark_photo.dart';
import '../widgets/photo_credits_button.dart';
import '../live_clock.dart';
import '../country_timezones.dart';

class CountryDetailsPage extends ConsumerWidget {
  final Country country;
  const CountryDetailsPage({super.key, required this.country});
  Widget _info(IconData icon, String label, String value) => Card(
    child: ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    ),
  );
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stamped = ref.watch(stampsProvider).contains(country.code);
    return Scaffold(
      appBar: AppBar(title: Text(country.name)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: navy,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    LandmarkPhoto(country: country),
                    flagImage(country, width: 220, height: 120),
                    const SizedBox(height: 16),
                    Text(
                      country.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: onBrand,
                        fontWeight: FontWeight.bold,
                        fontSize: 28,
                      ),
                    ),
                    Text(country.region, style: const TextStyle(color: gold)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: navy,
                  minimumSize: const Size(0, 54),
                ),
                icon: Icon(stamped ? Icons.verified : Icons.flight_takeoff),
                label: Text(stamped ? 'Already Explored' : 'Collect Stamp'),
                onPressed: stamped || country.code.isEmpty
                    ? null
                    : () async {
                        try {
                          final added = await ref
                              .read(stampsProvider.notifier)
                              .collect(country);
                          if (context.mounted && added) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('New passport stamp collected!'),
                              ),
                            );
                          }
                        } catch (_) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Could not save stamp. Try again.',
                                ),
                              ),
                            );
                          }
                        }
                      },
              ),
              const SizedBox(height: 12),
              if (capitalTimeZones.containsKey(country.code.toUpperCase()))
                LiveClock(
                  key: ValueKey(country.code),
                  city: country.capital,
                  zone: capitalTimeZones[country.code.toUpperCase()]!,
                ),
              _info(Icons.location_city, 'Capital', country.capital),
              _info(Icons.public, 'Region', country.region),
              _info(Icons.people, 'Population', country.text('population')),
              _info(Icons.square_foot, 'Area (km2)', country.text('area')),
              _info(
                Icons.currency_exchange,
                'Currencies',
                country.names('currencies'),
              ),
              _info(Icons.translate, 'Languages', country.names('languages')),
              _info(Icons.access_time, 'Time zones', country.names('timezones')),
              const SizedBox(height: 16),
              const PhotoCreditsButton(),
            ],
          ),
        ),
      ),
    );
  }
}
