---
name: yi-english-polish
description: |
  Polish the Yi English app: apply child-friendly theming, add animations,
  expand the word bank to 200+ words, and run final integration tests.
  Run LAST, after all other yi-english-* skills are complete.
---

# Yi English - Polish & Completion

## Step 1: Child-Friendly Theme

Update the theme in `lib/app.dart`:

```dart
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF42A5F5),  // Bright blue
    brightness: Brightness.light,
  ),
  scaffoldBackgroundColor: const Color(0xFFF0F8FF),  // Alice blue
  fontFamily: 'PingFang SC',
  textTheme: const TextTheme(
    headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
    headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
    titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
    titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
    bodyLarge: TextStyle(fontSize: 20),
    bodyMedium: TextStyle(fontSize: 16),
  ),
  cardTheme: CardTheme(
    elevation: 4,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    margin: const EdgeInsets.all(12),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    ),
  ),
  chipTheme: ChipThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  ),
)
```

## Step 2: Animations & Feedback

- **Card transitions**: Use `AnimatedSwitcher` with `FadeTransition` + `ScaleTransition` when swiping words
- **Correct answer**: Green glow + checkmark + subtle confetti (`confetti_widget`)
- **Wrong answer**: Red shake animation
- **Favorite toggle**: Heart icon with scale bounce animation
- **Phoneme highlight**: Smooth color transition (0.3s)
- **Page transitions**: `SlideTransition` between bottom nav tabs
- **Loading state**: Skeleton shimmer using `flutter_animate`

## Step 3: Sound Effects (Optional)

Add subtle sound effects for interactions:
- Correct answer: short cheerful ding
- Wrong answer: gentle buzz
- Button tap: soft click
- Confetti sound on achievement

Use `AudioPlayer` from `audioplayers` package if desired, or skip if keeping it simple.

## Step 4: Expand Word Bank

Grow `assets/words.json` from 50 to 200+ words.

Add these additional themes:

| Theme | New Words |
|-------|-----------|
| **transport** | bus, car, bike, plane, train, boat, taxi, truck, ship, helicopter |
| **clothes** | hat, shoes, shirt, socks, dress, coat, pants, skirt, gloves, scarf |
| **house** | door, window, table, chair, bed, sofa, lamp, clock, mirror, shelf |
| **nature** | sun, moon, star, tree, flower, rain, snow, cloud, wind, river |
| **school** | book, pen, pencil, ruler, bag, desk, teacher, student, class, bell |
| **toys** | ball, doll, kite, block, robot, puzzle, drum, bear, car, train |
| **weather** | sunny, rainy, cloudy, windy, snowy, hot, cold, warm, cool, storm |
| **time** | morning, noon, night, today, week, month, year, clock, hour, day |
| **people** | father, mother, brother, sister, baby, friend, doctor, driver, cook, farmer |
| **actions (verbs)** | run, jump, eat, drink, sleep, read, write, sing, dance, draw |

For each new word, ensure `mappings` correctly handle digraphs and silent letters:
- `light`: l→/l/, igh→/aɪ/, t→/t/
- `night`: n→/n/, igh→/aɪ/, t→/t/
- `phone`: ph→/f/, o→/əʊ/, n→/n/, e→silent (skip)
- `write`: wr→/r/, i→/aɪ/, t→/t/, e→silent
- `know`: kn→/n/, ow→/əʊ/
- `teacher`: t→/t/, ea→/i:/, ch→/tʃ/, er→/ə/
- `read`: r→/r/, ea→/i:/
- `bread`: r→/r/, ea→/e/, d→/d/

## Step 5: Final Integration Test

Run these checks:

```bash
# Static analysis
flutter analyze

# Build for iOS
flutter build ios --no-codesign

# Build for Android
flutter build apk --debug
```

### Manual Test Checklist:
- [ ] App launches without crash
- [ ] All 5 bottom nav tabs render correctly
- [ ] Home screen shows all themes with word counts
- [ ] Flashcard: swipe left/right changes words
- [ ] Flashcard: tap phoneme → letters highlight
- [ ] Flashcard: TTS plays word and phoneme sounds
- [ ] Flashcard: favorite toggle works and persists
- [ ] Quiz: all 4 types display correctly
- [ ] Quiz: answers are scored correctly
- [ ] Quiz: progress bar updates
- [ ] Review: favorites tab shows favorited words
- [ ] Review: review tab shows low-accuracy words
- [ ] Progress: stats display correctly
- [ ] Progress: achievements unlock properly
- [ ] Phoneme-letter mapping is correct for all words
- [ ] No console errors or warnings
