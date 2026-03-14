import 'package:flutter/material.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({
    super.key,
    required this.onBack,
  });

  final VoidCallback onBack;

  static const Color _bg = Color(0xFF030808);
  static const Color _panel = Color(0xFF051816);
  static const Color _panelActive = Color(0xFF063330);
  static const Color _stroke = Color(0xFF17302F);
  static const Color _text = Color(0xFFEAF0EF);
  static const Color _muted = Color(0xFF93A3A1);
  static const Color _iconBg = Color(0xFF082A28);
  static const Color _accent = Color(0xFF1ED5D0);

  static const List<_NotificationGroup> _groups = [
    _NotificationGroup(
      label: 'Today',
      items: [
        _NotificationItem(
          title: 'Promo 20% Course UI/UX Design',
          subtitle: 'Get 20% promo Course UI/UX Design - don’t miss it',
          time: '6:00 AM',
          icon: Icons.confirmation_num_outlined,
          highlighted: true,
        ),
        _NotificationItem(
          title: 'Purchase Completed!',
          subtitle:
              'You already bought a class from Azamat Boimatov, Basic UI/UX Design',
          time: '7:30 AM',
          icon: Icons.shopping_cart_outlined,
        ),
      ],
    ),
    _NotificationGroup(
      label: 'Yesterday',
      items: [
        _NotificationItem(
          title: 'Course Completed',
          subtitle:
              'Done your class UI/UX Designer, give any feedback or rating for course',
          time: '2:30 AM',
          icon: Icons.task_alt_outlined,
        ),
        _NotificationItem(
          title: 'Promo 10% All Course',
          subtitle: 'Get 10% promo All Course - don’t miss it',
          time: '2:30 AM',
          icon: Icons.confirmation_num_outlined,
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
          child: Column(
            children: [
              Row(
                children: [
                  _HeaderButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: onBack,
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Notification',
                    style: textTheme.titleLarge?.copyWith(
                      color: _text,
                      fontSize: 18,
                    ),
                  ),
                  const Spacer(),
                  const _HeaderButton(icon: Icons.more_horiz_rounded),
                ],
              ),
              const SizedBox(height: 22),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: _groups.length,
                  itemBuilder: (context, groupIndex) {
                    final group = _groups[groupIndex];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: groupIndex == _groups.length - 1 ? 0 : 28,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.label,
                            style: textTheme.titleMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF020908),
                              border: Border.all(color: _stroke),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Column(
                              children: List.generate(group.items.length, (index) {
                                final item = group.items[index];
                                return _NotificationRow(
                                  item: item,
                                  showDivider: index != group.items.length - 1,
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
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
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: NotificationScreen._stroke),
        ),
        child: Icon(icon, color: NotificationScreen._text, size: 20),
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.item,
    required this.showDivider,
  });

  final _NotificationItem item;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: item.highlighted
            ? NotificationScreen._panelActive
            : NotificationScreen._panel,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(item.highlighted ? 22 : 0),
          bottom: Radius.circular(!showDivider ? 22 : 0),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: NotificationScreen._iconBg,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    item.icon,
                    color: NotificationScreen._accent,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: textTheme.titleMedium?.copyWith(
                          color: NotificationScreen._text,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.subtitle,
                        style: textTheme.bodyMedium?.copyWith(
                          color: NotificationScreen._muted,
                          height: 1.45,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            color: NotificationScreen._text,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            item.time,
                            style: textTheme.bodyMedium?.copyWith(
                              color: NotificationScreen._text,
                              fontSize: 14,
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
          if (showDivider)
            Divider(
              height: 1,
              thickness: 1,
              color: Colors.white.withValues(alpha: 0.05),
            ),
        ],
      ),
    );
  }
}

class _NotificationGroup {
  const _NotificationGroup({
    required this.label,
    required this.items,
  });

  final String label;
  final List<_NotificationItem> items;
}

class _NotificationItem {
  const _NotificationItem({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    this.highlighted = false,
  });

  final String title;
  final String subtitle;
  final String time;
  final IconData icon;
  final bool highlighted;
}
