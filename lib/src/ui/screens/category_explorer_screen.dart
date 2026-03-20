import 'package:flutter/material.dart';
import 'package:rook_academy_ui/src/data/models/course.dart';
import 'package:rook_academy_ui/src/data/services/course_backend.dart';

class CategoryExplorerScreen extends StatefulWidget {
  const CategoryExplorerScreen({
    super.key,
    required this.initialCategory,
    required this.onOpenCourse,
  });

  final String initialCategory;
  final ValueChanged<int?> onOpenCourse;

  static const categories = <_CategoryData>[
    _CategoryData('Basics', Icons.school_outlined, 'Foundations'),
    _CategoryData('Technical', Icons.candlestick_chart_rounded, 'Charts & setups'),
    _CategoryData('Fundamental', Icons.query_stats_rounded, 'Business analysis'),
    _CategoryData('Strategies', Icons.route_rounded, 'Trade frameworks'),
    _CategoryData('Intraday', Icons.bolt_rounded, 'Fast execution'),
    _CategoryData('Derivatives', Icons.auto_graph_rounded, 'Options & futures'),
    _CategoryData('Algo', Icons.memory_rounded, 'Automation'),
    _CategoryData('Tools / More', Icons.grid_view_rounded, 'Utilities'),
  ];

  @override
  State<CategoryExplorerScreen> createState() => _CategoryExplorerScreenState();
}

class _CategoryExplorerScreenState extends State<CategoryExplorerScreen> {
  late String _selectedCategory;
  String _query = '';
  final CourseBackend _courseBackend = CourseBackend();
  List<Course> _remoteCourses = [];
  bool _loading = true;

  static const Map<String, List<_CategoryCourse>> _coursesByCategory = {
    'Basics': [
      _CategoryCourse(
        title: 'Stock Market Basics',
        subtitle: 'Understand market structure, exchanges and order flow.',
        imagePath: 'assets/images/featured/feature_course_stock_market_made.png',
        meta: '12 lessons',
        badge: 'Starter',
      ),
      _CategoryCourse(
        title: 'Beginner Trading Framework',
        subtitle: 'Build your first market understanding from scratch.',
        imagePath: 'assets/images/strategy/rsi.png',
        meta: '8 lessons',
        badge: 'Popular',
      ),
    ],
    'Technical': [
      _CategoryCourse(
        title: 'Technical Analysis Mastery',
        subtitle: 'Candlesticks, chart patterns, indicators and setups.',
        imagePath: 'assets/images/featured/feature_course_master_on_price.png',
        meta: '24 lessons',
        badge: 'Advanced',
      ),
      _CategoryCourse(
        title: 'Price Action Essentials',
        subtitle: 'Read trend, momentum and structure with practical charts.',
        imagePath: 'assets/images/strategy/ema_crossover.png',
        meta: '16 lessons',
        badge: 'Best Seller',
      ),
    ],
    'Fundamental': [
      _CategoryCourse(
        title: 'Fundamental Analysis for Traders',
        subtitle: 'Read financials, sectors, valuation and earnings impact.',
        imagePath: 'assets/images/investor/recovery_of_lost.png',
        meta: '10 lessons',
        badge: 'Core',
      ),
      _CategoryCourse(
        title: 'Company Analysis Blueprint',
        subtitle: 'Evaluate businesses using a disciplined checklist.',
        imagePath: 'assets/images/investor/share_demetralization.png',
        meta: '9 lessons',
        badge: 'Pro',
      ),
    ],
    'Strategies': [
      _CategoryCourse(
        title: 'Momentum Strategy Builder',
        subtitle: 'Design entry, exit and confirmation logic for trending markets.',
        imagePath: 'assets/images/strategy/macd.png',
        meta: '14 lessons',
        badge: 'Live',
      ),
      _CategoryCourse(
        title: 'Breakout & Pullback Setups',
        subtitle: 'Create repeatable setups for both aggressive and safe entries.',
        imagePath: 'assets/images/strategy/bollinger_band.png',
        meta: '11 lessons',
        badge: 'Playbook',
      ),
    ],
    'Intraday': [
      _CategoryCourse(
        title: 'Intraday Trading Playbook',
        subtitle: 'Session planning, bias selection and execution discipline.',
        imagePath: 'assets/images/strategy/vwap.png',
        meta: '13 lessons',
        badge: 'Fast Track',
      ),
      _CategoryCourse(
        title: 'Opening Range Breakout',
        subtitle: 'Trade the first move with risk-managed intraday rules.',
        imagePath: 'assets/images/slider/top_banner1.png',
        meta: '7 lessons',
        badge: 'Daily',
      ),
    ],
    'Derivatives': [
      _CategoryCourse(
        title: 'Options Trading Foundations',
        subtitle: 'Calls, puts, payoff logic and expiry behavior for beginners.',
        imagePath: 'assets/images/slider/top_banner2.png',
        meta: '15 lessons',
        badge: 'Options',
      ),
      _CategoryCourse(
        title: 'Futures & Options Strategy Lab',
        subtitle: 'Use spreads, hedges and directional setups more effectively.',
        imagePath: 'assets/images/slider/top_banner3.png',
        meta: '18 lessons',
        badge: 'Lab',
      ),
    ],
    'Algo': [
      _CategoryCourse(
        title: 'Algo Trading with APIs',
        subtitle: 'Turn strategy logic into execution flows using broker APIs.',
        imagePath: 'assets/images/broker/dhan_logo.jpeg',
        meta: '11 lessons',
        badge: 'Automation',
      ),
      _CategoryCourse(
        title: 'Strategy Automation Blueprint',
        subtitle: 'Signals, risk checks, order placement and monitoring.',
        imagePath: 'assets/images/broker/angleone.png',
        meta: '9 lessons',
        badge: 'System',
      ),
    ],
    'Tools / More': [
      _CategoryCourse(
        title: 'Trading Tools & Platforms',
        subtitle: 'Work faster with charting, scanners and journaling tools.',
        imagePath: 'assets/images/broker/kite_zerodha.png',
        meta: '8 lessons',
        badge: 'Toolkit',
      ),
      _CategoryCourse(
        title: 'Advanced Utility Stack',
        subtitle: 'Templates, checklists and workflow tools for serious learners.',
        imagePath: 'assets/images/investor/iepf_recovery.png',
        meta: '6 lessons',
        badge: 'Utility',
      ),
    ],
  };

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    try {
      final courses = await _courseBackend.getCourses();
      if (!mounted) return;
      setState(() {
        _remoteCourses = courses;
        _loading = false;
      });
    } catch (error) {
      debugPrint('CategoryExplorerScreen course load failed: $error');
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final query = _query.trim().toLowerCase();
    List<_CategoryCourse> courses;
    if (_remoteCourses.isNotEmpty) {
      courses = _remoteCourses.where((course) {
        final categoryMatch = course.category.toLowerCase();
        final selected = _selectedCategory.toLowerCase();
        final matchesCategory = selected.contains('/')
            ? selected
                .split('/')
                .map((part) => part.trim())
                .where((part) => part.isNotEmpty)
                .any((part) => categoryMatch.contains(part))
            : categoryMatch.contains(selected);
        if (!matchesCategory) return false;
        if (query.isEmpty) return true;
        return course.title.toLowerCase().contains(query) ||
            course.description.toLowerCase().contains(query) ||
            course.heading.toLowerCase().contains(query);
      }).map((course) {
        final imageUrl = _courseBackend.resolveImageUrl(course.coverImage);
        return _CategoryCourse(
          id: course.id,
          title: course.title,
          subtitle: course.description,
          imagePath: imageUrl.isEmpty
              ? 'assets/images/featured/feature_course_stock_market_made.png'
              : imageUrl,
          meta: course.duration.isEmpty ? course.level : course.duration,
          badge: course.level.isEmpty ? course.category : course.level,
        );
      }).toList();
    } else {
      courses = (_coursesByCategory[_selectedCategory] ?? const [])
          .where((course) {
            if (query.isEmpty) return true;
            return course.title.toLowerCase().contains(query) ||
                course.subtitle.toLowerCase().contains(query) ||
                course.badge.toLowerCase().contains(query);
          })
          .toList();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF020707),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              child: Row(
                children: [
                  _HeaderButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Explore Categories',
                      style: textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const _HeaderButton(icon: Icons.tune_rounded),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF061615),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFF113836)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Course Library',
                                    style: textTheme.titleLarge?.copyWith(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Search and browse courses by category to quickly jump into the right topic.',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: const Color(0xFFB7C8C7),
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0C2D2B),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.auto_awesome_mosaic_rounded,
                                color: Color(0xFF11D7E0),
                                size: 24,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Container(
                          height: 54,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF03100F),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: const Color(0xFF0E3432),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0B2624),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.search_rounded,
                                  color: Color(0xFF11D7E0),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  onChanged: (value) {
                                    setState(() => _query = value);
                                  },
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: 'Search course, topic, or keyword',
                                    hintStyle: TextStyle(
                                      color: Color(0xFF7E9795),
                                      fontSize: 14,
                                    ),
                                    border: InputBorder.none,
                                    isCollapsed: true,
                                  ),
                                ),
                              ),
                              if (_query.isNotEmpty)
                                InkWell(
                                  onTap: () {
                                    setState(() => _query = '');
                                  },
                                  borderRadius: BorderRadius.circular(999),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.close_rounded,
                                      color: Color(0xFF8FA3A1),
                                      size: 18,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Text(
                        'Category',
                        style: textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${CategoryExplorerScreen.categories.length} tracks',
                        style: textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF8BA7D9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF081414),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFF143230)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedCategory,
                        dropdownColor: const Color(0xFF0D2221),
                        iconEnabledColor: const Color(0xFF1ED5D0),
                        isExpanded: true,
                        style: textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                        items: CategoryExplorerScreen.categories
                            .map(
                              (category) => DropdownMenuItem<String>(
                                value: category.label,
                                child: Row(
                                  children: [
                                    Icon(
                                      category.icon,
                                      color: const Color(0xFF11D7E0),
                                      size: 18,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        category.label,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      category.caption,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: const Color(0xFFAAC0BE),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => _selectedCategory = value);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF041514),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFF0E3432)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedCategory,
                                    style: textTheme.headlineMedium?.copyWith(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Curated courses in this track for focused learning and faster discovery.',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: const Color(0xFFB7C8C7),
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0E3F3B),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${courses.length} courses',
                                style: textTheme.bodySmall?.copyWith(
                                  color: const Color(0xFF11D7E0),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        if (courses.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF06201E),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.search_off_rounded,
                                  color: Color(0xFF11D7E0),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'No courses match your search in $_selectedCategory.',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: const Color(0xFFD0DEDD),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...courses.map(
                            (course) => _CategoryCourseCard(
                              course: course,
                              onTap: () => widget.onOpenCourse(
                                course.id == 0 ? null : course.id,
                              ),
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

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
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
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2C403F)),
        ),
        child: Icon(
          icon,
          color: const Color(0xFFDCE4E3),
          size: 20,
        ),
      ),
    );
  }
}

class _CategoryPanel extends StatelessWidget {
  const _CategoryPanel({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final _CategoryData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF0C4A46) : const Color(0xFF051B1A),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? const Color(0xFF15D6DF)
                : const Color(0xFF113836),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: const Color(0xFF15D6DF).withValues(alpha: 0.14),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: selected ? 0.14 : 0.06),
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Icon(
                data.icon,
                color: const Color(0xFF11D7E0),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    data.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFFAAC0BE),
                          fontSize: 11,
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

class _CategoryCourseCard extends StatelessWidget {
  const _CategoryCourseCard({
    required this.course,
    required this.onTap,
  });

  final _CategoryCourse course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF07211F),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF103735)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: 98,
                height: 90,
                child: course.imagePath.startsWith('http://') ||
                        course.imagePath.startsWith('https://')
                    ? Image.network(
                        course.imagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFF0B1E1D),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.image_not_supported_outlined,
                            color: Colors.white54,
                          ),
                        ),
                      )
                    : Image.asset(
                        course.imagePath,
                        fit: BoxFit.cover,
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
                          course.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            height: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E3F3B),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          course.badge,
                          style: textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF11D7E0),
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    course.subtitle,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFFD1DADA),
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.play_lesson_outlined,
                        color: Color(0xFF11D7E0),
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        course.meta,
                        style: textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF11D7E0),
                          fontWeight: FontWeight.w700,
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
      ),
    );
  }
}

class _CategoryData {
  const _CategoryData(this.label, this.icon, this.caption);

  final String label;
  final IconData icon;
  final String caption;
}

class _CategoryCourse {
  const _CategoryCourse({
    this.id = 0,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.meta,
    required this.badge,
  });

  final int id;
  final String title;
  final String subtitle;
  final String imagePath;
  final String meta;
  final String badge;
}
