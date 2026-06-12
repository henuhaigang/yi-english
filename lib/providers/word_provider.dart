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

  List<Word> filter({String? theme, int? grade}) {
    var result = allWords;
    if (theme != null && theme.isNotEmpty) {
      result = wordsByTheme[theme] ?? [];
    }
    if (grade != null) {
      result = result.where((w) => w.grade == grade).toList();
    }
    return result;
  }
}

Future<WordBank> _loadWordBank() async {
  final jsonString = await rootBundle.loadString('assets/words.json');
  final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
  final words =
      jsonList.map((e) => Word.fromJson(e as Map<String, dynamic>)).toList();

  final themes = words.map((w) => w.theme).toSet().toList()..sort();
  final wordsByTheme = <String, List<Word>>{};
  final wordsByGrade = <int, List<Word>>{};

  for (final w in words) {
    wordsByTheme.putIfAbsent(w.theme, () => []).add(w);
    wordsByGrade.putIfAbsent(w.grade, () => []).add(w);
  }

  return WordBank(
    allWords: words,
    themes: themes,
    wordsByTheme: wordsByTheme,
    wordsByGrade: wordsByGrade,
  );
}

final wordBankProvider = FutureProvider<WordBank>((ref) => _loadWordBank());

final filteredWordsProvider = Provider.family<List<Word>, ({String? theme, int? grade})>((ref, filter) {
  final bank = ref.watch(wordBankProvider).valueOrNull;
  if (bank == null) return [];
  return bank.filter(theme: filter.theme, grade: filter.grade);
});

final themeWordCountProvider = Provider.family<int, String>((ref, theme) {
  final bank = ref.watch(wordBankProvider).valueOrNull;
  if (bank == null) return 0;
  return bank.wordsByTheme[theme]?.length ?? 0;
});
