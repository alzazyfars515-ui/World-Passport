import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/country.dart';
import '../theme/app_theme.dart';

class LandmarkPhoto extends StatelessWidget {
  final Country country;
  const LandmarkPhoto({super.key, required this.country});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
                      future: rootBundle.loadString(
                        'assets/countries/PHOTO_CREDITS.md',
                      ),
                      builder: (context, snapshot) {
                        final filename = '${country.code.toLowerCase()}.jpg';

                        List<String>? credit;

                        for (final line in (snapshot.data ?? '').split('\n')) {
                          final fields = line
                              .split('|')
                              .map((value) => value.trim())
                              .toList();

                          if (fields.length >= 6 &&
                              fields[1].toLowerCase() == filename) {
                            credit = fields;
                            break;
                          }
                        }

                        final parts = credit;

                        if (parts == null) {
                          return const SizedBox.shrink();
                        }

                        final landmark = parts.length > 5 && parts[5].isNotEmpty
                            ? parts[5]
                            : country.name;

                        final licenseUrl = const <String, String>{
                          'CC0': 'https://creativecommons.org/publicdomain/zero/1.0/',
                          'CC BY 2.0':
                              'https://creativecommons.org/licenses/by/2.0/',
                          'CC BY 2.5':
                              'https://creativecommons.org/licenses/by/2.5/',
                          'CC BY 3.0':
                              'https://creativecommons.org/licenses/by/3.0/',
                          'CC BY 3.0 Poland':
                              'https://creativecommons.org/licenses/by/3.0/pl/',
                          'CC BY 4.0':
                              'https://creativecommons.org/licenses/by/4.0/',
                          'CC BY-SA 2.0':
                              'https://creativecommons.org/licenses/by-sa/2.0/',
                          'CC BY-SA 2.5':
                              'https://creativecommons.org/licenses/by-sa/2.5/',
                          'CC BY-SA 3.0':
                              'https://creativecommons.org/licenses/by-sa/3.0/',
                          'CC BY-SA 4.0':
                              'https://creativecommons.org/licenses/by-sa/4.0/',
                        }[parts[3]];

                        Future<void> openPhotoLink(String url) async {
                          try {
                            if (await launchUrl(Uri.parse(url))) {
                              return;
                            }
                          } catch (_) {}

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Unable to open link'),
                              ),
                            );
                          }
                        }

                        return Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: AspectRatio(
                                aspectRatio: 16 / 9,
                                child: Image.asset(
                                  'assets/countries/$filename',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Center(
                                        child: Text(
                                          'Photo unavailable',
                                          style: TextStyle(
                                            color: onBrandMuted,
                                          ),
                                        ),
                                      ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  color: gold,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    landmark,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: gold,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Photo: ${parts[2]}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: onBrandMuted,
                                fontSize: 11,
                              ),
                            ),
                            Wrap(
                              alignment: WrapAlignment.center,
                              children: [
                                TextButton(
                                  onPressed: licenseUrl == null
                                      ? null
                                      : () => openPhotoLink(licenseUrl),
                                  child: Text(
                                    parts[3],
                                    style: const TextStyle(
                                      color: gold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => openPhotoLink(parts[4]),
                                  child: const Text(
                                    'Original source',
                                    style: TextStyle(color: gold, fontSize: 11),
                                  ),
                                ),
                              ],
                            ),
                            const Text('Resized / cropped for display', textAlign: TextAlign.center, style: TextStyle(color: onBrandMuted, fontSize: 10)),
                            const SizedBox(height: 16),
                          ],
                        );
                      },
                    );
  }
}
