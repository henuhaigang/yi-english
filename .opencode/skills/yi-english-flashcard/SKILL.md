---
name: yi-english-flashcard
description: |
  Build the flashcard browsing screen with interactive phoneme-letter highlighting.
  Use AFTER yi-english-setup is complete. Implements: WordCard widget, PhonemeBar
  with tap-to-highlight interaction, TTS pronunciation, swipe navigation, card flip
  animation, and theme/category filtering.
---

# Yi English - Flashcard Screen

## Step 1: WordCard Widget

Create `lib/widgets/word_card.dart`.

A card showing:
- Top: Large image placeholder (colored container with emoji or icon)
- Middle: The word in large bold text
- Below word: A PhonemeBar showing clickable phoneme symbols
- Bottom: Chinese meaning (smaller, gray)

Card should have rounded corners, elevation, and be centrally aligned.

## Step 2: PhonemeBar - Phoneme-Letter Interaction

Create `lib/widgets/phoneme_bar.dart`.

This is the KEY interactive component. Layout:

```
[ /ʃ/ ] [ /i:/ ] [ /p/ ]
    ↕        ↕        ↕
   sh       ee        p       ← letters highlight on tap
```

Implementation:
- `PhonemeBar` takes `List<PhonemeMapping>` and callback `onPhonemeTapped(int index)`
- Each phoneme is displayed as a tappable Chip/Container
- When tapped, the corresponding letter range (start..end) in the word should highlight
- Track `selectedIndex` state (null = none selected)

### Highlight mechanism:

The word above the PhonemeBar should be rendered as individual `TextSpan` characters in a `RichText`. Each character gets styled based on whether it falls within the selected mapping range:

- Selected: colored background (e.g., amber), bold, larger font
- Not selected: normal color, normal weight

Build a helper method `buildWordWithHighlight(String word, List<PhonemeMapping> mappings, int? selectedIndex)` that returns a `RichText` or `Row` of `Text` widgets.

## Step 3: TTS Integration

Create `lib/services/tts_service.dart`:

```dart
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();

  TtsService() {
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.4); // slower for children
    _tts.setPitch(1.1);
  }

  Future<void> speakWord(String word) async {
    await _tts.stop();
    await _tts.speak(word);
  }

  Future<void> speakPhoneme(String phoneme) async {
    // Strips slashes and speaks the IPA-like sound
    final clean = phoneme.replaceAll('/', '');
    await _tts.stop();
    await _tts.speak(clean);
  }

  void dispose() {
    _tts.stop();
  }
}
```

## Step 4: Flashcard Screen

Update `lib/screens/flashcard_screen.dart`.

### States:
- **Theme/Grade selector** at top: horizontal chips or dropdown
- **Swipeable card area** in center
- **Navigation dots** below card
- **Bottom action bar**: Speaker button, Favorite toggle, Flip button, "Know/Don't Know" buttons

### Swipe Logic:
- Track `currentIndex` in the filtered word list
- Swipe left/right or tap prev/next arrows
- Animate transitions with `PageView` or custom `AnimatedSwitcher`

### Layout:
```
┌──────────────────────────────┐
│  [Animals ▼] [Grade 1 ▼]     │  ← Filter chips
├──────────────────────────────┤
│                              │
│        ┌──────────┐          │
│        │   🐱     │          │  ← Image area
│        │          │          │
│        │   cat    │          │  ← Word with highlighted letters
│        │  /k/ /æ/ /t/       │  ← PhonemeBar (tappable)
│        │   猫     │          │  ← Chinese meaning
│        └──────────┘          │
│                              │
│   ◀   ○ ○ ○ ○ ○   ▶        │  ← Dots indicator
│                              │
│  🔊  ♥  🔄  ✓   ✗          │  ← Action buttons
└──────────────────────────────┘
```

### Action Handlers:
- **🔊**: Call `TtsService.speakWord(word)`
- **♥**: Toggle favorite in Hive
- **🔄**: Flip card (show/hide Chinese meaning, or show phoneme info)
- **✓**: Mark as "known" (increment correct count)
- **✗**: Mark as "need review" (increment wrong count)

## Step 5: Card Flip Animation

Use `AnimatedSwitcher` or `Transform` with `Matrix4.identity()..setEntry(1, 1, -1)` for a 3D flip effect.

- Front: Image + English word
- Back: Phonetic + Chinese meaning

## Step 6: Home Screen

Update `lib/screens/home_screen.dart`.

Grid layout showing all themes as large cards with icons:

```
┌──────┐ ┌──────┐ ┌──────┐
│ 🐾  │ │ 🎨  │ │ 🍎  │
│ 动物 │ │ 颜色 │ │ 水果 │
│ 10词  │ │ 10词  │ │ 10词  │
└──────┘ └──────┘ └──────┘
┌──────┐ ┌──────┐ ┌──────┐
│ 👤  │ │ 🍔  │ │ ...  │
│ 身体 │ │ 食物 │ │      │
│ 10词  │ │ 10词  │ │      │
└──────┘ └──────┘ └──────┘
```

Tapping a theme navigates to the flashcard screen with that theme pre-selected.

## Verification
1. Words display correctly with images (emoji fallback)
2. Tapping a phoneme highlights the corresponding letter(s) in the word
3. TTS plays word and individual phoneme sounds
4. Swipe changes words smoothly
5. Favorite toggle persists across app restarts
