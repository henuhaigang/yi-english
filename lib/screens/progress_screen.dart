import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/word.dart';
import '../models/progress.dart';
import '../providers/progress_provider.dart';
import '../providers/word_provider.dart';
import 'flashcard_screen.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statsProvider);
    final bankAsync = ref.watch(wordBankProvider);
    final progressMap = ref.watch(allProgressProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('学习进度'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: bankAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载失败: $e')),
        data: (bank) {
          final reviewWordsList = ref.watch(reviewWordsProvider);
          final reviewWordObjects = reviewWordsList
              .map((p) => bank.allWords.where((w) => w.word == p.word))
              .expand((w) => w)
              .toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatsGrid(context, stats),
                const SizedBox(height: 16),
                _buildReviewButton(context, reviewWordObjects),
                const SizedBox(height: 16),
                _buildThemeProgress(context, bank, progressMap),
                const SizedBox(height: 24),
                _buildAchievements(context, stats),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatsGrid(
    BuildContext context,
    ({int totalWords, int masteredWords, int reviewWords, int favoriteWords}) stats,
  ) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.6,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: [
        _StatCard(
          icon: Icons.menu_book,
          label: '总单词',
          value: '${stats.totalWords}',
          color: Colors.blue,
        ),
        _StatCard(
          icon: Icons.check_circle,
          label: '已掌握',
          value: '${stats.masteredWords}',
          color: Colors.green,
        ),
        _StatCard(
          icon: Icons.replay,
          label: '需复习',
          value: '${stats.reviewWords}',
          color: Colors.orange,
        ),
        _StatCard(
          icon: Icons.favorite,
          label: '已收藏',
          value: '${stats.favoriteWords}',
          color: Colors.red,
        ),
      ],
    );
  }

  Widget _buildReviewButton(BuildContext context, List<Word> reviewWords) {
    if (reviewWords.isEmpty) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => FlashcardScreen(reviewWords: reviewWords),
            ),
          );
        },
        icon: const Icon(Icons.replay),
        label: Text('复习薄弱词 (${reviewWords.length})'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildThemeProgress(
    BuildContext context,
    WordBank bank,
    Map<String, WordProgress> progressMap,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '主题掌握度',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        ...bank.themes.map((theme) {
          final words = bank.wordsByTheme[theme] ?? [];
          final total = words.length;
          final mastered = words.where((w) {
            final prog = progressMap[w.word];
            return prog != null && prog.isMastered;
          }).length;
          final pct = total == 0 ? 0.0 : mastered / total;

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(theme, style: const TextStyle(fontSize: 16)),
                    Text(
                      '$mastered/$total',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 12,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      pct >= 0.8
                          ? Colors.green
                          : (pct >= 0.5 ? Colors.orange : Colors.red),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildAchievements(
    BuildContext context,
    ({int totalWords, int masteredWords, int reviewWords, int favoriteWords}) stats,
  ) {
    final achievements = [
      _AchievementData(
        icon: '1',
        name: '初出茅庐',
        desc: '学会 10 个单词',
        unlocked: stats.masteredWords >= 10,
      ),
      _AchievementData(
        icon: '2',
        name: '小有成就',
        desc: '学会 50 个单词',
        unlocked: stats.masteredWords >= 50,
      ),
      _AchievementData(
        icon: '3',
        name: '单词达人',
        desc: '学会 100 个单词',
        unlocked: stats.masteredWords >= 100,
      ),
      _AchievementData(
        icon: '4',
        name: '初试啼声',
        desc: '完成首次测验',
        unlocked: stats.totalWords > 0,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '成就',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        ...achievements.map((a) => Card(
              child: ListTile(
                leading: Text(a.icon, style: const TextStyle(fontSize: 32)),
                title: Text(
                  a.name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: a.unlocked ? null : Colors.grey,
                  ),
                ),
                subtitle: Text(a.desc),
                trailing: Icon(
                  a.unlocked ? Icons.check_circle : Icons.lock,
                  color: a.unlocked ? Colors.green : Colors.grey,
                ),
              ),
            )),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _AchievementData {
  final String icon;
  final String name;
  final String desc;
  final bool unlocked;

  _AchievementData({
    required this.icon,
    required this.name,
    required this.desc,
    required this.unlocked,
  });
}
