import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PassportCover extends StatelessWidget {
  final int stampCount;
  final int total;
  final double progress;
  const PassportCover({super.key, required this.stampCount, required this.total, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [navy, navyLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 15,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    border: Border.all(color: gold),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'VIRTUAL TRAVEL DOCUMENT',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: gold,
                          fontSize: 11,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'WORLD PASSPORT',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: gold,
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Icon(Icons.public, size: 100, color: gold),
                      const SizedBox(height: 18),
                      const Text(
                        'EXPLORER',
                        style: TextStyle(
                          color: gold,
                          fontSize: 22,
                          letterSpacing: 4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${stampCount} Destinations Explored',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: onBrand,
                          fontSize: 19,
                        ),
                      ),
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                        value: progress,
                        color: gold,
                        backgroundColor: Colors.white24,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        total == 0
                            ? 'Keep exploring!'
                            : '${(progress * 100).toStringAsFixed(1)}% of the world explored',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: onBrandMuted),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'THE WORLD IS YOURS TO DISCOVER',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: gold,
                          fontSize: 10,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              );
  }
}
