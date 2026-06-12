---
name: yi-english-quiz
description: |
  Build the quiz/exercise module with 4 question types: picture-based multiple choice,
  Chinese-to-English multiple choice, listen-and-choose, and spelling challenge.
  Use AFTER yi-english-flashcard is complete.
---

# Yi English - Quiz Screen

## Step 1: Quiz Provider

Create `lib/providers/quiz_provider.dart`.

```dart
enum QuizType { pictureChoice, chineseChoice, listeningChoice, spelling }

class QuizState {
  final QuizType type;
  final Word currentWord;
  final List<String> options;   // for multiple choice
  final int? selectedIndex;
  final bool? isCorrect;
  final int totalQuestions;
  final int answeredQuestions;
  final int correctAnswers;
}
```

State management:
- `quizProvider` is a `StateNotifier<QuizState>`
- Start quiz with selected theme/grade and quiz type
- Pick random words from the filtered list
- Generate 4 options (1 correct + 3 random from same theme)
- Shuffle options
- Track `selectedIndex`, `isCorrect`, score

## Step 2: Picture-Based Multiple Choice

`lib/widgets/quiz_picture_choice.dart`

- Show large image/emoji for the word
- Show 4 English word options (buttons)
- On tap: highlight correct (green) / wrong (red)
- Auto-advance after brief delay

Layout:
```
  ┌──────────────────────┐
  │                      │
  │       🐱 (image)     │
  │                      │
  │  What word is this?  │
  │                      │
  │  ┌────┐ ┌────┐      │
  │  │dog │ │cat │ ← tap │
  │  └────┘ └────┘      │
  │  ┌────┐ ┌────┐      │
  │  │bird│ │fish│      │
  │  └────┘ └────┘      │
  │                      │
  │  Score: 3/5  ★★★    │
  └──────────────────────┘
```

## Step 3: Chinese-to-English Choice

`lib/widgets/quiz_chinese_choice.dart`

- Show Chinese meaning
- Show 4 English word options
- Same interaction as picture choice

## Step 4: Listen-and-Choose

`lib/widgets/quiz_listening_choice.dart`

- Auto-play TTS on question load
- Show replay button 🔊
- Show 4 English word options
- Same interaction

## Step 5: Spelling Challenge

`lib/widgets/quiz_spelling.dart`

- Show Chinese meaning and image
- Show blank spaces for each letter (like Hangman or Wordle-style boxes)
- Show a row of scrambled letter buttons below
- Tap letters to fill blanks, tap filled letters to remove
- Check answer button

Layout:
```
  ┌──────────────────────┐
  │                      │
  │       🐱             │
  │       猫             │
  │                      │
  │   ┌─┐ ┌─┐ ┌─┐       │
  │   │c│ │a│ │t│  ✓     │  ← Letter boxes
  │   └─┘ └─┘ └─┘       │
  │                      │
  │  [d] [o] [g] [c]     │  ← Scrambled keys
  │  [a] [t] [b] [i]     │
  │                      │
  │  [Check]  [Skip]    │
  └──────────────────────┘
```

## Step 6: Quiz Screen

Update `lib/screens/quiz_screen.dart`.

- Top: Quiz type selector (tab bar or chips: 看图选词 | 中译英 | 听音选词 | 拼写)
- Middle: Current question widget
- Bottom: Progress bar + Score display
- After 10 questions: Show result screen with accuracy and option to retry wrong answers

## Verification
1. All 4 quiz types work correctly
2. Correct/incorrect feedback displays properly
3. Score updates in real-time
4. Wrong answers get added to review list
