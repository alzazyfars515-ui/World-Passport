import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PhotoCreditsButton extends StatelessWidget {
  const PhotoCreditsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Photo Credits'),
                onPressed: () async {
                  try {
                    final credits = await rootBundle.loadString(
                      'assets/countries/PHOTO_CREDITS.md',
                    );
                    if (!context.mounted) return;
                    showDialog<void>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Photo Credits'),
                        content: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Photography & Attribution',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Original photographs from Wikimedia Commons. Images resized for display.',
                              ),
                              const SizedBox(height: 16),
                              ...credits
                                  .split('\n')
                                  .where(
                                    (line) =>
                                        RegExp(r'^\|\s*[a-z]{2}\.jpg')
                                            .hasMatch(line) && line.split('|').length >= 6,
                                  )
                                  .map((line) {
                                    final parts = line
                                        .split('|')
                                        .map((p) => p.trim())
                                        .toList();

                                    return Card(
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              parts.length > 5 &&
                                                      parts[5].isNotEmpty
                                                  ? parts[5]
                                                  : parts[1],
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text('Photographer: ${parts[2]}'),
                                            Text('License: ${parts[3]}'),
                                            const SizedBox(height: 6),
                                            SelectableText(
                                              parts[4],
                                              style: const TextStyle(
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                              const SizedBox(height: 12),
                              const Text(
                                'Modified images retain their applicable licenses.',
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    );
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Photo credits unavailable'),
                        ),
                      );
                    }
                  }
                },
              );
  }
}
