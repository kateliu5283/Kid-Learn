import 'package:flutter/material.dart';

import '../models/lesson.dart';

/// 字詞卡。英文單字依文字寬度伸展，不會在單字中間換行。
class VocabTile extends StatelessWidget {
  final VocabItem vocab;
  final Color color;
  final VoidCallback? onSpeak;
  final bool speaking;

  const VocabTile({
    super.key,
    required this.vocab,
    required this.color,
    this.onSpeak,
    this.speaking = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  vocab.term,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    color: color,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vocab.meaning,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                if ((vocab.example ?? '').trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    vocab.example!,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      color: Colors.grey.shade600,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onSpeak != null)
            IconButton(
              tooltip: '聽一聽',
              onPressed: onSpeak,
              icon: Icon(
                speaking ? Icons.stop_circle : Icons.volume_up_rounded,
                color: color,
              ),
            ),
        ],
      ),
    );
  }
}
