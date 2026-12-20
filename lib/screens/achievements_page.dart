import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/stamps_provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class AchievementsPage extends ConsumerWidget {
  const AchievementsPage({super.key});

  Widget _achievement(
    String title,
    String description,
    IconData icon,
    bool unlocked,
  ) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(icon, size: 35, color: unlocked ? gold : Colors.grey),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
        trailing: Icon(
          unlocked ? Icons.check_circle : Icons.lock,
          color: unlocked ? successColor : Colors.grey,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stamps = ref.watch(stampsProvider);
    final quizXP = prefs.getInt('quiz_total_xp') ?? 0;
    final best = prefs.getInt('quiz_best') ?? 0;
    final total = stamps.length * 20 + quizXP;

    final level = total >= 1000
        ? 5
        : total >= 500
        ? 4
        : total >= 250
        ? 3
        : total >= 100
        ? 2
        : 1;

    const names = [
      'Beginner',
      'Explorer',
      'Adventurer',
      'Globetrotter',
      'World Master',
    ];

    const targets = [100, 250, 500, 1000, 1000];
    const starts = [0, 100, 250, 500, 1000];

    final progress = level == 5
        ? 1.0
        : ((total - starts[level - 1]) /
                  (targets[level - 1] - starts[level - 1]))
              .clamp(0.0, 1.0)
              .toDouble();

    return Scaffold(
      appBar: AppBar(title: const Text('My Achievements')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 750),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: navy,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: gold),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.emoji_events, size: 80, color: gold),
                    const SizedBox(height: 16),
                    Text(
                      'Level $level - ${names[level - 1]}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: gold,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '$total XP',
                      style: const TextStyle(color: onBrand, fontSize: 35),
                    ),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(
                      value: progress,
                      color: gold,
                      backgroundColor: Colors.white24,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      level == 5
                          ? 'Maximum Level Reached'
                          : '${targets[level - 1] - total} XP to next level',
                      style: const TextStyle(color: onBrand),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.public),
                      title: const Text('Countries Explored'),
                      trailing: Text('${stamps.length}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.bolt),
                      title: const Text('Total Quiz XP'),
                      trailing: Text('$quizXP'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.star),
                      title: const Text('Best Quiz Score'),
                      trailing: Text('$best XP'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Achievement Badges',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              _achievement(
                'First Journey',
                'Explore your first country',
                Icons.flight_takeoff,
                stamps.isNotEmpty,
              ),
              _achievement(
                'World Explorer',
                'Explore 5 countries',
                Icons.public,
                stamps.length >= 5,
              ),
              _achievement(
                'Travel Expert',
                'Explore 20 countries',
                Icons.map,
                stamps.length >= 20,
              ),
              _achievement(
                'Flag Master',
                'Score 50 XP in one challenge',
                Icons.flag,
                best >= 50,
              ),
              _achievement(
                'Rising Star',
                'Earn 100 total XP',
                Icons.star,
                total >= 100,
              ),
              _achievement(
                'World Master',
                'Earn 1000 total XP',
                Icons.emoji_events,
                total >= 1000,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
