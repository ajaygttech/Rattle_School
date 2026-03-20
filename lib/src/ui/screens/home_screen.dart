import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:rook_academy_ui/src/auth/controllers/auth_controller.dart';
import 'package:rook_academy_ui/src/auth/models/auth_user.dart';
import 'package:rook_academy_ui/src/data/services/announcement_backend.dart';
import 'package:rook_academy_ui/src/data/services/announcement_store.dart';
import 'package:rook_academy_ui/src/data/models/course.dart';
import 'package:rook_academy_ui/src/data/services/course_backend.dart';
import 'package:rook_academy_ui/src/data/services/learning_progress_store.dart';
import 'package:rook_academy_ui/src/ui/screens/certificates_screen.dart';
import 'package:rook_academy_ui/src/ui/screens/category_explorer_screen.dart';
import 'package:rook_academy_ui/src/ui/screens/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.authController,
    required this.currentUser,
    required this.onOpenCourse,
    required this.onOpenNotifications,
    required this.onOpenMyCourses,
  });

  final AuthController authController;
  final AuthUser currentUser;
  final ValueChanged<int?> onOpenCourse;
  final Future<void> Function() onOpenNotifications;
  final VoidCallback onOpenMyCourses;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showSearch = false;
  int _sliderIndex = 0;
  late final PageController _pageController;
  Timer? _sliderTimer;
  Timer? _notificationTimer;
  bool _showIntro = false;
  final CourseBackend _courseBackend = CourseBackend();
  final AnnouncementBackend _announcementBackend = AnnouncementBackend();
  final AnnouncementStore _announcementStore = AnnouncementStore.instance;
  List<Course> _remoteCourses = [];
  List<LearningProgressEntry> _progressEntries = const [];
  bool _loadingCourses = true;
  int _unseenNotificationCount = 0;
  bool _notificationBaselineReady = false;

  static const List<String> _sliderImages = [
    'assets/images/slider/top_banner1.png',
    'assets/images/slider/top_banner2.png',
    'assets/images/slider/top_banner3.png',
  ];

  static const List<String> _featuredCourseImages = [
    'assets/images/featured/feature_course_stock_market_made.png',
    'assets/images/featured/feature_course_master_on_price.png',
    'assets/images/featured/feature_course_profitable_trading.png',
  ];

  static const List<String> _strategyImages = [
    'assets/images/strategy/rsi.png',
    'assets/images/strategy/ema_crossover.png',
    'assets/images/strategy/vwap.png',
    'assets/images/strategy/macd.png',
    'assets/images/strategy/bollinger_band.png',
  ];

  static const List<String> _brokerImages = [
    'assets/images/broker/dhan_logo.jpeg',
    'assets/images/broker/kite_zerodha.png',
    'assets/images/broker/angleone.png',
  ];

  static const List<String> _investorImages = [
    'assets/images/investor/iepf_recovery.png',
    'assets/images/investor/recovery_of_lost.png',
    'assets/images/investor/share_demetralization.png',
  ];

  static const List<_CategoryItem> _categories = [
    _CategoryItem(Icons.auto_graph_rounded, 'Algo'),
    _CategoryItem(Icons.currency_bitcoin_rounded, 'Crypto'),
    _CategoryItem(Icons.candlestick_chart_rounded, 'Derivatives'),
    _CategoryItem(Icons.grid_view_rounded, 'More'),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _loadCourses();
    _loadProgress();
    unawaited(_refreshNotificationCount(playSound: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _showIntro = true);
    });
    _sliderTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final nextIndex = (_sliderIndex + 1) % _sliderImages.length;
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    });
    _notificationTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      unawaited(_refreshNotificationCount());
    });
  }

  @override
  void dispose() {
    _sliderTimer?.cancel();
    _notificationTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadCourses() async {
    try {
      final courses = await _courseBackend.getCourses();
      if (!mounted) return;
      setState(() {
        _remoteCourses = courses;
        _loadingCourses = false;
      });
    } catch (error) {
      debugPrint('HomeScreen course load failed: $error');
      if (!mounted) return;
      setState(() => _loadingCourses = false);
    }
  }

  Future<void> _loadProgress() async {
    final entries = await LearningProgressStore.instance.loadEntries(
      widget.currentUser.phone,
    );
    if (!mounted) return;
    setState(() {
      _progressEntries = entries;
    });
  }

  Future<void> _refreshNotificationCount({bool playSound = true}) async {
    try {
      final state = await _announcementStore.load(widget.currentUser.phone);
      final announcements = await _announcementBackend.getAnnouncements();
      final visible = announcements
          .where((item) => !state.dismissedIds.contains(item.id))
          .toList();
      final unseenCount = visible
          .where((item) => !state.seenIds.contains(item.id))
          .length;

      if (_notificationBaselineReady &&
          playSound &&
          unseenCount > _unseenNotificationCount) {
        await Future.wait([
          SystemSound.play(SystemSoundType.alert),
          HapticFeedback.mediumImpact(),
        ]);
      }

      if (!mounted) return;
      setState(() {
        _unseenNotificationCount = unseenCount;
        _notificationBaselineReady = true;
      });
    } catch (error) {
      debugPrint('HomeScreen notification refresh failed: $error');
    }
  }

  List<LearningProgressEntry> _continueEntries() {
    return _progressEntries.where((entry) => !entry.isCompleted).take(5).toList();
  }

  List<Course> _strategyCoursesFromBackend() {
    if (_remoteCourses.isEmpty) return const [];
    return _remoteCourses;
  }

  List<Course> _featuredCoursesFromBackend() {
    if (_remoteCourses.isEmpty) return const [];
    return _remoteCourses.where((course) => course.isFeatured).toList();
  }

  List<Course> _brokerCoursesFromBackend() {
    if (_remoteCourses.isEmpty) return const [];
    return _remoteCourses.where((course) {
      final combined = [
        course.heading,
        course.title,
        course.category,
        course.description,
      ].join(' ').toLowerCase();
      return combined.contains('broker') ||
          combined.contains('api') ||
          combined.contains('dhan') ||
          combined.contains('zerodha') ||
          combined.contains('angel');
    }).toList();
  }

  List<Course> _investorCoursesFromBackend() {
    if (_remoteCourses.isEmpty) return const [];
    return _remoteCourses.where((course) {
      final combined = [
        course.heading,
        course.title,
        course.category,
        course.description,
      ].join(' ').toLowerCase();
      return combined.contains('investor') ||
          combined.contains('iepf') ||
          combined.contains('share') ||
          combined.contains('demat') ||
          combined.contains('dematerial');
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020707),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(
            children: [
              Expanded(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  opacity: _showIntro ? 1 : 0,
                  child: AnimatedSlide(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    offset: _showIntro ? Offset.zero : const Offset(0, 0.04),
                    child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                    Row(
                      children: [
                        Expanded(
                          child: _showSearch
                              ? Container(
                                  height: 44,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: const Color(0xFF093D3B),
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.search_rounded,
                                        color: Color(0xFFD8E2E1),
                                        size: 22,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TextField(
                                          autofocus: true,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 15,
                                          ),
                                          decoration: const InputDecoration(
                                            hintText: 'Search your course...',
                                            border: InputBorder.none,
                                            isCollapsed: true,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Text(
                                  'Rattle',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontSize: 30,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                        ),
                        _HeaderIcon(
                          icon: _showSearch
                              ? Icons.close_rounded
                              : Icons.search_rounded,
                          onTap: () {
                            setState(() => _showSearch = !_showSearch);
                          },
                        ),
                        const SizedBox(width: 10),
                        _HeaderIcon(
                          icon: Icons.notifications_none_rounded,
                          badgeCount: _unseenNotificationCount,
                          onTap: () async {
                            await widget.onOpenNotifications();
                            if (!mounted) return;
                            await _refreshNotificationCount(playSound: false);
                          },
                        ),
                        const SizedBox(width: 10),
                                _AvatarMenu(
                                  authController: widget.authController,
                                  currentUser: widget.currentUser,
                                  onOpenMyCourses: widget.onOpenMyCourses,
                                ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    AspectRatio(
                      aspectRatio: 3.15,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: _sliderImages.length,
                        onPageChanged: (index) {
                          setState(() => _sliderIndex = index);
                        },
                        itemBuilder: (context, index) {
                          return InkWell(
                            onTap: () => widget.onOpenCourse(null),
                            borderRadius: BorderRadius.circular(18),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.asset(
                                _sliderImages[index],
                                fit: BoxFit.cover,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _sliderImages.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: _sliderIndex == index ? 18 : 6,
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: _sliderIndex == index
                                ? const Color(0xFF12D7DF)
                                : const Color(0xFF335352),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Course Categories',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: List.generate(
                        _categories.length,
                        (index) => Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: index == _categories.length - 1 ? 0 : 10,
                            ),
                            child: _CategoryTile(
                              icon: _categories[index].icon,
                              label: _categories[index].label,
                              onTap: () {
                                final label = _categories[index].label;
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => CategoryExplorerScreen(
                                      initialCategory:
                                          label == 'More' ? 'Basics' : label,
                                      onOpenCourse: widget.onOpenCourse,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    if (_continueEntries().isNotEmpty) ...[
                      Row(
                        children: [
                          Text(
                            'Continue Your Lessons',
                            style:
                                Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {},
                            child: const Text(
                              'See All',
                              style: TextStyle(
                                color: Color(0xFF11D7E0),
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 194,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _continueEntries().length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final lesson = _continueEntries()[index];
                            return _ContinueLessonCard(
                              title: lesson.courseTitle,
                              mentor: lesson.creatorName.isEmpty
                                  ? 'Rook Academy'
                                  : lesson.creatorName,
                              progressLabel:
                                  '${lesson.lessonTitle} • ${lesson.progressLabel}',
                              progressValue: lesson.progressValue,
                              onTap: () {
                                LearningProgressStore.instance
                                    .setPendingResume(lesson);
                                widget.onOpenCourse(lesson.courseId);
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                    Row(
                      children: [
                        Text(
                          'Featured Courses',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {},
                          child: const Text(
                            'View All',
                            style: TextStyle(
                              color: Color(0xFF8BA7D9),
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 244,
                      child: Builder(
                        builder: (context) {
                          final featuredCourses = _featuredCoursesFromBackend();
                          if (featuredCourses.isNotEmpty) {
                            return ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: featuredCourses.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 14),
                              itemBuilder: (context, index) {
                                final course = featuredCourses[index];
                                final imageUrl =
                                    _courseBackend.resolveImageUrl(
                                  course.coverImage,
                                );
                                return _FeaturedCourseCard(
                                  imagePath: imageUrl.isEmpty
                                      ? _featuredCourseImages[
                                          index % _featuredCourseImages.length]
                                      : imageUrl,
                                  title: course.title,
                                  rating: course.level.isEmpty
                                      ? course.category
                                      : course.level,
                                  learners: course.duration.isEmpty
                                      ? 'Featured Course'
                                      : course.duration,
                                  onTap: () => widget.onOpenCourse(course.id),
                                );
                              },
                            );
                          }
                          return ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: 3,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 14),
                            itemBuilder: (context, index) {
                              return const _FeaturedCoursePlaceholderCard();
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Text(
                          'Strategy Creation Courses',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {},
                          child: const Text(
                            'View All',
                            style: TextStyle(
                              color: Color(0xFF8BA7D9),
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 276,
                      child: Builder(
                        builder: (context) {
                          final backendCourses = _strategyCoursesFromBackend();
                          if (_loadingCourses && backendCourses.isEmpty) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF22D8D3),
                              ),
                            );
                          }
                          if (backendCourses.isNotEmpty) {
                            return ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: backendCourses.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 14),
                              itemBuilder: (context, index) {
                                final course = backendCourses[index];
                                final imageUrl =
                                    _courseBackend.resolveImageUrl(
                                  course.coverImage,
                                );
                                return _StrategyCourseCard(
                                  imagePath: imageUrl.isEmpty
                                      ? _strategyImages[
                                          index % _strategyImages.length]
                                      : imageUrl,
                                  title: course.title,
                                  description: course.description,
                                  meta: course.level.isEmpty
                                      ? course.category
                                      : course.level,
                                  onTap: () => widget.onOpenCourse(course.id),
                                );
                              },
                            );
                          }
                          return ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: 3,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 14),
                            itemBuilder: (context, index) {
                              return const _StrategyCoursePlaceholderCard();
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Text(
                          'Broker API Courses',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {},
                          child: const Text(
                            'View All',
                            style: TextStyle(
                              color: Color(0xFF8BA7D9),
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Builder(
                      builder: (context) {
                        final brokerCourses = _brokerCoursesFromBackend();
                        if (brokerCourses.isNotEmpty) {
                          return Column(
                            children: List.generate(
                              brokerCourses.length,
                              (index) {
                                final course = brokerCourses[index];
                                final imageUrl = _courseBackend.resolveImageUrl(
                                  course.coverImage,
                                );
                                return Padding(
                                  padding: EdgeInsets.only(
                                    bottom:
                                        index == brokerCourses.length - 1
                                            ? 0
                                            : 12,
                                  ),
                                  child: _BrokerCourseCard(
                                    imagePath: imageUrl.isEmpty
                                        ? _brokerImages[
                                            index % _brokerImages.length]
                                        : imageUrl,
                                    title: course.title,
                                    description: course.description,
                                    meta: course.duration.isEmpty
                                        ? course.level
                                        : course.duration,
                                    onTap: () => widget.onOpenCourse(course.id),
                                  ),
                                );
                              },
                            ),
                          );
                        }
                        return const Column(
                          children: [
                            _BrokerCoursePlaceholderCard(),
                            SizedBox(height: 12),
                            _BrokerCoursePlaceholderCard(),
                            SizedBox(height: 12),
                            _BrokerCoursePlaceholderCard(),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Text(
                          'Important For Investors',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {},
                          child: const Text(
                            'View All',
                            style: TextStyle(
                              color: Color(0xFF8BA7D9),
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 262,
                      child: Builder(
                        builder: (context) {
                          final investorCourses = _investorCoursesFromBackend();
                          if (investorCourses.isNotEmpty) {
                            return ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: investorCourses.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 14),
                              itemBuilder: (context, index) {
                                final course = investorCourses[index];
                                final imageUrl = _courseBackend.resolveImageUrl(
                                  course.coverImage,
                                );
                                return _InvestorTopicCard(
                                  imagePath: imageUrl.isEmpty
                                      ? _investorImages[
                                          index % _investorImages.length]
                                      : imageUrl,
                                  title: course.title,
                                  description: course.description,
                                  meta: course.duration.isEmpty
                                      ? course.level
                                      : course.duration,
                                  onTap: () => widget.onOpenCourse(course.id),
                                );
                              },
                            );
                          }
                          return ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: 3,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 14),
                            itemBuilder: (context, index) {
                              return const _InvestorTopicPlaceholderCard();
                            },
                          );
                        },
                      ),
                    ),
                    ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({
    required this.icon,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF2C403F)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFFDCE4E3), size: 22),
          ),
          if (badgeCount > 0)
            Positioned(
              top: -6,
              right: -6,
              child: Container(
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF5B6E),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFF020707), width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  badgeCount > 99 ? '99+' : '$badgeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AvatarMenu extends StatelessWidget {
  const _AvatarMenu({
    required this.authController,
    required this.currentUser,
    required this.onOpenMyCourses,
  });

  final AuthController authController;
  final AuthUser currentUser;
  final VoidCallback onOpenMyCourses;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_AvatarMenuAction>(
      tooltip: 'Account menu',
      color: const Color(0xFF0B1414),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF2C403F)),
      ),
      position: PopupMenuPosition.under,
      onSelected: (value) async {
        if (value == _AvatarMenuAction.profile) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ProfileScreen(
                controller: authController,
                initialUser: currentUser,
              ),
            ),
          );
          return;
        }

        if (value == _AvatarMenuAction.myCourses) {
          onOpenMyCourses();
          return;
        }

        if (value == _AvatarMenuAction.certificates) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const CertificatesScreen(),
            ),
          );
          return;
        }

        final labels = {
          _AvatarMenuAction.myCourses: 'My Courses',
          _AvatarMenuAction.settings: 'Settings',
          _AvatarMenuAction.logout: 'Logout',
        };

        if (value == _AvatarMenuAction.logout) {
          await authController.signOut();
          if (context.mounted) {
            Navigator.of(context, rootNavigator: true)
                .popUntil((route) => route.isFirst);
          }
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${labels[value]} clicked'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: _AvatarMenuAction.profile,
          child: _AvatarMenuItem(
            icon: Icons.person_outline_rounded,
            label: 'Profile',
          ),
        ),
        PopupMenuItem(
          value: _AvatarMenuAction.myCourses,
          child: _AvatarMenuItem(
            icon: Icons.menu_book_rounded,
            label: 'My Courses',
          ),
        ),
        PopupMenuItem(
          value: _AvatarMenuAction.certificates,
          child: _AvatarMenuItem(
            icon: Icons.workspace_premium_outlined,
            label: 'Certificates',
          ),
        ),
        PopupMenuItem(
          value: _AvatarMenuAction.settings,
          child: _AvatarMenuItem(
            icon: Icons.settings_outlined,
            label: 'Settings',
          ),
        ),
        PopupMenuDivider(),
        PopupMenuItem(
          value: _AvatarMenuAction.logout,
          child: _AvatarMenuItem(
            icon: Icons.logout_rounded,
            label: 'Logout',
            danger: true,
          ),
        ),
      ],
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF2C403F)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Container(
            color: const Color(0xFF123C39),
            alignment: Alignment.center,
            child: const Text(
              'A',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _AvatarMenuAction {
  profile,
  myCourses,
  certificates,
  settings,
  logout,
}

class _AvatarMenuItem extends StatelessWidget {
  const _AvatarMenuItem({
    required this.icon,
    required this.label,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? const Color(0xFFFF7B88) : const Color(0xFFDCE4E3);

    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF023D3B),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFF11D7E0), size: 27),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFFE9F0F0),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryItem {
  const _CategoryItem(this.icon, this.label);

  final IconData icon;
  final String label;
}

class _ContinueLessonCard extends StatelessWidget {
  const _ContinueLessonCard({
    required this.title,
    required this.mentor,
    required this.progressLabel,
    required this.progressValue,
    required this.onTap,
  });

  final String title;
  final String mentor;
  final String progressLabel;
  final double progressValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
        child: Container(
          width: 286,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        decoration: BoxDecoration(
          color: const Color(0xFF023D3B),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    progressLabel,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFFEAF1F0),
                          fontSize: 11,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'By $mentor',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFFD1DADA),
                          fontSize: 11,
                        ),
                  ),
                  const SizedBox(height: 12),
                  const Spacer(),
                  Container(
                    width: 96,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFF20D4CF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'Continue',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _MiniProgressRing(progress: progressValue),
          ],
        ),
      ),
    );
  }
}

class _MiniProgressRing extends StatelessWidget {
  const _MiniProgressRing({
    required this.progress,
  });

  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      height: 84,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 10,
            backgroundColor: const Color(0xFF6E8B89),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
          ),
          Center(
            child: Text(
              '${(progress * 100).round()}%',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedCourseCard extends StatelessWidget {
  const _FeaturedCourseCard({
    required this.imagePath,
    required this.title,
    required this.rating,
    required this.learners,
    required this.onTap,
  });

  final String imagePath;
  final String title;
  final String rating;
  final String learners;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isNetwork = imagePath.startsWith('http://') ||
        imagePath.startsWith('https://');
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 240,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 140,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
              ),
              clipBehavior: Clip.antiAlias,
              child: isNetwork
                  ? Image.network(
                      imagePath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Image.asset(
                        'assets/images/featured/feature_course_stock_market_made.png',
                        fit: BoxFit.cover,
                      ),
                    )
                  : Image.asset(
                      imagePath,
                      fit: BoxFit.cover,
                    ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: Color(0xFFD6D7DB),
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  '$rating ($learners)',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFFD6D7DB),
                        fontSize: 13,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedCoursePlaceholderCard extends StatelessWidget {
  const _FeaturedCoursePlaceholderCard();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 140,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF102425),
                  Color(0xFF162F31),
                ],
              ),
              border: Border.all(color: const Color(0xFF214244)),
            ),
            child: Center(
              child: Icon(
                Icons.auto_awesome_mosaic_rounded,
                color: Colors.white.withValues(alpha: 0.30),
                size: 34,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 110,
            height: 12,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: 190,
            height: 16,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 150,
            height: 16,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
  }
}

class _StrategyCoursePlaceholderCard extends StatelessWidget {
  const _StrategyCoursePlaceholderCard();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF101F39),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF22385D)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 122,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF15284A),
                    Color(0xFF1D365E),
                  ],
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.show_chart_rounded,
                  color: Colors.white.withValues(alpha: 0.24),
                  size: 34,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: 94,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: 170,
              height: 16,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 200,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 150,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StrategyCourseCard extends StatelessWidget {
  const _StrategyCourseCard({
    required this.imagePath,
    required this.title,
    required this.description,
    required this.meta,
    required this.onTap,
  });

  final String imagePath;
  final String title;
  final String description;
  final String meta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isNetwork = imagePath.startsWith('http://') ||
        imagePath.startsWith('https://');
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 240,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF101F39),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF22385D)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 112,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: isNetwork
                          ? Image.network(
                              imagePath,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: const Color(0xFF0F223B),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.image_not_supported_outlined,
                                  color: Colors.white54,
                                ),
                              ),
                            )
                          : Image.asset(
                              imagePath,
                              fit: BoxFit.cover,
                            ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.18),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      top: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E2250),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          meta,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFFD6D7DB),
                      fontSize: 12,
                      height: 1.25,
                    ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: Color(0xFFD6D7DB),
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    meta,
                    style: const TextStyle(
                      color: Color(0xFFD6D7DB),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrokerCourseCard extends StatelessWidget {
  const _BrokerCourseCard({
    required this.imagePath,
    required this.title,
    required this.description,
    required this.meta,
    required this.onTap,
  });

  final String imagePath;
  final String title;
  final String description;
  final String meta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isNetwork = imagePath.startsWith('http://') ||
        imagePath.startsWith('https://');
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF081313),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF163332)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: isNetwork
                  ? Image.network(
                      imagePath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Image.asset(
                        'assets/images/broker/dhan_logo.jpeg',
                        fit: BoxFit.cover,
                      ),
                    )
                  : Image.asset(
                      imagePath,
                      fit: BoxFit.cover,
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFFA7BCBB),
                          height: 1.35,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.play_circle_outline_rounded,
                        color: Color(0xFF12D7DF),
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          meta,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color: const Color(0xFFD5E3E2),
                                fontWeight: FontWeight.w600,
                              ),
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

class _BrokerCoursePlaceholderCard extends StatelessWidget {
  const _BrokerCoursePlaceholderCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF081313),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF163332)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HomeSkeleton(width: 58, height: 58, radius: 12),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HomeSkeleton(width: double.infinity, height: 16),
                SizedBox(height: 8),
                _HomeSkeleton(width: double.infinity, height: 12),
                SizedBox(height: 6),
                _HomeSkeleton(width: 180, height: 12),
                SizedBox(height: 12),
                _HomeSkeleton(width: 110, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InvestorTopicCard extends StatelessWidget {
  const _InvestorTopicCard({
    required this.imagePath,
    required this.title,
    required this.description,
    required this.meta,
    required this.onTap,
  });

  final String imagePath;
  final String title;
  final String description;
  final String meta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isNetwork = imagePath.startsWith('http://') ||
        imagePath.startsWith('https://');
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 240,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 138,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: isNetwork
                        ? Image.network(
                            imagePath,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Image.asset(
                              'assets/images/investor/iepf_recovery.png',
                              fit: BoxFit.cover,
                            ),
                          )
                        : Image.asset(
                            imagePath,
                            fit: BoxFit.cover,
                          ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.16),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0E2250),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        meta,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFFD6D7DB),
                    fontSize: 12,
                    height: 1.25,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InvestorTopicPlaceholderCard extends StatelessWidget {
  const _InvestorTopicPlaceholderCard();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          _HomeSkeleton(width: 240, height: 138, radius: 14),
          SizedBox(height: 12),
          _HomeSkeleton(width: 90, height: 12),
          SizedBox(height: 10),
          _HomeSkeleton(width: 210, height: 16),
          SizedBox(height: 8),
          _HomeSkeleton(width: 200, height: 12),
          SizedBox(height: 8),
          _HomeSkeleton(width: 160, height: 12),
        ],
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton({
    required this.width,
    required this.height,
    this.radius = 10,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
