import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/country.dart';
import '../providers/countries_provider.dart';
import '../providers/stamps_provider.dart';
import '../widgets/passport_cover.dart';
import '../widgets/passport_stamp.dart';
import '../widgets/country_load_error.dart';

class PassportPage extends ConsumerWidget {
  const PassportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stamps = ref.watch(stampsProvider);
    final status = ref.watch(countriesProvider);
    if (status.isLoading) {
      return Scaffold(appBar: AppBar(title: const Text('My Passport')), body: const Center(child: CircularProgressIndicator()));
    }
    if (status.hasError) {
      return Scaffold(appBar: AppBar(title: const Text('My Passport')), body: CountryLoadError(error: status.error!, onRetry: () => ref.invalidate(countriesProvider)));
    }
    final countries = status.asData?.value ?? <Country>[];

    final byCode = {for (final c in countries) c.code: c};

    final total = countries.length;

    final progress = total == 0
        ? 0.0
        : (stamps.length / total).clamp(0.0, 1.0).toDouble();

    return Scaffold(
      appBar: AppBar(title: const Text('My Passport')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              PassportCover(stampCount: stamps.length, total: total, progress: progress),
              if (countries.isEmpty) const Text('No country data available.'),
              const SizedBox(height: 30),
              Text(
                'My Passport Stamps',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('${stamps.length} stamps collected'),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 650
                      ? 4
                      : constraints.maxWidth >= 420
                      ? 3
                      : constraints.maxWidth >= 280 ? 2 : 1;

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: stamps.length + 1,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 175,
                    ),
                    itemBuilder: (context, index) {
                      if (index == stamps.length) {
                        return Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => context.go('/home'),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_circle_outline, size: 48),
                                SizedBox(height: 10),
                                Text(
                                  'Next Journey',
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      final code = stamps[index];
                      final country = byCode[code];

                      return PassportStamp(
                        country: country,
                        code: code,
                        index: index,
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
