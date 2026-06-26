import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/word.dart';
import '../providers/word_provider.dart';
import '../providers/progress_provider.dart';
import '../services/tts_service.dart';

enum QuizType { pictureChoice, chineseChoice, listeningChoice, spelling }

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen>
    with SingleTickerProviderStateMixin {
  final TtsService _tts = TtsService();
  late AnimationController _partyController;
  late Animation<double> _partyScale;
  QuizType _quizType = QuizType.pictureChoice;

  List<Word> _questions = [];
  int _currentQuestion = 0;
  int _correctCount = 0;
  int? _selectedAnswer;
  bool _answered = false;
  String? _selectedTheme;
  bool _showParty = false;

  @override
  void initState() {
    super.initState();
    _partyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _partyScale = Tween<double>(begin: 0.5, end: 1.5).animate(
      CurvedAnimation(parent: _partyController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _tts.dispose();
    _partyController.dispose();
    super.dispose();
  }

  void _startQuiz() {
    final bank = ref.read(wordBankProvider).valueOrNull;
    if (bank == null) return;

    final pool = _selectedTheme != null
        ? (bank.wordsByTheme[_selectedTheme] ?? [])
        : bank.allWords;

    final random = Random();
    final shuffled = List<Word>.from(pool)..shuffle(random);
    setState(() {
      _questions = shuffled.take(10).toList();
      _currentQuestion = 0;
      _correctCount = 0;
      _selectedAnswer = null;
      _answered = false;
    });

    if (_quizType == QuizType.listeningChoice) {
      _tts.speakWord(_questions[0].word);
    }
  }

  Word? get _currentWord =>
      _questions.isEmpty ? null : _questions[_currentQuestion];
  bool get _isFinished =>
      _questions.isNotEmpty && _currentQuestion >= _questions.length;

  List<String> _generateOptions(Word correct, int count) {
    final bank = ref.read(wordBankProvider).valueOrNull;
    if (bank == null) return [correct.word];

    final pool = bank.wordsByTheme[correct.theme] ?? bank.allWords;
    final others = pool.where((w) => w.word != correct.word).toList()
      ..shuffle(Random());
    final need = (count - 1).clamp(0, others.length);
    final options = others.take(need).map((w) => w.word).toList();
    options.add(correct.word);
    options.shuffle(Random());
    return options;
  }

  List<String> _generateChineseOptions(Word correct, int count) {
    final bank = ref.read(wordBankProvider).valueOrNull;
    if (bank == null) return [correct.meaning];

    final pool = bank.wordsByTheme[correct.theme] ?? bank.allWords;
    final others = pool.where((w) => w.word != correct.word).toList()
      ..shuffle(Random());
    final need = (count - 1).clamp(0, others.length);
    final options = others.take(need).map((w) => w.meaning).toList();
    options.add(correct.meaning);
    options.shuffle(Random());
    return options;
  }

  void _submitAnswer(int index, String selected, String correct) {
    if (_answered) return;
    final isCorrect = selected == correct;
    final word = _currentWord;

    setState(() {
      _selectedAnswer = index;
      _answered = true;
      if (isCorrect) _correctCount++;
    });

    if (isCorrect) {
      _tts.speakWord('Correct');
      _partyController.forward(from: 0);
    }

    if (word != null) {
      _saveProgress(word, isCorrect);
    }

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _currentQuestion++;
          _selectedAnswer = null;
          _answered = false;
        });
        if (_currentQuestion < _questions.length &&
            _quizType == QuizType.listeningChoice) {
          _tts.speakWord(_questions[_currentQuestion].word);
        } else if (_currentQuestion >= _questions.length) {
          final accuracy = _questions.isEmpty ? 0.0 : _correctCount / _questions.length;
          if (accuracy >= 0.8 && !_showParty) {
            _showParty = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _partyController.forward(from: 0);
            });
          }
        }
      }
    });
  }

  void _saveProgress(Word word, bool correct) {
    ref.read(progressNotifierProvider.notifier).updateWord(word.word, correct: correct);
  }

  @override
  Widget build(BuildContext context) {
    final bankAsync = ref.watch(wordBankProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('单词测验'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          bankAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载失败: $e')),
        data: (bank) {
          if (_questions.isEmpty && !_isFinished) {
            return _buildSetupScreen(context, bank);
          }
          if (_isFinished) {
            return _buildResultScreen();
          }
          return _buildQuizScreen(context);
        },
      ),
          AnimatedBuilder(
            animation: _partyScale,
            builder: (context, child) {
              return Opacity(
                opacity: _partyController.isCompleted ? 0 : 1,
                child: Transform.scale(
                  scale: _partyScale.value,
                  child: child,
                ),
              );
            },
            child: const SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: Center(
                child: Text('*', style: TextStyle(fontSize: 60)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetupScreen(BuildContext context, WordBank bank) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '选择测验类型',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 24),
          ...QuizType.values.map((type) {
            final labels = {
              QuizType.pictureChoice: '看图选词',
              QuizType.chineseChoice: '看中文选英文',
              QuizType.listeningChoice: '听音选词',
              QuizType.spelling: '拼写挑战',
            };
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() => _quizType = type);
                    _startQuiz();
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                  ),
                  child: Text(
                    labels[type]!,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 24),
          Text(
            _questions.isEmpty ? '准备开始' : '当前进度: $_correctCount/$_currentQuestion',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildQuizScreen(BuildContext context) {
    final word = _currentWord;
    if (word == null) return const SizedBox.shrink();
    final progress = (_currentQuestion / _questions.length);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Text(
            '${_currentQuestion + 1} / ${_questions.length}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _quizType == QuizType.spelling
                ? _buildSpellingQuiz(word)
                : _buildChoiceQuiz(word),
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceQuiz(Word word) {
    final isPicture = _quizType == QuizType.pictureChoice;
    final isListening = _quizType == QuizType.listeningChoice;

    final options = isPicture
        ? _generateOptions(word, 4)
        : (isListening
            ? _generateOptions(word, 4)
            : _generateChineseOptions(word, 4));

    final correctAnswer = isPicture || isListening ? word.word : word.meaning;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isPicture)
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Center(
              child: Text(
                '?',
                style: TextStyle(fontSize: 48),
              ),
            ),
          ),
        if (isListening)
          IconButton(
            onPressed: () => _tts.speakWord(word.word),
            icon: const Icon(Icons.volume_up, size: 48),
          ),
        if (!isPicture && !isListening)
          Text(
            word.meaning,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        const SizedBox(height: 8),
        Text(
          isPicture
              ? '选择正确的英文单词'
              : (isListening ? '选择你听到的单词' : '选择正确的英文'),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 24),
        ...List.generate(options.length, (i) {
          final isCorrect = options[i] == correctAnswer;
          Color? bgColor;
          if (_answered) {
            bgColor = isCorrect ? Colors.green[100] : (_selectedAnswer == i ? Colors.red[100] : null);
          }
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _submitAnswer(i, options[i], correctAnswer),
                style: ElevatedButton.styleFrom(
                  backgroundColor: bgColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  isPicture || isListening ? options[i] : options[i],
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSpellingQuiz(Word word) {
    return _SpellingQuizWidget(
      word: word,
      tts: _tts,
      onComplete: (correct) {
        setState(() {
          _answered = true;
          if (correct) _correctCount++;
        });
        _saveProgress(word, correct);
        if (correct) _tts.speakWord('Correct');
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            setState(() {
              _currentQuestion++;
              _answered = false;
            });
          }
        });
      },
    );
  }

  Widget _buildResultScreen() {
    final accuracy = _questions.isEmpty
        ? 0.0
        : _correctCount / _questions.length;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              accuracy >= 0.8 ? '太棒了！' : '继续加油！',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 24),
            Text(
              '$_correctCount / ${_questions.length}',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              '正确率: ${(accuracy * 100).toStringAsFixed(0)}%',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _questions = [];
                  _currentQuestion = 0;
                  _correctCount = 0;
                  _showParty = false;
                });
              },
              child: const Text('再来一次'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpellingQuizWidget extends StatefulWidget {
  final Word word;
  final TtsService tts;
  final ValueChanged<bool> onComplete;

  const _SpellingQuizWidget({
    required this.word,
    required this.tts,
    required this.onComplete,
  });

  @override
  State<_SpellingQuizWidget> createState() => _SpellingQuizWidgetState();
}

class _SpellingQuizWidgetState extends State<_SpellingQuizWidget> {
  late List<String?> _letters;
  int _currentPos = 0;

  @override
  void initState() {
    super.initState();
    _letters = List.filled(widget.word.word.length, null);
  }

  void _addLetter(String letter) {
    if (_currentPos >= _letters.length) return;
    setState(() {
      _letters[_currentPos] = letter;
      _currentPos++;
    });
  }

  void _removeLetter() {
    if (_currentPos <= 0) return;
    setState(() {
      _currentPos--;
      _letters[_currentPos] = null;
    });
  }

  void _submit() {
    final input = _letters.join();
    if (input.length != widget.word.word.length) return;
    final correct = input.toLowerCase() == widget.word.word.toLowerCase();
    widget.onComplete(correct);
  }

  List<String> _generateKeyboardLetters() {
    final correct = widget.word.word.toLowerCase().split('').toList()..shuffle(Random());
    final extra = 'abcdefghijklmnopqrstuvwxyz'.split('')..shuffle(Random());
    final result = <String>[];
    result.addAll(correct);
    result.addAll(extra.take((6 - correct.length).clamp(0, 26)));
    result.shuffle(Random());
    return result;
  }

  late final List<String> _keyboardLetters = _generateKeyboardLetters();

  @override
  Widget build(BuildContext context) {
    final allFilled = _letters.every((l) => l != null);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          widget.word.meaning,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          '点击字母拼出单词 (${widget.word.word.length} 个字母)',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.word.word.length, (i) {
            final filled = _letters[i] != null;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 44,
              height: 54,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: filled ? Colors.white : Colors.grey[100],
                border: Border.all(
                  color: filled
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey[300]!,
                  width: filled ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  _letters[i] ?? '',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: _keyboardLetters.map((letter) {
            return SizedBox(
              width: 44,
              height: 44,
              child: ElevatedButton(
                onPressed: () => _addLetter(letter),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  letter,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }).toList()
            ..add(
              SizedBox(
                width: 44,
                height: 44,
                child: ElevatedButton(
                  onPressed: _removeLetter,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: Colors.orange[100],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Icon(Icons.backspace, size: 20),
                ),
              ),
            ),
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: allFilled ? _submit : null,
          icon: const Icon(Icons.check),
          label: const Text('检查答案'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
          ),
        ),
      ],
    );
  }
}
