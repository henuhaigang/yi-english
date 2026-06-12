---
name: yi-english-progress
description: |
  Build the progress tracking, favorites, and review system. Use AFTER
  yi-english-quiz is complete. Implements: favorites list, review word list,
  daily stats, streak tracking, achievement badges, and the progress screen.
---

# Yi English - Progress & Review

## Step 1: Initialize Hive

In `lib/main.dart`, ensure Hive is initialized BEFORE the app runs:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appDocumentDir = await path_provider.getApplicationDocumentsDirectory();
  Hive.init(appDocumentDir.path);
  Hive.registerAdapter(WordProgressAdapter());
  await Hive.openBox<WordProgress>('progress');
  runApp(const ProviderScope(child: YiEnglishApp()));
}
```

Generate the Hive adapter. Run:
```bash
cd yi_english
flutter pub run build_runner build
```

## Step 2: Enhanced Progress Model

Extend `lib/models/progress.dart` to include daily stats:

```dart
@HiveType(typeId: 1)
class DailyStats extends HiveObject {
  @HiveField(0)
  final DateTime date;

  @HiveField(1)
  int wordsLearned;

  @HiveField(2)
  int quizCorrect;

  @HiveField(3)
  int quizTotal;

  DailyStats({
    required this.date,
    this.wordsLearned = 0,
    this.quizCorrect = 0,
    this.quizTotal = 0,
  });
}
```

## Step 3: Progress Provider

Create `lib/providers/stats_provider.dart`:

```dart
class StatsState {
  final int totalWords;
  final int masteredWords;
  final int streakDays;
  final int todayLearned;
  final double todayAccuracy;
  final Map<String, int> wordsByTheme;
  final List<DailyStats> dailyHistory;
}
```

Logic:
- `streakDays`: Count consecutive days (going back from today) where at least 1 word was reviewed
- `todayAccuracy`: correct / total for today
- `wordsByTheme`: count of mastered words per theme

## Step 4: Review Screen

Update `lib/screens/review_screen.dart`.

Two tabs:
1. **Favorites (收藏)**
   - Grid/list of favorited words
   - Each item: word + meaning + unfavorite button
   - Tap word to open flashcard

2. **Need Review (需复习)**
   - List of words with accuracy < 70% or wrong > 2
   - Sorted by last reviewed (oldest first)
   - "Start Review" button: enters flashcard mode with only review words

## Step 5: Progress Screen

Update `lib/screens/progress_screen.dart`.

Display:
```
┌──────────────────────────────┐
│  📊 学习统计                  │
│                              │
│  ┌──┐ ┌──┐ ┌──┐ ┌──┐      │
│  │50 │ │30 │ │5 │ │80%│     │
│  │总词│ │掌握│ │连续│ │正确│  │
│  └──┘ └──┘ └──┘ └──┘      │
│                              │
│  主题掌握度:                  │
│  动物 ████████░░ 80%         │
│  颜色 ██████░░░░ 60%         │
│  水果 ████░░░░░░ 40%         │
│                              │
│  近7天学习:                   │
│  █  ██  █  ███  ██  █  ██   │
│  一  二  三  四  五  六  日  │
│                              │
│  🏆 成就                      │
│  [✓] 初出茅庐 - 学会10个词   │
│  [ ] 小有成就 - 学会50个词   │
│  [ ] 坚持不懈 - 连续7天打卡  │
└──────────────────────────────┘
```

Achievement badges:
- 初出茅庐: 10 words mastered
- 小有成就: 50 words mastered  
- 单词达人: 100 words mastered
- 坚持不懈: 7-day streak
- 雷打不动: 30-day streak
- 学霸: 90%+ accuracy in 50+ quizzes

## Step 6: Background Sync

Ensure progress is saved to Hive after every action:
- After marking known/unknown on flashcard
- After each quiz question
- After toggling favorite

## Verification
1. Favorites persist and display correctly
2. Review list auto-populates with low-accuracy words
3. Daily stats update after each session
4. Streak counter works across days
5. Achievements unlock correctly
