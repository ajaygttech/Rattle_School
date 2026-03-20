import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rook_academy_ui/src/data/models/announcement.dart';
import 'package:rook_academy_ui/src/data/services/announcement_backend.dart';
import 'package:rook_academy_ui/src/data/services/announcement_store.dart';
import 'package:url_launcher/url_launcher.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({
    super.key,
    required this.onBack,
    required this.userKey,
  });

  final VoidCallback onBack;
  final String userKey;

  static const Color _bg = Color(0xFF030808);
  static const Color _panel = Color(0xFF051816);
  static const Color _panelActive = Color(0xFF063330);
  static const Color _stroke = Color(0xFF17302F);
  static const Color _text = Color(0xFFEAF0EF);
  static const Color _muted = Color(0xFF93A3A1);
  static const Color _iconBg = Color(0xFF082A28);
  static const Color _accent = Color(0xFF1ED5D0);
  static const Color _danger = Color(0xFFFF7B88);

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final AnnouncementBackend _backend = AnnouncementBackend();
  final AnnouncementStore _store = AnnouncementStore.instance;

  List<Announcement> _items = const <Announcement>[];
  Set<int> _seenIds = <int>{};
  Set<int> _dismissedIds = <int>{};
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final state = await _store.load(widget.userKey);
      final items = await _backend.getAnnouncements();
      final visible = items
          .where((item) => !state.dismissedIds.contains(item.id))
          .toList();

      final newIds = visible
          .where((item) => !state.seenIds.contains(item.id))
          .map((item) => item.id)
          .toSet();

      if (newIds.isNotEmpty) {
        await SystemSound.play(SystemSoundType.click);
      }

      final updatedSeenIds = {...state.seenIds, ...visible.map((item) => item.id)};
      await _store.save(
        widget.userKey,
        state.copyWith(seenIds: updatedSeenIds),
      );

      if (!mounted) return;
      setState(() {
        _items = visible;
        _seenIds = updatedSeenIds;
        _dismissedIds = state.dismissedIds;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = error.toString();
      });
    }
  }

  Future<void> _dismissAnnouncement(Announcement item) async {
    final nextDismissed = {..._dismissedIds, item.id};
    final nextItems = _items.where((entry) => entry.id != item.id).toList();
    await _store.save(
      widget.userKey,
      AnnouncementState(
        seenIds: _seenIds,
        dismissedIds: nextDismissed,
      ),
    );

    if (!mounted) return;
    setState(() {
      _dismissedIds = nextDismissed;
      _items = nextItems;
    });
  }

  Future<void> _clearAll() async {
    final nextDismissed = {..._dismissedIds, ..._items.map((item) => item.id)};
    await _store.save(
      widget.userKey,
      AnnouncementState(
        seenIds: _seenIds,
        dismissedIds: nextDismissed,
      ),
    );

    if (!mounted) return;
    setState(() {
      _dismissedIds = nextDismissed;
      _items = const <Announcement>[];
    });
  }

  Future<void> _openDetails(Announcement item) async {
    final imageUrl = _backend.resolveImageUrl(item.imageUrl);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: NotificationScreen._panel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return _NotificationDetailsSheet(
          item: item,
          imageUrl: imageUrl,
          onRemove: () async {
            Navigator.of(context).pop();
            await _dismissAnnouncement(item);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: NotificationScreen._bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
          child: Column(
            children: [
              Row(
                children: [
                  _HeaderButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: widget.onBack,
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Notification',
                    style: textTheme.titleLarge?.copyWith(
                      color: NotificationScreen._text,
                      fontSize: 18,
                    ),
                  ),
                  const Spacer(),
                  _HeaderButton(
                    icon: Icons.refresh_rounded,
                    onTap: _loadNotifications,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Text(
                    '${_items.length} items',
                    style: textTheme.bodyMedium?.copyWith(
                      color: NotificationScreen._muted,
                    ),
                  ),
                  const Spacer(),
                  if (_items.isNotEmpty)
                    TextButton.icon(
                      onPressed: _clearAll,
                      icon: const Icon(
                        Icons.delete_sweep_outlined,
                        size: 18,
                      ),
                      label: const Text('Clear All'),
                      style: TextButton.styleFrom(
                        foregroundColor: NotificationScreen._danger,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            NotificationScreen._accent,
                          ),
                        ),
                      )
                    : _buildBody(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_errorMessage != null) {
      return _FeedMessage(
        title: 'Notifications unavailable',
        message: _errorMessage!,
        buttonLabel: 'Retry',
        onPressed: _loadNotifications,
      );
    }

    if (_items.isEmpty) {
      return const _FeedMessage(
        title: 'No notifications',
        message: 'You can clear notifications for yourself. New ones will appear here.',
      );
    }

    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: _items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final item = _items[index];
        return _AnnouncementListTile(
          item: item,
          onTap: () => _openDetails(item),
          onRemove: () => _dismissAnnouncement(item),
        );
      },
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

class _FeedMessage extends StatelessWidget {
  const _FeedMessage({
    required this.title,
    required this.message,
    this.buttonLabel,
    this.onPressed,
  });

  final String title;
  final String message;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: NotificationScreen._panel,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: NotificationScreen._stroke),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                color: NotificationScreen._text,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: NotificationScreen._muted,
                height: 1.5,
              ),
            ),
            if (buttonLabel != null && onPressed != null) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onPressed,
                style: FilledButton.styleFrom(
                  backgroundColor: NotificationScreen._accent,
                  foregroundColor: const Color(0xFF031413),
                ),
                child: Text(buttonLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnnouncementListTile extends StatelessWidget {
  const _AnnouncementListTile({
    required this.item,
    required this.onTap,
    required this.onRemove,
  });

  final Announcement item;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
        decoration: BoxDecoration(
          color: NotificationScreen._panel,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: NotificationScreen._stroke),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                color: NotificationScreen._iconBg,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.notifications_active_outlined,
                color: NotificationScreen._accent,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      color: NotificationScreen._text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: NotificationScreen._muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatTimestamp(item.createdAt),
                    style: textTheme.bodySmall?.copyWith(
                      color: NotificationScreen._muted,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onRemove,
              icon: const Icon(
                Icons.close_rounded,
                color: NotificationScreen._muted,
              ),
              tooltip: 'Remove',
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationDetailsSheet extends StatelessWidget {
  const _NotificationDetailsSheet({
    required this.item,
    required this.imageUrl,
    required this.onRemove,
  });

  final Announcement item;
  final String imageUrl;
  final VoidCallback onRemove;

  Future<void> _openLink(BuildContext context) async {
    final uri = Uri.tryParse(item.linkUrl);
    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid link')),
      );
      return;
    }

    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open link')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: NotificationScreen._stroke,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: textTheme.titleLarge?.copyWith(
                        color: NotificationScreen._text,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onRemove,
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: NotificationScreen._danger,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _formatTimestamp(item.createdAt),
                style: textTheme.bodySmall?.copyWith(
                  color: NotificationScreen._muted,
                ),
              ),
              if (imageUrl.isNotEmpty) ...[
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: NotificationScreen._panelActive,
                          alignment: Alignment.center,
                          child: Text(
                            'Image unavailable',
                            style: textTheme.bodyMedium?.copyWith(
                              color: NotificationScreen._muted,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Text(
                item.message,
                style: textTheme.bodyLarge?.copyWith(
                  color: NotificationScreen._text,
                  height: 1.6,
                ),
              ),
              if (item.linkUrl.trim().isNotEmpty) ...[
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _openLink(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: NotificationScreen._accent,
                      foregroundColor: const Color(0xFF031413),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: const Text('Open Link'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _formatTimestamp(String raw) {
  if (raw.isEmpty) return 'Recently';
  final parsed = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
  if (parsed == null) {
    return raw;
  }

  final hour = parsed.hour % 12 == 0 ? 12 : parsed.hour % 12;
  final minute = parsed.minute.toString().padLeft(2, '0');
  final meridiem = parsed.hour >= 12 ? 'PM' : 'AM';
  return '${parsed.day}/${parsed.month}/${parsed.year} $hour:$minute $meridiem';
}
