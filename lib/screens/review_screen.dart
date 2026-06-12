import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../models/word.dart';
import '../models/progress.dart';
import '../providers/progress_provider.dart';
import '../providers/word_provider.dart';
import 'flashcard_screen.dart';

class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoriteWordsProvider);
    final reviewList = ref.watch(reviewWordsProvider);
    final bankAsync = ref.watch(wordBankProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('复习本'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            TabBar(
              tabs: [
                Tab(text: '收藏 (${favorites.length})'),
                Tab(text: '需复习 (${reviewList.length})'),
              ],
            ),
            Expanded(
              child: bankAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('加载失败: $e')),
                data: (bank) {
                  return TabBarView(
                    children: [
                      _buildFavoritesList(context, favorites, bank),
                      _buildReviewList(context, reviewList, bank),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoritesList(
    BuildContext context,
    List<WordProgress> favorites,
    dynamic bank,
  ) {
    if (favorites.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('还没有收藏的单词', style: TextStyle(fontSize: 16)),
            Text('在闪卡页面点击 ♥ 收藏'),
          ],
        ),
      );
    }

    final wordMap = _buildWordMap(bank);

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: favorites.length,
      itemBuilder: (context, index) {
        final fp = favorites[index];
        final word = wordMap[fp.word];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.favorite, color: Colors.red),
            title: Text(
              fp.word,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            subtitle: Text(word?.meaning ?? ''),
            trailing: IconButton(
              icon: const Icon(Icons.favorite, color: Colors.red),
              onPressed: () {
                fp.isFavorite = false;
                Hive.box<String>('progress').put(fp.word, fp.toJsonString());
              },
            ),
            onTap: () {
              if (word != null) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FlashcardScreen(reviewWords: [word]),
                  ),
                );
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildReviewList(
    BuildContext context,
    List<WordProgress> reviewList,
    dynamic bank,
  ) {
    if (reviewList.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 64, color: Colors.green),
            SizedBox(height: 16),
            Text('没有需要复习的单词', style: TextStyle(fontSize: 16)),
            Text('继续学习新单词吧！'),
          ],
        ),
      );
    }

    final wordMap = _buildWordMap(bank);
    final reviewWords = reviewList
        .map((p) => wordMap[p.word])
        .whereType<Word>()
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                if (reviewWords.isNotEmpty) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => FlashcardScreen(reviewWords: reviewWords),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.play_arrow),
              label: Text('开始复习 (${reviewWords.length})'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: reviewList.length,
            itemBuilder: (context, index) {
              final p = reviewList[index];
              final word = wordMap[p.word];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: p.accuracy >= 0.5
                        ? Colors.orange[100]
                        : Colors.red[100],
                    child: Text(
                      '${(p.accuracy * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: p.accuracy >= 0.5 ? Colors.orange : Colors.red,
                      ),
                    ),
                  ),
                  title: Text(
                    p.word,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  subtitle: Text(word?.meaning ?? ''),
                  trailing: Text(
                    '错${p.wrongCount}次',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Map<String, Word> _buildWordMap(dynamic bank) {
    final map = <String, Word>{};
    // bank has allWords which is List<Word>
    // ignore: avoid_dynamic_calls
    final words = bank.allWords as List<Word>;
    for (final w in words) {
      map[w.word] = w;
    }
    return map;
  }
}
