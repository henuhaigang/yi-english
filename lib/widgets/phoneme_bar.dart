import 'package:flutter/material.dart';
import '../models/word.dart';
import '../services/tts_service.dart';

/// Groups phonemes for visual display and uses IPA notation for TTS.
class PhonemeBar extends StatelessWidget {
  final List<PhonemeMapping> mappings;
  final int? selectedIndex;
  final ValueChanged<int> onTap;
  final TtsService ttsService;

  const PhonemeBar({
    super.key,
    required this.mappings,
    required this.selectedIndex,
    required this.onTap,
    required this.ttsService,
  });

  @override
  Widget build(BuildContext context) {
    final groups = _buildGroups();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: List.generate(groups.length, (i) {
        final group = groups[i];
        final isSelected = selectedIndex == group.index;

        return GestureDetector(
          onTap: () {
            onTap(group.index);
            ttsService.speakIpa(group.ipaText);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
                width: 2,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  group.label,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : Colors.black87,
                  ),
                ),
                if (!isSelected) ...[
                  const SizedBox(width: 4),
                  Icon(
                    Icons.volume_up,
                    size: 16,
                    color: Colors.grey[400],
                  ),
                ],
              ],
            ),
          ),
        );
      }),
    );
  }

  List<_PhonemeGroup> _buildGroups() {
    final visible = <PhonemeMapping>[];
    for (final m in mappings) {
      if (!m.isSilent) visible.add(m);
    }
    if (visible.isEmpty) return [];

    // First pass: merge consecutive consonants.
    var merged = <List<PhonemeMapping>>[];
    var i = 0;
    while (i < visible.length) {
      final batch = <PhonemeMapping>[visible[i]];
      var j = i + 1;
      while (j < visible.length && _isConsonant(visible[i].phoneme) &&
          _isConsonant(visible[j].phoneme)) {
        batch.add(visible[j]);
        j++;
      }
      merged.add(batch);
      i = j;
    }

    // Second pass: merge single-phoneme groups into the next group
    // (or previous group if last) so TTS never pronounces isolated text.
    var finalGroups = <List<PhonemeMapping>>[];
    for (var k = 0; k < merged.length; k++) {
      final g = merged[k];
      if (g.length == 1) {
        if (k + 1 < merged.length) {
          merged[k + 1].insertAll(0, g);
        } else if (finalGroups.isNotEmpty) {
          finalGroups.last.addAll(g);
        } else {
          finalGroups.add(g);
        }
      } else {
        finalGroups.add(g);
      }
    }

    // Build result with IPA text for TTS.
    final result = <_PhonemeGroup>[];
    for (final g in finalGroups) {
      final ipaParts = g.map((m) => m.phoneme.replaceAll('/', ''));
      final ipaText = ipaParts.join();

      final label = g.length == 1 ? g[0].phoneme : '/${ipaParts.join()}/';

      result.add(_PhonemeGroup(
        index: mappings.indexOf(g.first),
        label: label,
        ipaText: ipaText,
      ));
    }

    return result;
  }

  static bool _isConsonant(String phoneme) {
    final p = phoneme.replaceAll('/', '');
    if (p.isEmpty) return false;
    const vowels = {
      'æ', 'e', 'ɪ', 'ɒ', 'ʌ', 'ʊ',
      'i', 'iː', 'uː', 'ɔː', 'ɑː', 'ɜː',
      'eɪ', 'aɪ', 'ɔɪ', 'əʊ', 'aʊ', 'ɪə', 'eə',
      'ə', 'ər', 'ən',
    };
    for (final c in p.runes) {
      final ch = String.fromCharCode(c);
      if (vowels.contains(ch)) return false;
    }
    return true;
  }
}

class _PhonemeGroup {
  final int index;
  final String label;
  final String ipaText;

  const _PhonemeGroup({
    required this.index,
    required this.label,
    required this.ipaText,
  });
}
