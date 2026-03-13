import 'dart:async';

import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenCourse,
    required this.onOpenNotifications,
  });

  final VoidCallback onOpenCourse;
  final VoidCallback onOpenNotifications;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showSearch = false;
  int _sliderIndex = 0;
  late final PageController _pageController;
  Timer? _sliderTimer;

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
    _CategoryItem(Icons.menu_book_rounded, 'My courses'),
    _CategoryItem(Icons.workspace_premium_outlined, 'Certificate'),
    _CategoryItem(Icons.videocam_outlined, 'Webinar'),
    _CategoryItem(Icons.folder_open_outlined, 'Resources'),
  ];

  static const List<_StrategyCourseItem> _strategyCourses = [
    _StrategyCourseItem(
      title: 'RSI Reversal Strategy',
      description: 'Oversold and overbought entries using RSI confirmation.',
      meta: 'Recorded course',
    ),
    _StrategyCourseItem(
      title: 'EMA Crossover Setup',
      description: 'Trend entries with fast and slow EMA crossover logic.',
      meta: 'Live + recorded',
    ),
    _StrategyCourseItem(
      title: 'VWAP Intraday Strategy',
      description: 'Intraday bias, pullback entries and session filters.',
      meta: 'Recorded course',
    ),
    _StrategyCourseItem(
      title: 'MACD Momentum Strategy',
      description: 'Momentum continuation entries with MACD histogram.',
      meta: 'Recorded course',
    ),
    _StrategyCourseItem(
      title: 'Bollinger Band Breakout',
      description: 'Volatility expansion breakout setup with confirmation.',
      meta: 'Masterclass',
    ),
  ];

  static final List<_BrokerCourseItem> _brokerCourses = [
    _BrokerCourseItem(
      imagePath: _brokerImages[0],
      title: 'Dhan API Integration',
      description: 'Login, order placement, holdings and market data setup.',
      meta: '8 lessons',
    ),
    _BrokerCourseItem(
      imagePath: _brokerImages[1],
      title: 'Zerodha API Integration',
      description: 'Kite connect auth flow, profile sync and execution flow.',
      meta: '10 lessons',
    ),
    _BrokerCourseItem(
      imagePath: _brokerImages[2],
      title: 'Angel One API',
      description: 'SmartAPI session handling, order APIs and websocket feed.',
      meta: '7 lessons',
    ),
  ];

  static final List<_InvestorTopicItem> _investorTopics = [
    _InvestorTopicItem(
      imagePath: _investorImages[0],
      title: 'Recovery of Unclaimed Share for IEPF',
      description: 'Claim transfer process, forms, verification and filing.',
      meta: 'Investor support',
    ),
    _InvestorTopicItem(
      imagePath: _investorImages[1],
      title: 'Recovery of Lost Shares',
      description: 'Duplicate certificate process and ownership proof steps.',
      meta: 'Documentation guide',
    ),
    _InvestorTopicItem(
      imagePath: _investorImages[2],
      title: 'Shares Dematerialization',
      description: 'Physical to demat conversion workflow and compliance.',
      meta: 'Step by step',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _sliderTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final nextIndex = (_sliderIndex + 1) % _sliderImages.length;
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _sliderTimer?.cancel();
    _pageController.dispose();
    super.dispose();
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
                          onTap: widget.onOpenNotifications,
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
                            onTap: widget.onOpenCourse,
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
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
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
                    InkWell(
                      onTap: widget.onOpenCourse,
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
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
                                    'Ongoing 38/42',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: const Color(0xFFEAF1F0),
                                          fontSize: 13,
                                        ),
                                  ),
                                  const SizedBox(height: 18),
                                  Text(
                                    'Basic UI/UX Designer',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'By Azamat Boimatov',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: const Color(0xFFD1DADA),
                                          fontSize: 13,
                                        ),
                                  ),
                                  const SizedBox(height: 22),
                                  Container(
                                    width: 106,
                                    height: 42,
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
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            const _ProgressRing(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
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
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _FeaturedCourseCard(
                            imagePath: _featuredCourseImages[0],
                            title: 'Stock Markets Made Easy',
                            rating: '4.4',
                            learners: '328679 Learners',
                            onTap: widget.onOpenCourse,
                          ),
                          const SizedBox(width: 14),
                          _FeaturedCourseCard(
                            imagePath: _featuredCourseImages[1],
                            title: 'Masterclass on Price Action Trading',
                            rating: '4.7',
                            learners: '5366 Learners',
                            onTap: widget.onOpenCourse,
                          ),
                          const SizedBox(width: 14),
                          _FeaturedCourseCard(
                            imagePath: _featuredCourseImages[2],
                            title: 'Profitable Trading Setups',
                            rating: '4.7',
                            learners: '2145 Learners',
                            onTap: widget.onOpenCourse,
                          ),
                        ],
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
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _strategyCourses.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final course = _strategyCourses[index];
                          return _StrategyCourseCard(
                            imagePath: _strategyImages[index],
                            title: course.title,
                            description: course.description,
                            meta: course.meta,
                            onTap: widget.onOpenCourse,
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
                    Column(
                      children: List.generate(
                        _brokerCourses.length,
                        (index) {
                          final course = _brokerCourses[index];
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom:
                                  index == _brokerCourses.length - 1 ? 0 : 12,
                            ),
                            child: _BrokerCourseCard(
                              imagePath: course.imagePath,
                              title: course.title,
                              description: course.description,
                              meta: course.meta,
                              onTap: widget.onOpenCourse,
                            ),
                          );
                        },
                      ),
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
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _investorTopics.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final topic = _investorTopics[index];
                          return _InvestorTopicCard(
                            imagePath: topic.imagePath,
                            title: topic.title,
                            description: topic.description,
                            meta: topic.meta,
                            onTap: widget.onOpenCourse,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                height: 72,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: const BoxDecoration(
                  color: Color(0xFF020707),
                  border: Border(
                    top: BorderSide(color: Color(0xFF121B1B)),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _BottomIcon(icon: Icons.home_filled, active: true),
                    _BottomIcon(icon: Icons.play_circle_outline_rounded),
                    _BottomIcon(icon: Icons.favorite_border_rounded),
                    _BottomIcon(icon: Icons.person_outline_rounded),
                  ],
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
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF2C403F)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: const Color(0xFFDCE4E3), size: 22),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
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
    );
  }
}

class _CategoryItem {
  const _CategoryItem(this.icon, this.label);

  final IconData icon;
  final String label;
}

class _StrategyCourseItem {
  const _StrategyCourseItem({
    required this.title,
    required this.description,
    required this.meta,
  });

  final String title;
  final String description;
  final String meta;
}

class _BrokerCourseItem {
  const _BrokerCourseItem({
    required this.imagePath,
    required this.title,
    required this.description,
    required this.meta,
  });

  final String imagePath;
  final String title;
  final String description;
  final String meta;
}

class _InvestorTopicItem {
  const _InvestorTopicItem({
    required this.imagePath,
    required this.title,
    required this.description,
    required this.meta,
  });

  final String imagePath;
  final String title;
  final String description;
  final String meta;
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 118,
      height: 118,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CircularProgressIndicator(
            value: 0.75,
            strokeWidth: 14,
            backgroundColor: Color(0xFF849C9B),
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
          Center(
            child: Text(
              '75%',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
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
              child: Image.asset(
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
                      child: Image.asset(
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
              const Row(
                children: [
                  Icon(
                    Icons.star_rounded,
                    color: Color(0xFFD6D7DB),
                    size: 16,
                  ),
                  SizedBox(width: 4),
                  Text(
                    '4.8 Strategy course',
                    style: TextStyle(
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
              child: Image.asset(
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
                    child: Image.asset(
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

class _BottomIcon extends StatelessWidget {
  const _BottomIcon({
    required this.icon,
    this.active = false,
  });

  final IconData icon;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      color: active ? const Color(0xFF12D7DF) : const Color(0xFFD8DDDC),
      size: 29,
    );
  }
}
