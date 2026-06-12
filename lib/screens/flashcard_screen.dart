import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../models/word.dart';
import '../models/progress.dart';
import '../providers/word_provider.dart';
import '../services/tts_service.dart';
import '../widgets/word_card.dart';
import '../widgets/phoneme_bar.dart';

class FlashcardScreen extends ConsumerStatefulWidget {
  final String? initialTheme;
  final int? initialGrade;
  final List<Word>? reviewWords;

  const FlashcardScreen({
    super.key,
    this.initialTheme,
    this.initialGrade,
    this.reviewWords,
  });

  @override
  ConsumerState<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends ConsumerState<FlashcardScreen>
    with SingleTickerProviderStateMixin {
  final TtsService _tts = TtsService();
  int _currentIndex = 0;
  int? _selectedPhonemeIndex;
  bool _isFlipped = false;
  String? _selectedTheme;
  int? _selectedGrade;
  String _searchQuery = '';
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  late PageController _pageController;
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  List<Word> _words = [];
  bool _isAutoPlaying = false;
  Timer? _autoPlayTimer;

  @override
  void initState() {
    super.initState();
    _selectedTheme = widget.initialTheme;
    _selectedGrade = widget.initialGrade;
    _pageController = PageController();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _flipAnimation = CurvedAnimation(
      parent: _flipController,
      curve: Curves.easeInOut,
    );
  }

  void _startAutoPlay() {
    _isAutoPlaying = true;
    _autoPlayTimer?.cancel();
    _playCurrentAndAdvance();
  }

  void _stopAutoPlay() {
    _isAutoPlaying = false;
    _autoPlayTimer?.cancel();
  }

  void _playCurrentAndAdvance() {
    if (!_isAutoPlaying || _words.isEmpty) return;
    final word = _currentWord;
    if (word != null) {
      _tts.speakWord(word.word);
    }
    _autoPlayTimer = Timer(const Duration(seconds: 4), () {
      if (_isAutoPlaying && mounted) {
        _nextWord();
        _playCurrentAndAdvance();
      }
    });
  }

  @override
  void dispose() {
    _tts.dispose();
    _pageController.dispose();
    _flipController.dispose();
    _autoPlayTimer?.cancel();
    super.dispose();
  }

  void _loadWords() {
    if (widget.reviewWords != null) {
      _words = widget.reviewWords!;
    } else {
      final bank = ref.read(wordBankProvider).valueOrNull;
      if (bank == null) return;
      _words = bank.filter(theme: _selectedTheme, grade: _selectedGrade);
    }
    if (_searchQuery.isNotEmpty) {
      _words = _words
          .where((w) =>
              w.word.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              w.meaning.contains(_searchQuery))
          .toList();
    }
    if (_currentIndex >= _words.length) {
      _currentIndex = 0;
    }
  }

  Word? get _currentWord =>
      _words.isEmpty ? null : _words[_currentIndex];

  void _nextWord() {
    if (_currentIndex < _words.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedPhonemeIndex = null;
        _isFlipped = false;
        _flipController.reset();
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }



  void _toggleFavorite(Word word) {
    final box = Hive.box<String>('progress');
    final existing = box.get(word.word);
    if (existing == null) {
      box.put(word.word, WordProgress(word: word.word, isFavorite: true).toJsonString());
    } else {
      final p = WordProgress.fromJsonString(existing);
      p.isFavorite = !p.isFavorite;
      box.put(word.word, p.toJsonString());
    }
    setState(() {});
  }

  bool _isFavorite(Word word) {
    final box = Hive.box<String>('progress');
    final existing = box.get(word.word);
    if (existing == null) return false;
    return WordProgress.fromJsonString(existing).isFavorite;
  }

  void _markKnown(Word word) {
    final box = Hive.box<String>('progress');
    final existing = box.get(word.word);
    if (existing == null) {
      box.put(word.word, WordProgress(word: word.word).increment(correct: true).toJsonString());
    } else {
      final p = WordProgress.fromJsonString(existing);
      p.increment(correct: true);
      box.put(word.word, p.toJsonString());
    }
    _nextWord();
  }

  void _markUnknown(Word word) {
    final box = Hive.box<String>('progress');
    final existing = box.get(word.word);
    if (existing == null) {
      box.put(word.word, WordProgress(word: word.word).increment(correct: false).toJsonString());
    } else {
      final p = WordProgress.fromJsonString(existing);
      p.increment(correct: false);
      box.put(word.word, p.toJsonString());
    }
    _nextWord();
  }

  @override
  Widget build(BuildContext context) {
    final bankAsync = ref.watch(wordBankProvider);

    return Scaffold(
      appBar: AppBar(
        title: _showSearch
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: '搜索单词...',
                  border: InputBorder.none,
                ),
                onChanged: (v) {
                  setState(() => _searchQuery = v);
                },
              )
            : const Text('单词闪卡'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchQuery = '';
                  _searchController.clear();
                }
              });
            },
          ),
        ],
      ),
      body: bankAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载失败: $e')),
        data: (_) {
          _loadWords();
          if (_words.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('暂无单词', style: TextStyle(fontSize: 18)),
                  SizedBox(height: 8),
                  Text('请选择其他分类'),
                ],
              ),
            );
          }

          return Column(
            children: [
              _buildFilterBar(context),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _words.length,
                  onPageChanged: (i) {
                    setState(() {
                      _currentIndex = i;
                      _selectedPhonemeIndex = null;
                    });
                  },
                  itemBuilder: (context, index) {
                    final w = _words[index];
                    return SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 20),
                            WordCard(
                              word: w,
                              selectedPhonemeIndex: _selectedPhonemeIndex,
                              flipAnimation: _flipAnimation,
                            ),
                            const SizedBox(height: 20),
                            PhonemeBar(
                              mappings: w.mappings,
                              selectedIndex: _selectedPhonemeIndex,
                              ttsService: _tts,
                              onTap: (i) {
                                setState(() {
                                  _selectedPhonemeIndex =
                                      _selectedPhonemeIndex == i ? null : i;
                                });
                              },
                            ),
                            const SizedBox(height: 8),
                            Text(
                              w.phonetic,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[500],
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildActionButtons(context, w),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context) {
    if (widget.reviewWords != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          '复习模式 · ${_words.length} 个待复习',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      );
    }

    final bank = ref.read(wordBankProvider).valueOrNull;
    if (bank == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            const Text('主题: ', style: TextStyle(fontWeight: FontWeight.w500)),
            ...bank.themes.map((theme) {
              final isSelected = theme == _selectedTheme;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(theme),
                  selected: isSelected,
                  onSelected: (s) {
                    setState(() {
                      _selectedTheme = s ? theme : null;
                      _currentIndex = 0;
                      _selectedPhonemeIndex = null;
                    });
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, Word word) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton.filled(
          onPressed: () => _tts.speakWord(word.word),
          icon: const Icon(Icons.volume_up),
          tooltip: '朗读',
        ),
        IconButton(
          onPressed: () => _toggleFavorite(word),
          icon: Icon(
            _isFavorite(word) ? Icons.favorite : Icons.favorite_border,
            color: _isFavorite(word) ? Colors.red : null,
          ),
          tooltip: '收藏',
        ),
        IconButton(
          onPressed: () {
            setState(() => _isFlipped = !_isFlipped);
            if (_isFlipped) {
              _flipController.forward(from: 0);
            } else {
              _flipController.reverse(from: 1);
            }
          },
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              _isFlipped ? Icons.flip_to_back : Icons.flip_to_front,
              key: ValueKey(_isFlipped),
            ),
          ),
          tooltip: '翻转卡片',
        ),
        IconButton(
          onPressed: () {
            if (_isAutoPlaying) {
              _stopAutoPlay();
            } else {
              _startAutoPlay();
            }
            setState(() {});
          },
          icon: Icon(
            _isAutoPlaying ? Icons.pause_circle : Icons.play_circle,
            color: _isAutoPlaying ? Colors.blue : null,
          ),
          tooltip: _isAutoPlaying ? '暂停播放' : '自动播放',
        ),
        IconButton(
          onPressed: () => _markKnown(word),
          icon: const Icon(Icons.check_circle, color: Colors.green),
          tooltip: '认识',
        ),
        IconButton(
          onPressed: () => _markUnknown(word),
          icon: const Icon(Icons.cancel, color: Colors.red),
          tooltip: '不认识',
        ),
      ],
    );
  }
}
