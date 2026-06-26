import 'package:hive/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/progress.dart';

final allProgressProvider = Provider<Map<String, WordProgress>>((ref) {
  return ref.watch(progressNotifierProvider);
});

final favoriteWordsProvider = Provider<List<WordProgress>>((ref) {
  final all = ref.watch(progressNotifierProvider);
  return all.values.where((p) => p.isFavorite).toList();
});

final reviewWordsProvider = Provider<List<WordProgress>>((ref) {
  final all = ref.watch(progressNotifierProvider);
  final list = all.values.where((p) => !p.isMastered).toList();
  list.sort((a, b) => a.lastReviewed.compareTo(b.lastReviewed));
  return list;
});

final wordProgressProvider =
    Provider.family<WordProgress?, String>((ref, String word) {
  final all = ref.watch(progressNotifierProvider);
  return all[word];
});

final statsProvider =
    Provider<({int totalWords, int masteredWords, int reviewWords, int favoriteWords})>(
  (ref) {
    final all = ref.watch(progressNotifierProvider);
    final values = all.values;
    return (
      totalWords: values.length,
      masteredWords: values.where((p) => p.isMastered).length,
      reviewWords: values.where((p) => !p.isMastered).length,
      favoriteWords: values.where((p) => p.isFavorite).length,
    );
  },
);

class ProgressNotifier extends StateNotifier<Map<String, WordProgress>> {
  ProgressNotifier() : super({}) {
    _loadFromHive();
  }

  void _loadFromHive() {
    final box = Hive.box<String>('progress');
    final map = <String, WordProgress>{};
    for (final entry in box.toMap().entries) {
      map[entry.key] = WordProgress.fromJsonString(entry.value);
    }
    if (map.isNotEmpty) state = map;
  }

  void _saveToHive(String word, WordProgress progress) {
    Hive.box<String>('progress').put(word, progress.toJsonString());
  }

  void updateWord(String word, {required bool correct}) {
    final progress = (state[word] ?? WordProgress(word: word))
        .increment(correct: correct);
    state = {...state, word: progress};
    _saveToHive(word, progress);
  }

  void toggleFavorite(String word) {
    final existing = state[word];
    final progress = existing != null
        ? WordProgress(
            word: existing.word,
            reviewCount: existing.reviewCount,
            correctCount: existing.correctCount,
            wrongCount: existing.wrongCount,
            isFavorite: !existing.isFavorite,
            lastReviewed: existing.lastReviewed,
            isMastered: existing.isMastered,
          )
        : WordProgress(word: word, isFavorite: true);
    state = {...state, word: progress};
    _saveToHive(word, progress);
  }

  bool isFavorite(String word) {
    final progress = state[word];
    return progress?.isFavorite ?? false;
  }
}

final progressNotifierProvider =
    StateNotifierProvider<ProgressNotifier, Map<String, WordProgress>>((ref) {
  return ProgressNotifier();
});
