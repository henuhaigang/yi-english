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

  bool get isSilent => phoneme.isEmpty;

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

  List<String> get phonemes =>
      mappings.where((m) => !m.isSilent).map((m) => m.phoneme).toList();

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
