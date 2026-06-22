import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../models/progress.dart';

final progressBoxProvider = Provider<Box<String>>((ref) {
  return Hive.box<String>('progress');
});

final allProgressProvider = Provider<Map<String, WordProgress>>((ref) {
  final box = ref.watch(progressBoxProvider);
  final map = <String, WordProgress>{};
  for (final entry in box.toMap().entries) {
    map[entry.key] = WordProgress.fromJsonString(entry.value);
  }
  return map;
});

final favoriteWordsProvider = Provider<List<WordProgress>>((ref) {
  final box = ref.watch(progressBoxProvider);
  return box.toMap().entries
      .map((e) => WordProgress.fromJsonString(e.value))
      .where((p) => p.isFavorite)
      .toList();
});

final reviewWordsProvider = Provider<List<WordProgress>>((ref) {
  final box = ref.watch(progressBoxProvider);
  return box.toMap().entries
      .map((e) => WordProgress.fromJsonString(e.value))
      .where((p) => !p.isMastered)
      .toList()
    ..sort((a, b) => a.lastReviewed.compareTo(b.lastReviewed));
});

final wordProgressProvider =
    Provider.family<WordProgress?, String>((ref, String word) {
  final box = ref.watch(progressBoxProvider);
  final s = box.get(word);
  return s != null ? WordProgress.fromJsonString(s) : null;
});

final statsProvider =
    Provider<({int totalWords, int masteredWords, int reviewWords, int favoriteWords})>(
  (ref) {
    final box = ref.watch(progressBoxProvider);
    final all = box.toMap().entries.map((e) => WordProgress.fromJsonString(e.value));
    return (
      totalWords: all.length,
      masteredWords: all.where((p) => p.isMastered).length,
      reviewWords: all.where((p) => !p.isMastered).length,
      favoriteWords: all.where((p) => p.isFavorite).length,
    );
  },
);

class ProgressNotifier extends StateNotifier<Map<String, WordProgress>> {
  final Box<String> _box;

  ProgressNotifier(this._box) : super({}) {
    _loadFromBox();
  }

  void _loadFromBox() {
    final map = <String, WordProgress>{};
    for (final entry in _box.toMap().entries) {
      map[entry.key] = WordProgress.fromJsonString(entry.value);
    }
    state = map;
  }

  void updateWord(String word, {required bool correct}) {
    final existing = _box.get(word);
    WordProgress progress;
    if (existing == null) {
      progress = WordProgress(word: word).increment(correct: correct);
    } else {
      progress = WordProgress.fromJsonString(existing);
      progress.increment(correct: correct);
    }
    _box.put(word, progress.toJsonString());
    state = {...state, word: progress};
  }

  void toggleFavorite(String word) {
    final existing = _box.get(word);
    WordProgress progress;
    if (existing == null) {
      progress = WordProgress(word: word, isFavorite: true);
    } else {
      progress = WordProgress.fromJsonString(existing);
      progress.isFavorite = !progress.isFavorite;
    }
    _box.put(word, progress.toJsonString());
    state = {...state, word: progress};
  }

  bool isFavorite(String word) {
    final progress = state[word];
    return progress?.isFavorite ?? false;
  }
}

final progressNotifierProvider =
    StateNotifierProvider<ProgressNotifier, Map<String, WordProgress>>((ref) {
  final box = ref.watch(progressBoxProvider);
  return ProgressNotifier(box);
});
