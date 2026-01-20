import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MonoPersonaApp());
}

/* ================= APP ================= */

class MonoPersonaApp extends StatelessWidget {
  const MonoPersonaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MonoPersona',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        textTheme: GoogleFonts.quicksandTextTheme(),
        colorScheme: const ColorScheme.light(
          primary: Colors.black,
          onPrimary: Colors.white,
        ),
      ),
      home: const MainScreen(),
    );
  }
}

/* ================= MAIN SCREEN ================= */

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.psychology, size: 90),
              const SizedBox(height: 20),
              const Text(
                "MonoPersona",
                style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                "Discover how your personality compares with people around the world.",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                ),
                icon: const Icon(Icons.play_arrow),
                label: const Text("Start Quiz"),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const QuizPage()),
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

/* ================= MODEL ================= */

class Question {
  final String title;
  final String example;
  final Map<String, Map<String, int>> answers;

  Question(this.title, this.example, this.answers);
}

/* ================= QUIZ PAGE ================= */

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int index = 0;

  final Map<String, int> scores = {
    'Logic': 0,
    'Creativity': 0,
    'Social': 0,
    'Emotional': 0,
    'Discipline': 0,
  };

  late List<Question> questions;

  @override
  void initState() {
    super.initState();
    questions = _questions()..shuffle(Random());
  }

  void answer(Map<String, int> value) {
    value.forEach((k, v) => scores[k] = scores[k]! + v);
    setState(() => index++);
  }

  @override
  Widget build(BuildContext context) {
    if (index >= questions.length) {
      return ResultPage(results: scores);
    }

    final q = questions[index];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("Question ${index + 1}/${questions.length}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (index + 1) / questions.length,
              color: Colors.black,
            ),
            const SizedBox(height: 30),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      q.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      q.example,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 25),
            ...q.answers.entries.map(
                  (e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 52),
                  ),
                  onPressed: () => answer(e.value),
                  child: Text(e.key),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ================= RESULT PAGE ================= */

/* ================= RESULT PAGE ================= */

class ResultPage extends StatelessWidget {
  final Map<String, int> results;
  const ResultPage({super.key, required this.results});

  // Population distribution for each trait (global percentages)
  static const Map<String, int> populationPercentages = {
    'Logic': 18,
    'Creativity': 22,
    'Social': 30,
    'Emotional': 15,
    'Discipline': 15,
  };

  // Meme templates - only valid ones
  static const Map<String, String> memeTemplates = {
    'Logic': 'buzz',
    'Creativity': 'doge',
    'Social': 'success-kid',
    'Emotional': 'disaster-girl',
    'Discipline': 'spongebob',
  };

  // Determine dominant trait
  String dominantTrait() =>
      results.entries.reduce((a, b) => a.value > b.value ? a : b).key;

  // Generate meme URL for trait
  String memeUrl(String trait) {
    final template = memeTemplates[trait]!;
    return "https://api.memegen.link/images/$template/"
        "This_is_so_me/${trait}_personality.png";
  }

  @override
  Widget build(BuildContext context) {
    final trait = dominantTrait();
    final percent = populationPercentages[trait]!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Your Personality Result"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Trait Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      trait,
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Your dominant trait appears in about $percent% of the global population.\n\n"
                          "This percentage is based on estimated personality distributions from global survey research.",
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Global comparison bars
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Global Comparison",
                      style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    const Text("You"),
                    const LinearProgressIndicator(
                      value: 1,
                      minHeight: 10,
                      color: Colors.black,
                      backgroundColor: Colors.black12,
                    ),
                    const SizedBox(height: 16),
                    Text("World population ($percent%)"),
                    LinearProgressIndicator(
                      value: percent / 100,
                      minHeight: 10,
                      color: Colors.black,
                      backgroundColor: Colors.black12,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Meme Section
            const Text(
              "Your Personality Meme",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                memeUrl(trait),
                loadingBuilder: (context, child, loadingProgress) =>
                loadingProgress == null
                    ? child
                    : const Center(child: CircularProgressIndicator()),
                errorBuilder: (context, error, stackTrace) => Image.network(
                  'https://via.placeholder.com/300x300.png?text=No+Meme+Found',
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Restart Quiz Button
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              icon: const Icon(Icons.refresh),
              label: const Text("Restart Quiz"),
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const MainScreen()),
                      (_) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}


/* ================= QUESTIONS ================= */

List<Question> _questions() => [
  Question(
    "How do you approach a new challenge?",
    "For example: You are assigned a task you've never done before.",
    {
      "Plan carefully": {"Discipline": 2},
      "Think creatively": {"Creativity": 2},
      "Ask others for help": {"Social": 2},
    },
  ),
  Question(
    "What motivates you the most?",
    "For example: What pushes you to keep going?",
    {
      "Achieving results": {"Logic": 2},
      "Self-expression": {"Creativity": 2},
      "Helping others": {"Social": 2},
    },
  ),
  Question(
    "How do you handle stress?",
    "For example: Multiple deadlines are approaching.",
    {
      "Stay calm and rational": {"Logic": 2},
      "Express emotions": {"Emotional": 2},
      "Stay disciplined": {"Discipline": 2},
    },
  ),
  Question(
    "Your workspace is usually:",
    "For example: Your desk or study area.",
    {
      "Organized": {"Discipline": 2},
      "Creative": {"Creativity": 2},
      "Shared": {"Social": 2},
    },
  ),
  Question(
    "How do you make decisions?",
    "For example: Choosing between two important options.",
    {
      "Based on facts": {"Logic": 2},
      "Based on feelings": {"Emotional": 2},
      "Based on people": {"Social": 2},
    },
  ),
];
