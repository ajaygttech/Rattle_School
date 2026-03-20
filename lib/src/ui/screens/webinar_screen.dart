import 'package:flutter/material.dart';
import 'package:rook_academy_ui/src/ui/services/app_share_service.dart';

class WebinarScreen extends StatefulWidget {
  const WebinarScreen({super.key});

  @override
  State<WebinarScreen> createState() => _WebinarScreenState();
}

class _WebinarScreenState extends State<WebinarScreen> {
  int _selectedIndex = 0;

  static const List<_WebinarItem> _upcoming = [
    _WebinarItem(
      title: 'Live Options Strategy Room',
      subtitle:
          'Understand expiry structure, option chain reading, and practical entries with live chart discussion.',
      date: 'Mar 18, 2026',
      time: '7:00 PM',
      duration: '90 min',
      speaker: 'Ranjit Saha',
      badge: 'Upcoming',
      accent: Color(0xFF1ED5D0),
      imagePath: 'assets/images/featured/feature_course_stock_market_made.png',
    ),
    _WebinarItem(
      title: 'Intraday Setup Masterclass',
      subtitle:
          'Build intraday bias, identify high-probability zones, and structure a repeatable execution checklist.',
      date: 'Mar 20, 2026',
      time: '6:30 PM',
      duration: '75 min',
      speaker: 'Soham Sharma',
      badge: 'Seats Open',
      accent: Color(0xFF8BA7D9),
      imagePath: 'assets/images/slider/top_banner2.png',
    ),
    _WebinarItem(
      title: 'Algo Trading with Broker APIs',
      subtitle:
          'Learn how to connect signals, risk checks, and order execution into a practical automation workflow.',
      date: 'Mar 23, 2026',
      time: '8:00 PM',
      duration: '100 min',
      speaker: 'Ammar Ali',
      badge: 'Advanced',
      accent: Color(0xFFE8C46D),
      imagePath: 'assets/images/featured/feature_course_profitable_trading.png',
    ),
  ];

  static const List<_WebinarItem> _replays = [
    _WebinarItem(
      title: 'Price Action for Swing Trading',
      subtitle:
          'Replay session covering structure, momentum shifts, and continuation entries across timeframes.',
      date: 'Replay',
      time: 'Available now',
      duration: '82 min',
      speaker: 'Tufan Nag',
      badge: 'Replay',
      accent: Color(0xFF1ED5D0),
      imagePath: 'assets/images/slider/top_banner1.png',
    ),
    _WebinarItem(
      title: 'Beginner Trading Psychology',
      subtitle:
          'Recorded webinar on confidence building, discipline, and emotional control in execution.',
      date: 'Replay',
      time: 'Available now',
      duration: '64 min',
      speaker: 'Shuchi Rungta',
      badge: 'Popular',
      accent: Color(0xFF8BA7D9),
      imagePath: 'assets/images/featured/feature_course_master_on_price.png',
    ),
  ];

  Future<void> _shareWebinar(_WebinarItem item) async {
    final shareText = StringBuffer()
      ..writeln('Join this webinar on RATTLE SCHOOL')
      ..writeln()
      ..writeln(item.title)
      ..writeln('${item.date} • ${item.time}')
      ..writeln('Duration: ${item.duration}')
      ..writeln('Speaker: ${item.speaker}')
      ..writeln()
      ..writeln(item.subtitle);

    await AppShareService.showShareOptions(
      context,
      title: item.title,
      message: shareText.toString().trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final items = _selectedIndex == 0 ? _upcoming : _replays;

    return Scaffold(
      backgroundColor: const Color(0xFF020707),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
          children: [
            Text(
              'Webinar Hub',
              style: textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Join upcoming market sessions, reserve seats, and revisit expert webinar recordings from one clean dashboard.',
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
                    Color(0xFF0C4743),
                    Color(0xFF071B1A),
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
                          'Featured Session',
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => _shareWebinar(_upcoming.first),
                        icon: const Icon(
                          Icons.share_outlined,
                          color: Color(0xFF1ED5D0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: SizedBox(
                      height: 244,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/images/featured/feature_course_stock_market_made.png',
                            fit: BoxFit.cover,
                            alignment: Alignment.center,
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.78),
                                  Colors.black.withValues(alpha: 0.26),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomLeft,
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.14),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white.withValues(alpha: 0.16),
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: const Text(
                                          'SR',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'Hosted by Shuchi Rungta',
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: Colors.white.withValues(alpha: 0.90),
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Market Outlook & Weekly Trading Map',
                                    style: textTheme.titleLarge?.copyWith(
                                      color: Colors.white,
                                      fontSize: 21,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Get a structured weekly market view, actionable watchlists, and key event zones before the next trading cycle starts.',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: const Color(0xFFE1EBEA),
                                      height: 1.45,
                                      fontSize: 13,
                                    ),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: const [
                      Expanded(
                        child: _WebinarMetric(
                          value: '12',
                          label: 'Upcoming',
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _WebinarMetric(
                          value: '38',
                          label: 'Replays',
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _WebinarMetric(
                          value: '4.9',
                          label: 'Avg Rating',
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
                    child: _WebinarSegment(
                      label: 'Upcoming',
                      selected: _selectedIndex == 0,
                      onTap: () => setState(() => _selectedIndex = 0),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _WebinarSegment(
                      label: 'Replays',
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
                  _selectedIndex == 0 ? 'Upcoming Webinars' : 'Recorded Webinars',
                  style: textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  '${items.length} sessions',
                  style: textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF8BA7D9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...items.map(
              (item) => _WebinarCard(
                item: item,
                onShare: () => _shareWebinar(item),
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
                      color: const Color(0xFF0E2D2B),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.notifications_active_outlined,
                      color: Color(0xFF1ED5D0),
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reminder & seat alerts',
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Enable reminders to get notified before live sessions start and when high-demand webinars open for registration.',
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

class _WebinarSegment extends StatelessWidget {
  const _WebinarSegment({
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

class _WebinarMetric extends StatelessWidget {
  const _WebinarMetric({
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

class _WebinarCard extends StatelessWidget {
  const _WebinarCard({
    required this.item,
    required this.onShare,
  });

  final _WebinarItem item;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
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
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 152,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    item.imagePath,
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.60),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.34),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        item.speaker,
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: item.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.badge,
                  style: textTheme.bodySmall?.copyWith(
                    color: item.accent,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onShare,
                icon: const Icon(
                  Icons.share_outlined,
                  color: Color(0xFF8FA3A1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            item.title,
            style: textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.subtitle,
            style: textTheme.bodyMedium?.copyWith(
              color: const Color(0xFFB7C8C7),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _InfoPill(icon: Icons.calendar_month_outlined, label: item.date),
              _InfoPill(icon: Icons.schedule_rounded, label: item.time),
              _InfoPill(icon: Icons.timer_outlined, label: item.duration),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFF0E2D2B),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  _initials(item.speaker),
                  style: textTheme.titleSmall?.copyWith(
                    color: const Color(0xFF1ED5D0),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.speaker,
                  style: textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              FilledButton(
                onPressed: () {},
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1ED5D0),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.event_available_rounded, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Reserve',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.split(' ');
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0D2221),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF1ED5D0), size: 16),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _WebinarItem {
  const _WebinarItem({
    required this.title,
    required this.subtitle,
    required this.date,
    required this.time,
    required this.duration,
    required this.speaker,
    required this.badge,
    required this.accent,
    required this.imagePath,
  });

  final String title;
  final String subtitle;
  final String date;
  final String time;
  final String duration;
  final String speaker;
  final String badge;
  final Color accent;
  final String imagePath;
}
