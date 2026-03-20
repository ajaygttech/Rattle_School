import 'package:flutter/material.dart';
import 'package:rook_academy_ui/src/auth/models/auth_user.dart';
import 'package:rook_academy_ui/src/data/services/learning_progress_store.dart';
import 'package:rook_academy_ui/src/ui/widgets/progress_course_tile.dart';

class MyLearningScreen extends StatefulWidget {
  const MyLearningScreen({
    super.key,
    required this.currentUser,
    required this.onOpenCourse,
  });

  final AuthUser currentUser;
  final ValueChanged<int?> onOpenCourse;

  @override
  State<MyLearningScreen> createState() => _MyLearningScreenState();
}

class _MyLearningScreenState extends State<MyLearningScreen>
    with WidgetsBindingObserver {
  int _selectedIndex = 0;
  List<LearningProgressEntry> _entries = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadEntries();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadEntries();
    }
  }

  Future<void> _loadEntries() async {
    final entries = await LearningProgressStore.instance.loadEntries(
      widget.currentUser.phone,
    );
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final summaries = _courseSummaries();
    final ongoing = summaries.where((entry) => !entry.isCompleted).toList();
    final completed = summaries.where((entry) => entry.isCompleted).toList();
    final courses = _selectedIndex == 0 ? ongoing : completed;

    return Scaffold(
      backgroundColor: const Color(0xFF020707),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
          children: [
            Text(
              'My Courses',
              style: textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Real resume progress for the current learner. Pick up exactly where you left off.',
              style: textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF9AA9A8),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0B4642),
                    Color(0xFF071D1C),
                  ],
                ),
                border: Border.all(color: const Color(0xFF155A56)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _DashboardMetric(
                      value: '${ongoing.length}',
                      label: 'Ongoing',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DashboardMetric(
                      value: '${completed.length}',
                      label: 'Completed',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DashboardMetric(
                      value: '${_entries.length}',
                      label: 'Tracked Lessons',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF081414),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF143230)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SegmentButton(
                      label: 'Ongoing',
                      selected: _selectedIndex == 0,
                      onTap: () => setState(() => _selectedIndex = 0),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SegmentButton(
                      label: 'Completed',
                      selected: _selectedIndex == 1,
                      onTap: () => setState(() => _selectedIndex = 1),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text(
                  _selectedIndex == 0 ? 'Learning in Progress' : 'Completed Courses',
                  style: textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  '${courses.length} items',
                  style: textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF8BA7D9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_loading)
              const _LearningPlaceholder()
            else if (courses.isEmpty)
              _EmptyLearningCard(selectedIndex: _selectedIndex)
            else
              ...courses.map(
                (entry) => ProgressCourseTile(
                  title: entry.courseTitle,
                  chapter: '${entry.lessonTitle} • ${entry.progressLabel}',
                  progress: entry.progressValue,
                  category: entry.mediaType.toUpperCase(),
                  mentor: entry.creatorName.isEmpty ? 'Rook Academy' : entry.creatorName,
                  completed: entry.isCompleted,
                  onTap: () {
                    LearningProgressStore.instance.setPendingResume(entry);
                    widget.onOpenCourse(entry.courseId);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<LearningProgressEntry> _courseSummaries() {
    final byCourse = <int, LearningProgressEntry>{};
    for (final entry in _entries) {
      final existing = byCourse[entry.courseId];
      if (existing == null || existing.updatedAt.isBefore(entry.updatedAt)) {
        byCourse[entry.courseId] = entry;
      }
    }
    final list = byCourse.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1ED5D0) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: selected ? Colors.white : const Color(0xFF9AA9A8),
                fontWeight: FontWeight.w700,
              ),
        ),
      ),
    );
  }
}

class _DashboardMetric extends StatelessWidget {
  const _DashboardMetric({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: const Color(0xFFD5E2E1),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyLearningCard extends StatelessWidget {
  const _EmptyLearningCard({
    required this.selectedIndex,
  });

  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    final title = selectedIndex == 0
        ? 'No ongoing lessons yet'
        : 'No completed lessons yet';
    final subtitle = selectedIndex == 0
        ? 'Blank mockup state. Start a course and your real continue items will appear here.'
        : 'Complete a tracked PDF lesson and it will move into this list.';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF081414),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF143230)),
      ),
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: const Color(0xFF0F2E2C),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.play_lesson_outlined,
              color: Color(0xFF1ED5D0),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF9DB0AE),
                  height: 1.45,
                ),
          ),
        ],
      ),
    );
  }
}

class _LearningPlaceholder extends StatelessWidget {
  const _LearningPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _LearningPlaceholderCard(),
        SizedBox(height: 14),
        _LearningPlaceholderCard(),
      ],
    );
  }
}

class _LearningPlaceholderCard extends StatelessWidget {
  const _LearningPlaceholderCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 138,
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF081414),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF143230)),
      ),
    );
  }
}
