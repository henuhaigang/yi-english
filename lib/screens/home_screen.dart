import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/word_provider.dart';
import 'flashcard_screen.dart';

const _themeIcons = {
  'animals': '🐾',
  'colors': '🎨',
  'fruits': '🍎',
  'body': '👤',
  'food': '🍔',
  'house': '🏠',
  'school': '📚',
  'weather': '🌤️',
  'transport': '🚗',
  'actions': '🏃',
  'people': '👨‍👩‍👧',
  'time': '⏰',
  'toys': '🧸',
  'nature': '🌳',
  'clothes': '👕',
};

const _themeNames = {
  'animals': '动物',
  'colors': '颜色',
  'fruits': '水果',
  'body': '身体',
  'food': '食物',
  'house': '家居',
  'school': '学校',
  'weather': '天气',
  'transport': '交通',
  'actions': '动作',
  'people': '人物',
  'time': '时间',
  'toys': '玩具',
  'nature': '自然',
  'clothes': '衣物',
};

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bankAsync = ref.watch(wordBankProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('易英语', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: bankAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载失败: $e')),
        data: (bank) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text(
                '选择主题开始学习',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: bank.themes.length,
                  itemBuilder: (context, index) {
                    final theme = bank.themes[index];
                    final count = bank.wordsByTheme[theme]?.length ?? 0;
                    final icon = _themeIcons[theme] ?? '📖';
                    final name = _themeNames[theme] ?? theme;

                    return _ThemeCard(
                      icon: icon,
                      name: name,
                      count: count,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => FlashcardScreen(initialTheme: theme),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  final String icon;
  final String name;
  final int count;
  final VoidCallback onTap;

  const _ThemeCard({
    required this.icon,
    required this.name,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(icon, style: const TextStyle(fontSize: 32)),
              const SizedBox(height: 4),
              Flexible(
                child: Text(
                  name,
                  style: Theme.of(context).textTheme.titleSmall,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '$count 词',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


