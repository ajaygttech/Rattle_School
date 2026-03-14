import 'package:flutter/material.dart';
import 'package:rook_academy_ui/src/ui/widgets/progress_course_tile.dart';

class MyLearningScreen extends StatefulWidget {
  const MyLearningScreen({super.key});

  @override
  State<MyLearningScreen> createState() => _MyLearningScreenState();
}

class _MyLearningScreenState extends State<MyLearningScreen> {
  int _selectedIndex = 0;

  static const List<_LearningCourse> _ongoingCourses = [
    _LearningCourse(
      title: 'Spoken English Pro',
      chapter: 'Chapter 8: Interview confidence drills',
      progress: 0.68,
      category: 'Communication',
      mentor: 'Priya Sharma',
    ),
    _LearningCourse(
      title: 'UI Design With Figma Systems',
      chapter: 'Module 4: Auto layout and mobile cards',
      progress: 0.41,
      category: 'Design',
      mentor: 'Azamat Boimatov',
    ),
    _LearningCourse(
      title: 'Frontend Web Career Track',
      chapter: 'Lesson 19: Responsive dashboard layouts',
      progress: 0.25,
      category: 'Development',
      mentor: 'Rohan Verma',
    ),
  ];

  static const List<_LearningCourse> _completedCourses = [
    _LearningCourse(
      title: 'Technical Analysis Basics',
      chapter: 'Completed with certificate',
      progress: 1,
      category: 'Trading',
      mentor: 'Team Rattle',
    ),
    _LearningCourse(
      title: 'Candlestick Pattern Foundation',
      chapter: 'Completed with final assessment',
      progress: 1,
      category: 'Markets',
      mentor: 'Team Rattle',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final courses = _selectedIndex == 0 ? _ongoingCourses : _completedCourses;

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
              'Track active learning, certificates, and weekly performance from one clean dashboard.',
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Weekly Overview',
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '4.8 hrs',
                        style: textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'You are ahead of your weekly target',
                    style: textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Complete one more lesson to unlock the next certificate milestone and keep your streak strong.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFFD5E2E1),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: const [
                      Expanded(
                        child: _DashboardMetric(
                          value: '3',
                          label: 'Active Courses',
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _DashboardMetric(
                          value: '2',
                          label: 'Certificates',
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _DashboardMetric(
                          value: '6',
                          label: 'Day Streak',
                        ),
                      ),
                    ],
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
            ...courses.map(
              (course) => ProgressCourseTile(
                title: course.title,
                chapter: course.chapter,
                progress: course.progress,
                category: course.category,
                mentor: course.mentor,
                completed: _selectedIndex == 1,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF081414),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF143230)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F2E2C),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.workspace_premium_rounded,
                      color: Color(0xFFE8C46D),
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Certificate milestone',
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '2 certificates unlocked. Finish 1 more course to reach Gold learner tier and unlock advanced resources.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: const Color(0xFFB7C8C7),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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

class _LearningCourse {
  const _LearningCourse({
    required this.title,
    required this.chapter,
    required this.progress,
    required this.category,
    required this.mentor,
  });

  final String title;
  final String chapter;
  final double progress;
  final String category;
  final String mentor;
}
