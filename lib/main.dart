import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => MoodModel(),
      child: const MoodApp(),
    ),
  );
}

class MoodApp extends StatelessWidget {
  const MoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MoodModel>(
      builder: (context, model, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            scaffoldBackgroundColor: model.backgroundColor,
            useMaterial3: true,
          ),
          home: const HomePage(),
        );
      },
    );
  }
}

class MoodModel extends ChangeNotifier {
  String _mood = "None";
  Color _backgroundColor = Colors.white;

  final Map<String, int> _counts = {
    "Happy": 0,
    "Sad": 0,
    "Excited": 0,
  };

  final List<String> _history = [];

  String get mood => _mood;
  Color get backgroundColor => _backgroundColor;
  Map<String, int> get moodCounts => Map.unmodifiable(_counts);
  List<String> get moodHistory => List.unmodifiable(_history);

  void setHappy() => _setMood("Happy", Colors.yellow);
  void setSad() => _setMood("Sad", Colors.blue);
  void setExcited() => _setMood("Excited", Colors.orange);

  void _setMood(String value, Color color) {
    _mood = value;
    _backgroundColor = color;

    if (_counts.containsKey(value)) {
      _counts[value] = _counts[value]! + 1;
    }

    _history.insert(0, value);
    if (_history.length > 3) _history.removeLast();

    notifyListeners();
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mood"),
        backgroundColor: Colors.black.withOpacity(0.05),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Consumer<MoodModel>(
              builder: (context, model, _) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Current Mood: ${model.mood}",
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: model.setHappy,
                          child: const Text("Happy 😊"),
                        ),
                        ElevatedButton(
                          onPressed: model.setSad,
                          child: const Text("Sad 😢"),
                        ),
                        ElevatedButton(
                          onPressed: model.setExcited,
                          child: const Text("Excited 🤩"),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    const MoodCounter(),
                    const SizedBox(height: 24),
                    const MoodHistory(),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class MoodCounter extends StatelessWidget {
  const MoodCounter({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Consumer<MoodModel>(
              builder: (context, model, _) {
                final counts = model.moodCounts;
                Widget stat(String label) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label, style: const TextStyle(fontSize: 14)),
                    const SizedBox(height: 6),
                    Text(
                      "${counts[label] ?? 0}",
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ],
                );
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    stat("Happy"),
                    stat("Sad"),
                    stat("Excited"),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class MoodHistory extends StatelessWidget {
  const MoodHistory({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
        child: Consumer<MoodModel>(
          builder: (context, model, _) {
            final history = model.moodHistory;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Mood History",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                if (history.isEmpty)
                  const Text("No history yet")
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final m in history)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text("• $m"),
                        ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
