import 'package:flutter/material.dart';

class ProgressCourseTile extends StatelessWidget {
  const ProgressCourseTile({
    super.key,
    required this.title,
    required this.chapter,
    required this.progress,
  });

  final String title;
  final String chapter;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title,
                      style: Theme.of(context).textTheme.titleLarge),
                ),
                const Icon(Icons.more_horiz_rounded),
              ],
            ),
            const SizedBox(height: 4),
            Text(chapter, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: colorScheme.surfaceContainerHighest,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('${(progress * 100).toInt()}% done'),
                const Spacer(),
                Text(
                  '${(24 * progress).round()}/24 lessons',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
