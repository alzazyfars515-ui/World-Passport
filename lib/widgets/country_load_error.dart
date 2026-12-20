import 'package:flutter/material.dart';
import '../services/countries_service.dart';

class CountryLoadError extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;
  const CountryLoadError({super.key, required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final message = error is CountryRequestException
        ? (error as CountryRequestException).message
        : 'Could not load countries. Please try again.';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
