---
name: yi-english-setup
description: |
  Initialize the Yi English Flutter project. Use when starting the project from scratch:
  create the Flutter app, add dependencies, define data models (Word, PhonemeMapping),
  create the word bank JSON, and set up the project skeleton (routes, theme, navigation).
  Run this skill FIRST, before any other yi-english-* skills.
---

# Yi English - Project Setup

## Step 1: Create Flutter Project

Run:
```bash
cd /Volumes/Seagate/workspace/code/yi-english
flutter create --org com.yienglish yi_english
```

## Step 2: Add Dependencies

Edit `yi_english/pubspec.yaml`. Add under `dependencies`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.6.1
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  flutter_tts: ^4.1.0
  google_fonts: ^6.2.1
  confetti_widget: ^0.4.0
  path_provider: ^2.1.5
  flutter_animate: ^4.5.2
```

## Step 3: Create Data Models

### `yi_english/lib/models/word.dart`

```dart
class PhonemeMapping {
  final String letters;
  final String phoneme;
  final int start;
  final int end;

  PhonemeMapping({
    required this.letters,
    required this.phoneme,
    required this.start,
    required this.end,
  });

  factory PhonemeMapping.fromJson(Map<String, dynamic> json) {
    return PhonemeMapping(
      letters: json['letters'] as String,
      phoneme: json['phoneme'] as String,
      start: json['start'] as int,
      end: json['end'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
    'letters': letters,
    'phoneme': phoneme,
    'start': start,
    'end': end,
  };
}

class Word {
  final String word;
  final String phonetic;
  final String meaning;
  final String image;
  final String theme;
  final int grade;
  final String example;
  final List<PhonemeMapping> mappings;

  Word({
    required this.word,
    required this.phonetic,
    required this.meaning,
    required this.image,
    required this.theme,
    required this.grade,
    this.example = '',
    required this.mappings,
  });

  factory Word.fromJson(Map<String, dynamic> json) {
    return Word(
      word: json['word'] as String,
      phonetic: json['phonetic'] as String,
      meaning: json['meaning'] as String,
      image: json['image'] as String,
      theme: json['theme'] as String,
      grade: json['grade'] as int,
      example: json['example'] as String? ?? '',
      mappings: (json['mappings'] as List)
          .map((e) => PhonemeMapping.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'word': word,
    'phonetic': phonetic,
    'meaning': meaning,
    'image': image,
    'theme': theme,
    'grade': grade,
    'example': example,
    'mappings': mappings.map((e) => e.toJson()).toList(),
  };
}
```

### `yi_english/lib/models/progress.dart`

```dart
import 'package:hive/hive.dart';

part 'progress.g.dart';

@HiveType(typeId: 0)
class WordProgress extends HiveObject {
  @HiveField(0)
  final String word;

  @HiveField(1)
  int reviewCount;

  @HiveField(2)
  int correctCount;

  @HiveField(3)
  int wrongCount;

  @HiveField(4)
  bool isFavorite;

  @HiveField(5)
  DateTime lastReviewed;

  @HiveField(6)
  bool isMastered;

  WordProgress({
    required this.word,
    this.reviewCount = 0,
    this.correctCount = 0,
    this.wrongCount = 0,
    this.isFavorite = false,
    DateTime? lastReviewed,
    this.isMastered = false,
  }) : lastReviewed = lastReviewed ?? DateTime.now();

  double get accuracy =>
      reviewCount == 0 ? 0 : correctCount / reviewCount;
}
```

## Step 4: Create Word Bank

Create `yi_english/assets/words.json` with 50 sample words covering 5 themes (animals, colors, fruits, body, food). Each word must have complete `mappings` with letter-phoneme correspondences.

Use this format:
```json
[
  {
    "word": "cat",
    "phonetic": "/kæt/",
    "meaning": "猫",
    "image": "cat.png",
    "theme": "animals",
    "grade": 1,
    "example": "I have a cat.",
    "mappings": [
      { "letters": "c", "phoneme": "/k/", "start": 0, "end": 0 },
      { "letters": "a", "phoneme": "/æ/", "start": 1, "end": 1 },
      { "letters": "t", "phoneme": "/t/", "start": 2, "end": 2 }
    ]
  }
]
```

Include at least these words (with correct phoneme mappings):
- **animals**: cat, dog, fish, bird, pig, duck, cow, sheep, horse, frog
- **colors**: red, blue, green, yellow, black, white, pink, purple, brown, gray
- **fruits**: apple, banana, orange, grape, peach, lemon, mango, melon, berry, kiwi
- **body**: head, hand, eye, ear, nose, mouth, arm, leg, foot, hair
- **food**: bread, milk, egg, rice, cake, meat, soup, fish, candy, water

Handle digraphs (sh, ch, th, ph, ee, oo, ea, oa, ai, ay):
- sheep: sh→/ʃ/, ee→/i:/
- bread: ea→/e/
- fish: sh→/ʃ/
- chair: ch→/tʃ/
- this: th→/ð/
- phone: ph→/f/
- book: oo→/ʊ/
- rain: ai→/eɪ/
- play: ay→/eɪ/
- boat: oa→/əʊ/

## Step 5: Create Theme & App Skeleton

### `yi_english/lib/app.dart`
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/home_screen.dart';
import 'screens/flashcard_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/review_screen.dart';
import 'screens/progress_screen.dart';
import 'providers/word_provider.dart';
import 'providers/progress_provider.dart';

class YiEnglishApp extends StatelessWidget {
  const YiEnglishApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '易英语',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4CAF50),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'PingFang SC',
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const FlashcardScreen(),
    const QuizScreen(),
    const ReviewScreen(),
    const ProgressScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: '首页'),
          NavigationDestination(icon: Icon(Icons.style), label: '闪卡'),
          NavigationDestination(icon: Icon(Icons.quiz), label: '测验'),
          NavigationDestination(icon: Icon(Icons.bookmark), label: '复习'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: '进度'),
        ],
      ),
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(WordProgressAdapter());
  runApp(const ProviderScope(child: YiEnglishApp()));
}
```

### Create all screen stubs:

- `lib/screens/home_screen.dart` - Grid layout showing themes/categories
- `lib/screens/flashcard_screen.dart` - Placeholder 
- `lib/screens/quiz_screen.dart` - Placeholder
- `lib/screens/review_screen.dart` - Placeholder
- `lib/screens/progress_screen.dart` - Placeholder

## Step 6: Create Providers

### `lib/providers/word_provider.dart`
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/word.dart';

class WordBank {
  final List<Word> allWords;
  final List<String> themes;
  final Map<String, List<Word>> wordsByTheme;
  final Map<int, List<Word>> wordsByGrade;

  WordBank({
    required this.allWords,
    required this.themes,
    required this.wordsByTheme,
    required this.wordsByGrade,
  });
}

Future<WordBank> _loadWordBank() async {
  final jsonString = await rootBundle.loadString('assets/words.json');
  final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
  final words = jsonList.map((e) => Word.fromJson(e as Map<String, dynamic>)).toList();
  
  final themes = words.map((w) => w.theme).toSet().toList()..sort();
  final wordsByTheme = <String, List<Word>>{};
  final wordsByGrade = <int, List<Word>>{};
  
  for (final w in words) {
    wordsByTheme.putIfAbsent(w.theme, () => []).add(w);
    wordsByGrade.putIfAbsent(w.grade, () => []).add(w);
  }
  
  return WordBank(allWords: words, themes: themes, wordsByTheme: wordsByTheme, wordsByGrade: wordsByGrade);
}

final wordBankProvider = FutureProvider<WordBank>((ref) => _loadWordBank());
```

### `lib/providers/progress_provider.dart`
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../models/progress.dart';

final progressBoxProvider = Provider<Box<WordProgress>>((ref) {
  return Hive.box<WordProgress>('progress');
});

final allProgressProvider = Provider<Map<String, WordProgress>>((ref) {
  final box = ref.watch(progressBoxProvider);
  final map = <String, WordProgress>{};
  for (final p in box.values) {
    map[p.word] = p;
  }
  return map;
});

final favoriteWordsProvider = Provider<List<WordProgress>>((ref) {
  final box = ref.watch(progressBoxProvider);
  return box.values.where((p) => p.isFavorite).toList();
});

final reviewWordsProvider = Provider<List<WordProgress>>((ref) {
  final box = ref.watch(progressBoxProvider);
  return box.values.where((p) => !p.isMastered).toList()
    ..sort((a, b) => a.lastReviewed.compareTo(b.lastReviewed));
});
```

## Verification
1. `flutter pub get` succeeds
2. `flutter analyze` has no errors
3. App builds without errors
