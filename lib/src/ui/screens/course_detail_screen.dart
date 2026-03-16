import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_html/flutter_html.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:rook_academy_ui/src/data/models/course.dart';
import 'package:rook_academy_ui/src/data/services/course_backend.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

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
    final hasCourseData = course != null;
    final resolvedCover = course == null
        ? ''
        : _courseBackend.resolveImageUrl(course.coverImage);
    final lessonItems = _remoteLessons
        .map(
          (lesson) => _LessonItem(
            imagePath: lesson.thumbnailUrl.isEmpty
                ? ''
                : _courseBackend.resolveImageUrl(lesson.thumbnailUrl),
            title: lesson.name,
            description: lesson.description,
            duration: lesson.duration,
            mediaType: lesson.mediaType,
            mediaUrl: lesson.mediaUrl.isEmpty
                ? ''
                : _courseBackend.resolveImageUrl(lesson.mediaUrl),
          ),
        )
        .toList();
    final courseDetails = course?.details.isNotEmpty == true
        ? course!.details
        : course?.description.isNotEmpty == true
            ? course!.description
            : '';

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
                                errorBuilder: (_, __, ___) => const _CoverPlaceholder(),
                              )
                            else
                              const _CoverPlaceholder(),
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
                    if (hasCourseData) ...[
                      if (course.heading.isNotEmpty)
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
                              course.title,
                              style: textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '₹${course.price}',
                            style: textTheme.titleLarge?.copyWith(
                              color: _accent,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              course.category,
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
                      if (course.creatorName.isNotEmpty)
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
                              course.creatorName,
                              style: textTheme.bodyMedium?.copyWith(
                                color: _accent,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                    ] else
                      const _CourseHeaderPlaceholder(),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Icon(
                          Icons.people_outline_rounded,
                          color: Colors.white70,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: hasCourseData
                              ? Wrap(
                                  spacing: 18,
                                  runSpacing: 8,
                                  crossAxisAlignment:
                                      WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      '${lessonItems.length} Lessons',
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: Colors.white.withValues(
                                          alpha: 0.78,
                                        ),
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      course.courseType.toUpperCase(),
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: Colors.white.withValues(
                                          alpha: 0.78,
                                        ),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                )
                              : const Row(
                                  children: [
                                    _SkeletonBlock(width: 92, height: 12),
                                    SizedBox(width: 18),
                                    _SkeletonBlock(width: 70, height: 12),
                                  ],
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
                    Builder(
                      builder: (context) {
                        final tabController = DefaultTabController.of(context);
                        return AnimatedBuilder(
                          animation: tabController,
                          builder: (context, _) {
                            final selectedIndex =
                                tabController.index.clamp(0, 2);
                            switch (selectedIndex) {
                              case 1:
                                return _LessonTab(lessons: lessonItems);
                              case 2:
                                return _ReviewsTab(reviews: _reviews);
                              case 0:
                              default:
                                return _DetailsTab(
                                  description: courseDetails,
                                );
                            }
                          },
                        );
                      },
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
        if (description.isEmpty)
          const _DetailsPlaceholder()
        else
          _HtmlDescription(description: description, bodyText: bodyText),
      ],
    );
  }
}

class _HtmlDescription extends StatelessWidget {
  const _HtmlDescription({
    required this.description,
    required this.bodyText,
  });

  final String description;
  final Widget Function(String text) bodyText;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasHtml = description.contains('<') && description.contains('>');

    if (!hasHtml) {
      return bodyText(description);
    }

    return Html(
      data: description,
      style: {
        'body': Style(
          margin: Margins.zero,
          padding: HtmlPaddings.zero,
          color: Colors.white.withValues(alpha: 0.78),
          fontSize: FontSize(14),
          lineHeight: const LineHeight(1.65),
        ),
        'p': Style(
          margin: Margins.only(bottom: 14),
        ),
        'li': Style(
          color: Colors.white.withValues(alpha: 0.78),
          fontSize: FontSize(14),
          lineHeight: const LineHeight(1.65),
        ),
        'h1': Style(
          color: Colors.white,
          fontSize: FontSize(24),
          fontWeight: FontWeight.w700,
          margin: Margins.only(bottom: 12),
        ),
        'h2': Style(
          color: Colors.white,
          fontSize: FontSize(20),
          fontWeight: FontWeight.w700,
          margin: Margins.only(bottom: 10),
        ),
        'h3': Style(
          color: Colors.white,
          fontSize: FontSize(17),
          fontWeight: FontWeight.w700,
          margin: Margins.only(bottom: 8),
        ),
        'strong': Style(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
        'a': Style(
          color: _CourseDetailScreenState._accent,
          textDecoration: TextDecoration.none,
        ),
        'blockquote': Style(
          color: Colors.white.withValues(alpha: 0.78),
          border: Border(
            left: BorderSide(
              color: _CourseDetailScreenState._accent.withValues(alpha: 0.50),
              width: 3,
            ),
          ),
          padding: HtmlPaddings.only(left: 12),
          margin: Margins.only(bottom: 14),
        ),
      },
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
        if (lessons.isEmpty)
          const _LessonPlaceholderList()
        else
          ...lessons.map((lesson) => _LessonTile(lesson: lesson)),
      ],
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF112021),
            Color(0xFF183133),
          ],
        ),
      ),
    );
  }
}

class _CourseHeaderPlaceholder extends StatelessWidget {
  const _CourseHeaderPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        _SkeletonBlock(width: 120, height: 12),
        SizedBox(height: 10),
        _SkeletonBlock(width: double.infinity, height: 18),
        SizedBox(height: 8),
        _SkeletonBlock(width: 220, height: 18),
        SizedBox(height: 12),
        _SkeletonBlock(width: 92, height: 28, radius: 999),
      ],
    );
  }
}

class _DetailsPlaceholder extends StatelessWidget {
  const _DetailsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SkeletonBlock(width: double.infinity, height: 14),
        SizedBox(height: 10),
        _SkeletonBlock(width: double.infinity, height: 14),
        SizedBox(height: 10),
        _SkeletonBlock(width: 260, height: 14),
        SizedBox(height: 22),
        _SkeletonBlock(width: double.infinity, height: 14),
        SizedBox(height: 10),
        _SkeletonBlock(width: 210, height: 14),
      ],
    );
  }
}

class _LessonPlaceholderList extends StatelessWidget {
  const _LessonPlaceholderList();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _LessonPlaceholderCard(),
        SizedBox(height: 14),
        _LessonPlaceholderCard(),
        SizedBox(height: 14),
        _LessonPlaceholderCard(),
      ],
    );
  }
}

class _LessonPlaceholderCard extends StatelessWidget {
  const _LessonPlaceholderCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SkeletonBlock(width: 96, height: 78, radius: 14),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SkeletonBlock(width: double.infinity, height: 16),
                SizedBox(height: 10),
                _SkeletonBlock(width: double.infinity, height: 12),
                SizedBox(height: 8),
                _SkeletonBlock(width: 170, height: 12),
                SizedBox(height: 12),
                _SkeletonBlock(width: 110, height: 24, radius: 999),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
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
    final hasImage = lesson.imagePath.isNotEmpty;
    final isNetwork = lesson.imagePath.startsWith('http://') ||
        lesson.imagePath.startsWith('https://');
    final isPdf = lesson.mediaType.toLowerCase() == 'pdf';
    final mediaLabel = switch (lesson.mediaType.toLowerCase()) {
      'audio' => 'Audio lesson',
      'pdf' => 'PDF lesson',
      _ => 'Video lesson',
    };

    return InkWell(
      onTap: !isPdf || lesson.mediaUrl.isEmpty
          ? null
          : () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _PdfLessonReaderScreen(
                    title: lesson.title,
                    pdfUrl: lesson.mediaUrl,
                  ),
                ),
              );
            },
      borderRadius: BorderRadius.circular(20),
      child: Container(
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
                child: !hasImage
                    ? const _LessonMediaPlaceholder()
                    : isNetwork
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _CourseDetailScreenState._accent.withValues(
                            alpha: 0.14,
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          mediaLabel,
                          style: textTheme.bodySmall?.copyWith(
                            color: _CourseDetailScreenState._accent,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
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
                      if (isPdf && lesson.mediaUrl.isNotEmpty) ...[
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.menu_book_rounded,
                          color: _CourseDetailScreenState._accent,
                          size: 16,
                        ),
                      ],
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

class _LessonMediaPlaceholder extends StatelessWidget {
  const _LessonMediaPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0C1B1A),
      alignment: Alignment.center,
      child: Icon(
        Icons.image_outlined,
        color: Colors.white.withValues(alpha: 0.34),
      ),
    );
  }
}

class _PdfLessonReaderScreen extends StatefulWidget {
  const _PdfLessonReaderScreen({
    required this.title,
    required this.pdfUrl,
  });

  final String title;
  final String pdfUrl;

  @override
  State<_PdfLessonReaderScreen> createState() => _PdfLessonReaderScreenState();
}

class _PdfLessonReaderScreenState extends State<_PdfLessonReaderScreen> {
  final PdfViewerController _pdfController = PdfViewerController();
  int _pageNumber = 1;
  int _pageCount = 1;
  bool _controlsVisible = true;
  bool _annotationToolbarVisible = false;
  bool _preparing = true;
  double _downloadProgress = 0;
  String? _readerError;
  File? _cachedPdfFile;
  PdfAnnotationMode _annotationMode = PdfAnnotationMode.none;
  Timer? _annotationToolbarTimer;

  @override
  void dispose() {
    _annotationToolbarTimer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _preparePdf();
  }

  Future<void> _preparePdf() async {
    setState(() {
      _preparing = true;
      _readerError = null;
      _downloadProgress = 0;
    });

    final client = http.Client();

    try {
      final directory = await getTemporaryDirectory();
      final cacheFile = File(
        '${directory.path}/${_cacheFileName(widget.pdfUrl)}.pdf',
      );

      if (await cacheFile.exists() && await cacheFile.length() > 0) {
        if (!mounted) return;
        setState(() {
          _cachedPdfFile = cacheFile;
          _preparing = false;
        });
        return;
      }

      final request = http.Request('GET', Uri.parse(widget.pdfUrl));
      final response = await client.send(request);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Failed to fetch PDF (${response.statusCode})');
      }

      final sink = cacheFile.openWrite();
      var received = 0;
      final total = response.contentLength ?? 0;

      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0 && mounted) {
          setState(() {
            _downloadProgress = received / total;
          });
        }
      }
      await sink.close();

      if (!mounted) return;
      setState(() {
        _cachedPdfFile = cacheFile;
        _preparing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _readerError = 'Unable to open this PDF right now.';
        _preparing = false;
      });
    } finally {
      client.close();
    }
  }

  String _cacheFileName(String value) {
    var hash = 0;
    for (final codeUnit in utf8.encode(value)) {
      hash = (hash * 31 + codeUnit) & 0x7fffffff;
    }
    return 'lesson_$hash';
  }

  void _setAnnotationMode(PdfAnnotationMode mode) {
    _scheduleAnnotationToolbarHide();
    setState(() {
      _annotationMode = mode;
      _pdfController.annotationMode = mode;
    });
  }

  void _toggleAnnotationToolbar() {
    _annotationToolbarTimer?.cancel();
    setState(() {
      _annotationToolbarVisible = !_annotationToolbarVisible;
    });
    if (_annotationToolbarVisible) {
      _scheduleAnnotationToolbarHide();
    }
  }

  void _scheduleAnnotationToolbarHide() {
    _annotationToolbarTimer?.cancel();
    _annotationToolbarTimer = Timer(const Duration(minutes: 1), () {
      if (!mounted) return;
      setState(() {
        _annotationToolbarVisible = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020707),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_preparing) {
      return Center(
        child: Container(
          width: 240,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF091516),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  color: _CourseDetailScreenState._accent,
                  strokeWidth: 3,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Preparing reader',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _downloadProgress > 0
                    ? 'Downloading ${(100 * _downloadProgress).toStringAsFixed(0)}%'
                    : 'Loading your book...',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_readerError != null || _cachedPdfFile == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.menu_book_rounded,
                color: Colors.white54,
                size: 40,
              ),
              const SizedBox(height: 14),
              Text(
                _readerError ?? 'Unable to open this PDF right now.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _preparePdf,
                style: FilledButton.styleFrom(
                  backgroundColor: _CourseDetailScreenState._accent,
                  foregroundColor: const Color(0xFF021010),
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() {
                _controlsVisible = !_controlsVisible;
              });
            },
            child: SfPdfViewer.file(
              _cachedPdfFile!,
              controller: _pdfController,
              canShowPaginationDialog: false,
              canShowScrollHead: false,
              enableDoubleTapZooming: true,
              pageSpacing: 0,
              maxZoomLevel: 4,
              scrollDirection: PdfScrollDirection.horizontal,
              pageLayoutMode: PdfPageLayoutMode.single,
              onDocumentLoaded: (details) {
                _pdfController.zoomLevel = 1;
                if (!mounted) return;
                setState(() {
                  _pageCount = details.document.pages.count;
                  _pageNumber = 1;
                });
              },
              onPageChanged: (details) {
                if (!mounted) return;
                setState(() {
                  _pageNumber = details.newPageNumber;
                });
              },
            ),
          ),
        ),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          left: 0,
          right: 0,
          top: _controlsVisible ? 0 : -110,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.58),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed:
                            _pageNumber > 1 ? _pdfController.previousPage : null,
                        icon: const Icon(
                          Icons.chevron_left_rounded,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '$_pageNumber / $_pageCount',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        onPressed:
                            _pageNumber < _pageCount ? _pdfController.nextPage : null,
                        icon: const Icon(
                          Icons.chevron_right_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 14,
          bottom: 18,
          child: SafeArea(
            top: false,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  width: _annotationToolbarVisible ? 0 : 44,
                  height: 44,
                  child: _annotationToolbarVisible
                      ? const SizedBox.shrink()
                      : Material(
                          color: Colors.black.withValues(alpha: 0.42),
                          elevation: 0,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: _toggleAnnotationToolbar,
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.08),
                                    Colors.white.withValues(alpha: 0.03),
                                  ],
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.12),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.20),
                                    blurRadius: 14,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.edit_note_rounded,
                                color: Color(0xFFD9FDFC),
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  child: _annotationToolbarVisible
                      ? Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.58),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _AnnotationChip(
                                    label: 'Read',
                                    icon: Icons.menu_book_rounded,
                                    selected:
                                        _annotationMode == PdfAnnotationMode.none,
                                    onTap: () =>
                                        _setAnnotationMode(PdfAnnotationMode.none),
                                  ),
                                  const SizedBox(width: 8),
                                  _AnnotationChip(
                                    label: 'Highlight',
                                    icon: Icons.highlight_alt_rounded,
                                    selected: _annotationMode ==
                                        PdfAnnotationMode.highlight,
                                    onTap: () => _setAnnotationMode(
                                      PdfAnnotationMode.highlight,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _AnnotationChip(
                                    label: 'Underline',
                                    icon: Icons.format_underline_rounded,
                                    selected: _annotationMode ==
                                        PdfAnnotationMode.underline,
                                    onTap: () => _setAnnotationMode(
                                      PdfAnnotationMode.underline,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _AnnotationChip(
                                    label: 'Note',
                                    icon: Icons.sticky_note_2_outlined,
                                    selected: _annotationMode ==
                                        PdfAnnotationMode.stickyNote,
                                    onTap: () => _setAnnotationMode(
                                      PdfAnnotationMode.stickyNote,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: _toggleAnnotationToolbar,
                                      borderRadius: BorderRadius.circular(999),
                                      child: Container(
                                        width: 38,
                                        height: 38,
                                        alignment: Alignment.center,
                                        child: const Icon(
                                          Icons.close_rounded,
                                          color: Colors.white70,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AnnotationChip extends StatelessWidget {
  const _AnnotationChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? _CourseDetailScreenState._accent.withValues(alpha: 0.18)
              : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? _CourseDetailScreenState._accent.withValues(alpha: 0.8)
                : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected
                  ? _CourseDetailScreenState._accent
                  : Colors.white70,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? _CourseDetailScreenState._accent
                    : Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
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
    required this.mediaType,
    required this.mediaUrl,
  });

  final String imagePath;
  final String title;
  final String description;
  final String duration;
  final String mediaType;
  final String mediaUrl;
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
