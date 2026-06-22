import 'dart:convert';

class WordProgress {
  final String word;
  int reviewCount;
  int correctCount;
  int wrongCount;
  bool isFavorite;
  DateTime lastReviewed;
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

  WordProgress increment({bool correct = true}) {
    reviewCount++;
    if (correct) {
      correctCount++;
    } else {
      wrongCount++;
    }
    lastReviewed = DateTime.now();
    if (reviewCount >= 10 && accuracy >= 0.8) {
      isMastered = true;
    } else if (accuracy < 0.5 && reviewCount >= 3) {
      isMastered = false;
    }
    return this;
  }

  Map<String, dynamic> toJson() => {
    'word': word,
    'reviewCount': reviewCount,
    'correctCount': correctCount,
    'wrongCount': wrongCount,
    'isFavorite': isFavorite,
    'lastReviewed': lastReviewed.toIso8601String(),
    'isMastered': isMastered,
  };

  factory WordProgress.fromJson(Map<String, dynamic> json) => WordProgress(
    word: json['word'] as String,
    reviewCount: json['reviewCount'] as int? ?? 0,
    correctCount: json['correctCount'] as int? ?? 0,
    wrongCount: json['wrongCount'] as int? ?? 0,
    isFavorite: json['isFavorite'] as bool? ?? false,
    lastReviewed: json['lastReviewed'] != null
        ? DateTime.parse(json['lastReviewed'] as String)
        : DateTime.now(),
    isMastered: json['isMastered'] as bool? ?? false,
  );

  String toJsonString() => json.encode(toJson());

  factory WordProgress.fromJsonString(String s) =>
      WordProgress.fromJson(json.decode(s) as Map<String, dynamic>);
}

class DailyStats {
  final DateTime date;
  int wordsLearned;
  int quizCorrect;
  int quizTotal;

  DailyStats({
    required this.date,
    this.wordsLearned = 0,
    this.quizCorrect = 0,
    this.quizTotal = 0,
  });

  double get accuracy => quizTotal == 0 ? 0 : quizCorrect / quizTotal;

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'wordsLearned': wordsLearned,
    'quizCorrect': quizCorrect,
    'quizTotal': quizTotal,
  };

  factory DailyStats.fromJson(Map<String, dynamic> json) => DailyStats(
    date: DateTime.parse(json['date'] as String),
    wordsLearned: json['wordsLearned'] as int? ?? 0,
    quizCorrect: json['quizCorrect'] as int? ?? 0,
    quizTotal: json['quizTotal'] as int? ?? 0,
  );
}
