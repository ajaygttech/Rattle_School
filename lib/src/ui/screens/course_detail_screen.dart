import 'package:flutter/material.dart';
import 'package:rook_academy_ui/src/data/models/course.dart';
import 'package:rook_academy_ui/src/data/services/course_backend.dart';

class CourseDetailScreen extends StatefulWidget {
  const CourseDetailScreen({
    super.key,
    required this.onBack,
    this.courseId,
  });

  final VoidCallback onBack;
  final int? courseId;

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  static const Color _accent = Color(0xFF22D8D3);
  final CourseBackend _courseBackend = CourseBackend();
  Course? _course;
  List<Lesson> _remoteLessons = [];
  bool _loading = false;
  String? _error;

  static const List<_LessonItem> _lessons = [
    _LessonItem(
      imagePath: 'assets/images/strategy/rsi.png',
      title: 'Understand the Technical Analysis',
      description:
          'Learn market structure, trend direction, support and resistance with simple trade examples.',
      duration: '18 min',
    ),
    _LessonItem(
      imagePath: 'assets/images/strategy/ema_crossover.png',
      title: 'Introduction to Candlestick Pattern',
      description:
          'Understand candle body, wick, momentum and reversal signals with clear chart examples.',
      duration: '24 min',
    ),
    _LessonItem(
      imagePath: 'assets/images/strategy/vwap.png',
      title: 'Explore Chart Patterns',
      description:
          'Identify breakout, retest, triangle and continuation patterns to improve entries.',
      duration: '21 min',
    ),
    _LessonItem(
      imagePath: 'assets/images/strategy/macd.png',
      title: 'Know Technical Indicators & Tools',
      description:
          'Use RSI, MACD, VWAP and moving averages to confirm trend and momentum.',
      duration: '26 min',
    ),
    _LessonItem(
      imagePath: 'assets/images/strategy/bollinger_band.png',
      title: 'Trading Strategies & Risk Management',
      description:
          'Build entry rules, stop-loss planning and position sizing into a repeatable process.',
      duration: '29 min',
    ),
  ];

  static const List<_ReviewItem> _reviews = [
    _ReviewItem(
      name: 'Abhishek Algundagi',
      rating: 5,
      date: 'Mar 11, 2026',
      review:
          'Explained clearly and the lesson flow is easy to follow. Good practical examples throughout.',
    ),
    _ReviewItem(
      name: 'Animesh Dinda',
      rating: 4,
      date: 'Feb 28, 2026',
      review: 'Good course. Content structure and explanation quality both feel solid.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.courseId != null) {
      _loadCourse();
    }
  }

  Future<void> _loadCourse() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final course = await _courseBackend.getCourse(widget.courseId!);
      final lessons = await _courseBackend.getLessons(widget.courseId!);
      if (!mounted) return;
      setState(() {
        _course = course;
        _remoteLessons = lessons;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load course.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final course = _course;
    final resolvedCover = course == null
        ? ''
        : _courseBackend.resolveImageUrl(course.coverImage);
    final lessonItems = _remoteLessons.isNotEmpty
        ? _remoteLessons
            .map(
              (lesson) => _LessonItem(
                imagePath: lesson.thumbnailUrl.isEmpty
                    ? 'assets/images/strategy/rsi.png'
                    : _courseBackend.resolveImageUrl(lesson.thumbnailUrl),
                title: lesson.name,
                description: lesson.description,
                duration: lesson.duration,
              ),
            )
            .toList()
        : _lessons;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFF020707),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    Row(
                      children: [
                        _ActionButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          onTap: widget.onBack,
                        ),
                        const Spacer(),
                        const _ActionButton(icon: Icons.share_outlined),
                        const SizedBox(width: 10),
                        const _ActionButton(icon: Icons.bookmark_border_rounded),
                      ],
                    ),
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: SizedBox(
                        height: 250,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (resolvedCover.isNotEmpty)
                              Image.network(
                                resolvedCover,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Image.asset(
                                  'assets/images/featured/feature_course_master_on_price.png',
                                  fit: BoxFit.cover,
                                ),
                              )
                            else
                              Image.asset(
                                'assets/images/featured/feature_course_master_on_price.png',
                                fit: BoxFit.cover,
                              ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.08),
                                    Colors.black.withValues(alpha: 0.22),
                                  ],
                                ),
                              ),
                            ),
                            Center(
                              child: Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.35),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Container(
                                  width: 54,
                                  height: 54,
                                  decoration: const BoxDecoration(
                                    color: _accent,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.play_arrow_rounded,
                                    color: Colors.white,
                                    size: 30,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (_loading)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 10),
                        child: LinearProgressIndicator(
                          color: _accent,
                          backgroundColor: Color(0xFF0B1D1C),
                        ),
                      ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          _error!,
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.redAccent,
                          ),
                        ),
                      ),
                    if (course != null && course.heading.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          course.heading,
                          style: textTheme.bodyMedium?.copyWith(
                            color: _accent,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            course?.title ?? 'Basic UI/UX Designer',
                            style: textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              course == null
                                  ? '\$145'
                                  : '₹${course.price}',
                              style: textTheme.titleLarge?.copyWith(
                                color: _accent,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 1),
                              child: Text(
                                '\$165',
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.38),
                                  decoration: TextDecoration.lineThrough,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          '4.7',
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.star_rounded, color: Color(0xFFF7BE46), size: 16),
                        const Icon(Icons.star_rounded, color: Color(0xFFF7BE46), size: 16),
                        const Icon(Icons.star_rounded, color: Color(0xFFF7BE46), size: 16),
                        const Icon(Icons.star_rounded, color: Color(0xFFF7BE46), size: 16),
                        const Icon(Icons.star_half_rounded, color: Color(0xFFF7BE46), size: 16),
                        const SizedBox(width: 8),
                        Text(
                          '(1.2k review)',
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.50),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: _accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            course?.category.isNotEmpty == true
                                ? course!.category
                                : 'UI/UX',
                            style: textTheme.bodySmall?.copyWith(
                              color: _accent,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          'Created by ',
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'Azamat Boimatov',
                          style: textTheme.bodyMedium?.copyWith(
                            color: _accent,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Icon(
                          Icons.people_outline_rounded,
                          color: Colors.white70,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '1340 Members',
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 18),
                        const Icon(
                          Icons.play_circle_outline_rounded,
                          color: Colors.white70,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${lessonItems.length} Lessons',
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 18),
                        const Icon(
                          Icons.workspace_premium_outlined,
                          color: Colors.white70,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Certificate',
                            style: textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Divider(
                      color: Colors.white.withValues(alpha: 0.08),
                      height: 1,
                    ),
                    const SizedBox(height: 18),
                    TabBar(
                      isScrollable: false,
                      indicatorColor: _accent,
                      indicatorWeight: 3,
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.white.withValues(alpha: 0.06),
                      labelColor: _accent,
                      unselectedLabelColor:
                          Colors.white.withValues(alpha: 0.68),
                      labelPadding: EdgeInsets.zero,
                      labelStyle: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                      unselectedLabelStyle: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                      tabs: const [
                        Tab(text: 'Details'),
                        Tab(text: 'Lesson'),
                        Tab(text: 'Reviews'),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 980,
                      child: TabBarView(
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _DetailsTab(
                            description:
                                course?.description.isNotEmpty == true
                                    ? course!.description
                                    : 'This course is aimed at people new to design, new to User Experience design. Even if you are not totally sure what UX really means, do not worry. This course breaks each concept into simple lessons and practical mobile examples.',
                          ),
                          _LessonTab(lessons: lessonItems),
                          _ReviewsTab(reviews: _reviews),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              ),
              const _BottomActionBar(),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailsTab extends StatelessWidget {
  const _DetailsTab({required this.description});

  final String description;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    Widget sectionTitle(String title) {
      return Text(
        title,
        style: textTheme.titleLarge?.copyWith(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      );
    }

    Widget bodyText(String text) {
      return Text(
        text,
        style: textTheme.bodyMedium?.copyWith(
          color: Colors.white.withValues(alpha: 0.78),
          height: 1.65,
          fontSize: 14,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle('About Course'),
        const SizedBox(height: 14),
        bodyText(description),
        const SizedBox(height: 22),
        sectionTitle('What will you learn'),
        const SizedBox(height: 14),
        _bulletText(
          context,
          'Learn Dow Theory, charts, and timeframes to identify whether the market is bullish, bearish, or sideways.',
        ),
        const SizedBox(height: 12),
        _bulletText(
          context,
          'Understand candlestick patterns, technical indicators and practical setups with clear visual examples.',
        ),
        const SizedBox(height: 12),
        _bulletText(
          context,
          'Build confidence in trade planning, entries, exits and basic risk management.',
        ),
        const SizedBox(height: 24),
        sectionTitle('Get Certified'),
        const SizedBox(height: 12),
        bodyText(
          'Enhance your career prospects with a course completion certificate after you finish all core modules.',
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: 1.8,
            child: Image.asset(
              'assets/images/auth/registration_flow_strip_4x.png',
              fit: BoxFit.cover,
            ),
          ),
        ),
      ],
    );
  }

  Widget _bulletText(BuildContext context, String text) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Icon(Icons.circle, color: Colors.white, size: 6),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.78),
              height: 1.6,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}

class _LessonTab extends StatelessWidget {
  const _LessonTab({required this.lessons});

  final List<_LessonItem> lessons;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Course Lessons',
          style: textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        ...lessons.map((lesson) => _LessonTile(lesson: lesson)),
      ],
    );
  }
}

class _ReviewsTab extends StatelessWidget {
  const _ReviewsTab({required this.reviews});

  final List<_ReviewItem> reviews;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Student Reviews',
          style: textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '4.4/5',
              style: textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                'Rating (70 users reviewed)',
                style: textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const _RatingBarRow(label: '5', value: 0.92, count: '37'),
        const _RatingBarRow(label: '4', value: 0.72, count: '28'),
        const _RatingBarRow(label: '3', value: 0.08, count: '2'),
        const _RatingBarRow(label: '2', value: 0.05, count: '1'),
        const _RatingBarRow(label: '1', value: 0.08, count: '2'),
        const SizedBox(height: 22),
        ...reviews.map((review) => _ReviewTile(review: review)),
      ],
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({required this.lesson});

  final _LessonItem lesson;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isNetwork = lesson.imagePath.startsWith('http://') ||
        lesson.imagePath.startsWith('https://');

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 96,
              height: 78,
              child: isNetwork
                  ? Image.network(
                      lesson.imagePath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFF0C1B1A),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.image_not_supported_outlined,
                          color: Colors.white54,
                        ),
                      ),
                    )
                  : Image.asset(
                      lesson.imagePath,
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lesson.title,
                  style: textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  lesson.description,
                  style: textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.68),
                    height: 1.5,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      color: _CourseDetailScreenState._accent,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      lesson.duration,
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewsTabAvatar extends StatelessWidget {
  const _ReviewsTabAvatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name.characters.first.toUpperCase() : 'A';
    return CircleAvatar(
      radius: 22,
      backgroundColor: Colors.white.withValues(alpha: 0.14),
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final _ReviewItem review;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _ReviewsTabAvatar(name: review.name),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.name,
                      style: textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: List.generate(
                        5,
                        (index) => Icon(
                          index < review.rating
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: const Color(0xFFF7BE46),
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                review.date,
                style: textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.54),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            review.review,
            style: textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.74),
              height: 1.55,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingBarRow extends StatelessWidget {
  const _RatingBarRow({
    required this.label,
    required this.value,
    required this.count,
  });

  final String label;
  final double value;
  final String count;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 14,
            child: Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.64),
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: Colors.white.withValues(alpha: 0.10),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  _CourseDetailScreenState._accent,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 24,
            child: Text(
              count,
              textAlign: TextAlign.right,
              style: textTheme.bodySmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.64),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  const _BottomActionBar();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1010),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFE12637), width: 1.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(vertical: 17),
              ),
              child: Text(
                'Get a Callback',
                style: textTheme.titleMedium?.copyWith(
                  color: const Color(0xFFE12637),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE12637),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(vertical: 17),
              ),
              child: Text(
                'Enroll Now',
                style: textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LessonItem {
  const _LessonItem({
    required this.imagePath,
    required this.title,
    required this.description,
    required this.duration,
  });

  final String imagePath;
  final String title;
  final String description;
  final String duration;
}

class _ReviewItem {
  const _ReviewItem({
    required this.name,
    required this.rating,
    required this.date,
    required this.review,
  });

  final String name;
  final int rating;
  final String date;
  final String review;
}
