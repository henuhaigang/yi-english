import 'dart:math';
import 'package:flutter/material.dart';
import '../models/word.dart';

final _themeEmoji = {
  'animals': 'A',
  'colors': 'C',
  'fruits': 'F',
  'body': 'B',
  'food': 'D',
  'house': 'H',
  'school': 'S',
  'weather': 'W',
  'transport': 'T',
  'actions': 'X',
  'people': 'P',
  'time': 'I',
  'toys': 'Y',
  'nature': 'N',
  'clothes': 'L',
};

class WordCard extends StatelessWidget {
  final Word word;
  final int? selectedPhonemeIndex;
  final Animation<double>? flipAnimation;

  const WordCard({
    super.key,
    required this.word,
    this.selectedPhonemeIndex,
    this.flipAnimation,
  });

  @override
  Widget build(BuildContext context) {
    if (flipAnimation == null) {
      return _buildCard(context, false);
    }

    return AnimatedBuilder(
      animation: flipAnimation!,
      builder: (context, child) {
        final isBack = flipAnimation!.value >= 0.5;
        final angle = flipAnimation!.value * pi;

        return Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(angle),
          alignment: Alignment.center,
          child: isBack
              ? Transform(
                  transform: Matrix4.identity()..rotateY(pi),
                  alignment: Alignment.center,
                  child: _buildCard(context, true),
                )
              : _buildCard(context, false),
        );
      },
    );
  }

  Widget _buildCard(BuildContext context, bool isBack) {
    return Card(
      elevation: 8,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: isBack
              ? LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
                    Colors.white,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
        ),
        child: isBack ? _buildBackSide(context) : _buildFrontSide(context),
      ),
    );
  }

  Widget _buildFrontSide(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildImageArea(context),
        const SizedBox(height: 24),
        _buildWordText(context),
      ],
    );
  }

  Widget _buildBackSide(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildMeaning(context),
        const SizedBox(height: 16),
        Text(
          word.phonetic,
          style: TextStyle(
            fontSize: 20,
            color: Colors.grey[500],
            letterSpacing: 1,
          ),
        ),
        if (word.example.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildExample(context),
        ],
      ],
    );
  }

  Widget _buildImageArea(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: Text(
          _themeEmoji[word.theme] ?? '📖',
          style: const TextStyle(fontSize: 64),
        ),
      ),
    );
  }

  Widget _buildWordText(BuildContext context) {
    final spans = <TextSpan>[];
    for (var i = 0; i < word.word.length; i++) {
      final letter = word.word[i];
      final isSelected =
          selectedPhonemeIndex != null && _isLetterHighlighted(i);

      spans.add(TextSpan(
        text: letter,
        style: TextStyle(
          fontSize: isSelected ? 42 : 32,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Colors.black87,
          backgroundColor: isSelected
              ? Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.15)
              : Colors.transparent,
        ),
      ));
    }

    return RichText(
      text: TextSpan(children: spans),
    );
  }

  bool _isLetterHighlighted(int letterIndex) {
    if (selectedPhonemeIndex == null) return false;
    final mapping = word.mappings[selectedPhonemeIndex!];
    return letterIndex >= mapping.start && letterIndex <= mapping.end;
  }

  Widget _buildMeaning(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        word.meaning,
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildExample(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.format_quote, size: 16, color: Colors.grey[400]),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              word.example,
              style: TextStyle(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: Colors.grey[500],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
