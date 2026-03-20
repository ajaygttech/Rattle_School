import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_html/flutter_html.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:rook_academy_ui/src/auth/models/auth_user.dart';
import 'package:rook_academy_ui/src/data/models/course.dart';
import 'package:rook_academy_ui/src/data/services/course_backend.dart';
import 'package:rook_academy_ui/src/data/services/learning_progress_store.dart';
import 'package:rook_academy_ui/src/ui/services/app_share_service.dart';
import 'package:rook_academy_ui/src/ui/services/screen_capture_service.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:video_player/video_player.dart';

class CourseDetailScreen extends StatefulWidget {
  const CourseDetailScreen({
    super.key,
    required this.onBack,
    required this.currentUser,
    this.courseId,
  });

  final VoidCallback onBack;
  final AuthUser currentUser;
  final int? courseId;

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  static const Color _accent = Color(0xFF22D8D3);
  final CourseBackend _courseBackend = CourseBackend();
  Course? _course;
  List<Lesson> _remoteLessons = [];
  Map<int, LearningProgressEntry> _lessonProgress = const {};
  bool _loading = false;
  String? _error;
  bool _resumeHandled = false;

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
      final progressEntries = await LearningProgressStore.instance.loadEntries(
        widget.currentUser.phone,
      );
      final lessonProgress = <int, LearningProgressEntry>{};
      for (final entry in progressEntries) {
        if (entry.courseId == widget.courseId) {
          lessonProgress[entry.lessonId] = entry;
        }
      }
      if (!mounted) return;
      setState(() {
        _course = course;
        _remoteLessons = lessons;
        _lessonProgress = lessonProgress;
        _loading = false;
      });
      _resumePendingLesson(course, lessons, lessonProgress);
    } catch (error) {
      debugPrint('CourseDetailScreen load failed: $error');
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load course. Check backend connectivity.';
        _loading = false;
      });
    }
  }

  Future<void> _reloadLessonProgress() async {
    if (widget.courseId == null) return;
    final progressEntries = await LearningProgressStore.instance.loadEntries(
      widget.currentUser.phone,
    );
    if (!mounted) return;
    setState(() {
      _lessonProgress = {
        for (final entry in progressEntries)
          if (entry.courseId == widget.courseId) entry.lessonId: entry,
      };
    });
  }

  void _resumePendingLesson(
    Course course,
    List<Lesson> lessons,
    Map<int, LearningProgressEntry> lessonProgress,
  ) {
    if (_resumeHandled || widget.courseId == null) return;
    _resumeHandled = true;
    final pending = LearningProgressStore.instance.consumePendingResume(
      userPhone: widget.currentUser.phone,
      courseId: widget.courseId!,
    );
    if (pending == null) return;

    Lesson? matchedLesson;
    for (final lesson in lessons) {
      if (lesson.id == pending.lessonId) {
        matchedLesson = lesson;
        break;
      }
    }
    if (matchedLesson == null || matchedLesson.mediaType.toLowerCase() != 'pdf') {
      return;
    }

    final lesson = matchedLesson;
    final mediaUrl = lesson.mediaUrl.isEmpty
        ? ''
        : _courseBackend.resolveImageUrl(lesson.mediaUrl);
    if (mediaUrl.isEmpty) return;

    final savedPage = lessonProgress[lesson.id]?.pageNumber ?? pending.pageNumber;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context)
          .push(
            MaterialPageRoute<void>(
              builder: (_) => _PdfLessonReaderScreen(
                title: lesson.name,
                pdfUrl: mediaUrl,
                currentUserPhone: widget.currentUser.phone,
                courseId: course.id,
                courseTitle: course.title,
                creatorName: course.creatorName,
                lessonId: lesson.id,
                lessonTitle: lesson.name,
                initialPage: savedPage,
              ),
            ),
          )
          .then((_) => _reloadLessonProgress());
    });
  }

  Future<void> _shareCourse() async {
    final course = _course;
    if (course == null) return;
    final shareText = StringBuffer()
      ..writeln('Check out this course on RATTLE SCHOOL')
      ..writeln()
      ..writeln(course.title)
      ..writeln('Category: ${course.category}')
      ..writeln('Level: ${course.level}')
      ..writeln('Duration: ${course.duration}')
      ..writeln()
      ..writeln(course.description);

    await AppShareService.showShareOptions(
      context,
      title: course.title,
      message: shareText.toString().trim(),
    );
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
            courseId: course?.id ?? widget.courseId ?? 0,
            courseTitle: course?.title ?? '',
            creatorName: course?.creatorName ?? '',
            lessonId: lesson.id,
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
            resumePage: _lessonProgress[lesson.id]?.pageNumber ?? 1,
            pageCount: _lessonProgress[lesson.id]?.pageCount ?? 0,
            streamKind: lesson.streamKind,
          ),
        )
        .toList();
    final lessonMediaTypes = _remoteLessons
        .map((lesson) => lesson.mediaType.trim().toLowerCase())
        .where((type) => type.isNotEmpty)
        .toSet();
    final courseMediaLabel = lessonMediaTypes.length > 1
        ? 'MIXED'
        : lessonMediaTypes.isNotEmpty
            ? lessonMediaTypes.first.toUpperCase()
            : (course?.courseType.toUpperCase() ?? '');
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
                        _ActionButton(
                          icon: Icons.share_outlined,
                          onTap: _shareCourse,
                        ),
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
                                      courseMediaLabel,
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
                                return _LessonTab(
                                  lessons: lessonItems,
                                  currentUserPhone: widget.currentUser.phone,
                                  onLessonClosed: _reloadLessonProgress,
                                );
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
  const _LessonTab({
    required this.lessons,
    required this.currentUserPhone,
    required this.onLessonClosed,
  });

  final List<_LessonItem> lessons;
  final String currentUserPhone;
  final VoidCallback onLessonClosed;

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
          ...lessons.map(
            (lesson) => _LessonTile(
              lesson: lesson,
              currentUserPhone: currentUserPhone,
              onLessonClosed: onLessonClosed,
            ),
          ),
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
  const _LessonTile({
    required this.lesson,
    required this.currentUserPhone,
    required this.onLessonClosed,
  });

  final _LessonItem lesson;
  final String currentUserPhone;
  final VoidCallback onLessonClosed;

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
      onTap: lesson.mediaUrl.isEmpty
          ? null
          : () {
              if (!isPdf) {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => _SecureVideoLessonScreen(
                      title: lesson.title,
                      mediaUrl: lesson.mediaUrl,
                      streamKind: lesson.streamKind,
                    ),
                  ),
                );
                return;
              }
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _PdfLessonReaderScreen(
                    title: lesson.title,
                    pdfUrl: lesson.mediaUrl,
                    currentUserPhone: currentUserPhone,
                    courseId: lesson.courseId,
                    courseTitle: lesson.courseTitle,
                    creatorName: lesson.creatorName,
                    lessonId: lesson.lessonId,
                    lessonTitle: lesson.title,
                    initialPage: lesson.resumePage,
                  ),
                ),
              ).then((_) => onLessonClosed());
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
                        if (lesson.pageCount > 0) ...[
                          const SizedBox(width: 6),
                          Text(
                            'Page ${lesson.resumePage}',
                            style: textTheme.bodySmall?.copyWith(
                              color: const Color(0xFF9FE6E4),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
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
    required this.currentUserPhone,
    required this.courseId,
    required this.courseTitle,
    required this.creatorName,
    required this.lessonId,
    required this.lessonTitle,
    required this.initialPage,
  });

  final String title;
  final String pdfUrl;
  final String currentUserPhone;
  final int courseId;
  final String courseTitle;
  final String creatorName;
  final int lessonId;
  final String lessonTitle;
  final int initialPage;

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
  bool _initialJumpDone = false;

  @override
  void dispose() {
    _annotationToolbarTimer?.cancel();
    _saveProgress();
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
                if (!_initialJumpDone && widget.initialPage > 1) {
                  _initialJumpDone = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _pdfController.jumpToPage(widget.initialPage);
                  });
                }
                if (!mounted) return;
                setState(() {
                  _pageCount = details.document.pages.count;
                  _pageNumber = widget.initialPage.clamp(
                    1,
                    details.document.pages.count,
                  );
                });
                _saveProgress();
              },
              onPageChanged: (details) {
                if (!mounted) return;
                setState(() {
                  _pageNumber = details.newPageNumber;
                });
                _saveProgress();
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

  void _saveProgress() {
    LearningProgressStore.instance.savePdfProgress(
      userPhone: widget.currentUserPhone,
      courseId: widget.courseId,
      courseTitle: widget.courseTitle,
      creatorName: widget.creatorName,
      lessonId: widget.lessonId,
      lessonTitle: widget.lessonTitle,
      pageNumber: _pageNumber,
      pageCount: _pageCount,
    );
  }
}

class _SecureVideoLessonScreen extends StatefulWidget {
  const _SecureVideoLessonScreen({
    required this.title,
    required this.mediaUrl,
    required this.streamKind,
  });

  final String title;
  final String mediaUrl;
  final String streamKind;

  @override
  State<_SecureVideoLessonScreen> createState() =>
      _SecureVideoLessonScreenState();
}

class _SecureVideoLessonScreenState extends State<_SecureVideoLessonScreen> {
  VideoPlayerController? _controller;
  StreamSubscription<bool>? _captureSubscription;
  bool _loading = true;
  bool _controlsVisible = true;
  bool _isCaptured = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
    _watchCaptureState();
  }

  @override
  void dispose() {
    _captureSubscription?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _watchCaptureState() async {
    final initial = await ScreenCaptureService.instance.isCaptured();
    if (!mounted) return;
    setState(() {
      _isCaptured = initial;
    });
    _captureSubscription =
        ScreenCaptureService.instance.captureStream().listen((captured) async {
      if (_controller != null && captured) {
        await _controller!.pause();
      }
      if (!mounted) return;
      setState(() {
        _isCaptured = captured;
      });
    });
  }

  Future<void> _initializePlayer() async {
    try {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.mediaUrl),
        formatHint: widget.streamKind == 'hls' ? VideoFormat.hls : null,
      );
      await controller.initialize();
      await controller.setLooping(false);
      if (!_isCaptured) {
        await controller.play();
      }
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to play this secure video right now.';
        _loading = false;
      });
      debugPrint('Secure video playback failed: $error');
    }
  }

  Future<void> _togglePlayback() async {
    final controller = _controller;
    if (controller == null) return;
    if (_isCaptured) return;
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: const Color(0xFF020707),
        body: const Center(
          child: CircularProgressIndicator(
            color: _CourseDetailScreenState._accent,
          ),
        ),
      );
    }

    if (_error != null || _controller == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF020707),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  color: Colors.white54,
                  size: 42,
                ),
                const SizedBox(height: 14),
                Text(
                  _error ?? 'Unable to open video.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final controller = _controller!;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () {
          setState(() {
            _controlsVisible = !_controlsVisible;
          });
        },
        child: Stack(
          children: [
            Center(
              child: AspectRatio(
                aspectRatio: controller.value.aspectRatio == 0
                    ? 16 / 9
                    : controller.value.aspectRatio,
                child: VideoPlayer(controller),
              ),
            ),
            if (_isCaptured)
              Positioned.fill(
                child: Container(
                  color: Colors.black,
                  alignment: Alignment.center,
                  child: const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Screen capture detected.\nPlayback paused for content protection.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
            if (_controlsVisible)
              Positioned.fill(
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _ActionButton(
                              icon: Icons.arrow_back_ios_new_rounded,
                              onTap: () => Navigator.of(context).pop(),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                widget.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.12),
                                ),
                              ),
                              child: Text(
                                widget.streamKind == 'hls'
                                    ? 'Adaptive Stream'
                                    : 'Secure Stream',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Center(
                          child: InkWell(
                            onTap: _togglePlayback,
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              width: 74,
                              height: 74,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.48),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.14),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                controller.value.isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 36,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                        VideoProgressIndicator(
                          controller,
                          allowScrubbing: !_isCaptured,
                          colors: const VideoProgressColors(
                            playedColor: _CourseDetailScreenState._accent,
                            bufferedColor: Color(0x669FE6E4),
                            backgroundColor: Color(0x33FFFFFF),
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
    required this.courseId,
    required this.courseTitle,
    required this.creatorName,
    required this.lessonId,
    required this.imagePath,
    required this.title,
    required this.description,
    required this.duration,
    required this.mediaType,
    required this.mediaUrl,
    required this.resumePage,
    required this.pageCount,
    required this.streamKind,
  });

  final int courseId;
  final String courseTitle;
  final String creatorName;
  final int lessonId;
  final String imagePath;
  final String title;
  final String description;
  final String duration;
  final String mediaType;
  final String mediaUrl;
  final int resumePage;
  final int pageCount;
  final String streamKind;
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
