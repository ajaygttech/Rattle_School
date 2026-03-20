import 'package:flutter/material.dart';

class ProgressCourseTile extends StatelessWidget {
  const ProgressCourseTile({
    super.key,
    required this.title,
    required this.chapter,
    required this.progress,
    this.category = 'Course',
    this.mentor = 'Mentor',
    this.completed = false,
    this.onTap,
  });

  final String title;
  final String chapter;
  final double progress;
  final String category;
  final String mentor;
  final bool completed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final progressLabel = completed ? 'Completed' : '${(progress * 100).toInt()}% done';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF081414),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF143230)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFF0E2D2B),
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: Text(
                  _initials(title),
                  style: textTheme.titleMedium?.copyWith(
                    color: const Color(0xFF1ED5D0),
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: completed
                                ? const Color(0xFFE8C46D).withValues(alpha: 0.16)
                                : const Color(0xFF1ED5D0).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            category,
                            style: textTheme.bodySmall?.copyWith(
                              color: completed
                                  ? const Color(0xFFE8C46D)
                                  : const Color(0xFF1ED5D0),
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      chapter,
                      style: textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF9DB0AE),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Mentor: $mentor',
                      style: textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF6FD3D0),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: const Color(0xFF11302E),
              valueColor: AlwaysStoppedAnimation<Color>(
                completed ? const Color(0xFFE8C46D) : const Color(0xFF1ED5D0),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                progressLabel,
                style: textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                completed
                    ? 'Certificate ready'
                    : '${(24 * progress).round()}/24 lessons',
                style: textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF9DB0AE),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          ],
      ),
    ),
    );
  }

  String _initials(String value) {
    final parts = value.split(' ');
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }
}
