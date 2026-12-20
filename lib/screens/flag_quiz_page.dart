import 'package:flutter/material.dart';
import '../models/country.dart';
import '../widgets/flag_image.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class FlagQuizPage extends StatefulWidget {
  final List<Country> countries;

  const FlagQuizPage({super.key, required this.countries});

  @override
  State<FlagQuizPage> createState() => _FlagQuizPageState();
}

class _FlagQuizPageState extends State<FlagQuizPage> {
  List<Country> pool = [];
  List<Country> questions = [];
  List<Country> options = [];

  int index = 0;
  int score = 0;
  int best = 0;
  String? selected;
  bool finished = false;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    best = prefs.getInt('quiz_best') ?? 0;
    pool = {
      for (final c in widget.countries)
        if (c.flag.isNotEmpty && c.name != 'Unknown') c.name: c,
    }.values.toList();
    startGame();
  }

  void startGame() {
    index = 0;
    score = 0;
    selected = null;
    finished = false;
    saving = false;

    questions = ([...pool]..shuffle()).take(5).toList();

    if (pool.length >= 4) makeOptions();
  }

  void makeOptions() {
    final correct = questions[index];
    final wrong = pool.where((c) => c.name != correct.name).toList()..shuffle();

    options = [correct, ...wrong.take(3)]..shuffle();
    selected = null;
  }

  void answer(Country country) {
    if (selected != null) return;

    setState(() {
      selected = country.name;
      if (country.name == questions[index].name) {
        score += 10;
      }
    });
  }

  Future<void> nextQuestion() async {
    if (selected == null || saving) return;

    if (index < questions.length - 1) {
      setState(() {
        index++;
        makeOptions();
      });
      return;
    }

    setState(() => saving = true);

    try {
      final total = (prefs.getInt('quiz_total_xp') ?? 0) + score;
      final saved = await prefs.setInt('quiz_total_xp', total);
      if (!saved) throw StateError('Could not save XP');

      if (score > best) {
        final ok = await prefs.setInt('quiz_best', score);
        if (!ok) throw StateError('Save failed');
        best = score;
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save game progress')),
        );
      }
    }

    if (!mounted) return;
    setState(() {
      finished = true;
      saving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (pool.length < 4) {
      return Scaffold(
        appBar: AppBar(title: const Text('Flag Challenge')),
        body: const Center(child: Text('Not enough countries')),
      );
    }

    final correct = questions[index];

    return Scaffold(
      appBar: AppBar(title: const Text('Flag Challenge')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (finished) ...[
                const Icon(Icons.emoji_events, size: 110, color: gold),
                const SizedBox(height: 20),
                const Text(
                  'Challenge Complete!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                Text(
                  '$score / ${questions.length * 10} XP',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 30),
                ),
                Text('Best Score: $best XP', textAlign: TextAlign.center),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => setState(startGame),
                  child: const Text('Play Again'),
                ),
              ] else ...[
                Text(
                  'Question ${index + 1} of ${questions.length}',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: (index + 1) / questions.length,
                  color: gold,
                ),
                const SizedBox(height: 16),
                Text('Score: $score XP | Best: $best XP'),
                const SizedBox(height: 24),
                const Text(
                  'Guess the Country',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Image.network(
                  correct.flag,
                  height: 140,
                  fit: BoxFit.contain,
                  errorBuilder: (_, e, s) =>
                      flagImage(correct, width: 200, height: 140),
                ),
                const SizedBox(height: 24),
                for (final option in options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: selected == null
                            ? navy
                            : option.name == correct.name
                            ? successColor
                            : option.name == selected
                            ? errorColor
                            : navy,
                        foregroundColor: onBrand,
                        minimumSize: const Size(0, 52),
                      ),
                      onPressed: () => answer(option),
                      child: Text(option.name),
                    ),
                  ),
                if (selected != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    selected == correct.name
                        ? 'Correct! +10 XP'
                        : 'Correct answer: ${correct.name}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: saving ? null : nextQuestion,
                    child: Text(
                      index == questions.length - 1
                          ? 'Finish Challenge'
                          : 'Next Question',
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
