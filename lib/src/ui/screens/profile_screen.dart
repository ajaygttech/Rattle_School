import 'package:flutter/material.dart';
import 'package:rook_academy_ui/src/auth/controllers/auth_controller.dart';
import 'package:rook_academy_ui/src/auth/models/auth_user.dart';
import 'package:rook_academy_ui/src/data/services/learning_progress_store.dart';
import 'package:rook_academy_ui/src/ui/screens/contacts_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
    required this.initialUser,
  });

  final AuthController controller;
  final AuthUser initialUser;

  static const Color _bg = Color(0xFF030808);
  static const Color _panel = Color(0xFF081414);
  static const Color _panelSoft = Color(0xFF0C1C1B);
  static const Color _stroke = Color(0xFF17302F);
  static const Color _text = Color(0xFFEAF0EF);
  static const Color _muted = Color(0xFF8EA09D);
  static const Color _accent = Color(0xFF1ED5D0);
  static const Color _gold = Color(0xFFF0C36A);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late AuthUser _user;
  bool _editing = false;
  bool _loading = true;
  int _activeCourses = 0;
  int _completionRate = 0;

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _trackController;
  late final TextEditingController _levelController;
  late final TextEditingController _weeklyController;
  late final TextEditingController _certificatesController;

  @override
  void initState() {
    super.initState();
    _user = widget.initialUser;
    _nameController = TextEditingController(text: _user.name);
    _emailController = TextEditingController(text: _displayEmail(_user.email));
    _addressController = TextEditingController(text: _user.address);
    _trackController = TextEditingController(text: _user.currentTrack);
    _levelController = TextEditingController(text: _user.learnerLevel);
    _weeklyController = TextEditingController(text: _user.weeklyCommitment);
    _certificatesController =
        TextEditingController(text: _user.certificatesEarned.toString());
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _trackController.dispose();
    _levelController.dispose();
    _weeklyController.dispose();
    _certificatesController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    await widget.controller.refreshProfile();
    final refreshed = widget.controller.user ?? widget.initialUser;
    final progress = await LearningProgressStore.instance.loadEntries(
      refreshed.phone,
    );
    final activeCourses = progress.map((entry) => entry.courseId).toSet().length;
    final completionRate = progress.isEmpty
        ? 0
        : (progress
                    .where((entry) => entry.isCompleted)
                    .length /
                progress.length *
                100)
            .round();
    if (!mounted) return;
    setState(() {
      _user = refreshed;
      _nameController.text = refreshed.name;
      _emailController.text = _displayEmail(refreshed.email);
      _addressController.text = refreshed.address;
      _trackController.text = refreshed.currentTrack;
      _levelController.text = refreshed.learnerLevel;
      _weeklyController.text = refreshed.weeklyCommitment;
      _certificatesController.text = refreshed.certificatesEarned.toString();
      _activeCourses = activeCourses;
      _completionRate = completionRate;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: ProfileScreen._bg,
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListenableBuilder(
                listenable: widget.controller,
                builder: (context, _) {
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
                    children: [
                      Row(
                        children: [
                          _IconButtonShell(
                            icon: Icons.arrow_back_ios_new_rounded,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            'Profile',
                            style: textTheme.titleLarge?.copyWith(
                              color: ProfileScreen._text,
                              fontSize: 20,
                            ),
                          ),
                          const Spacer(),
                          _IconButtonShell(
                            icon: _editing
                                ? Icons.close_rounded
                                : Icons.edit_outlined,
                            onTap: () => setState(() => _editing = !_editing),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildHeader(textTheme),
                      const SizedBox(height: 18),
                      _SectionCard(
                        title: 'Personal Details',
                        trailing: _editing
                            ? TextButton(
                                onPressed: widget.controller.isBusy
                                    ? null
                                    : _saveProfile,
                                child: const Text('Save'),
                              )
                            : null,
                        child: Column(
                          children: [
                            _editing
                                ? _EditableRow(
                                    icon: Icons.person_outline_rounded,
                                    label: 'Full Name',
                                    controller: _nameController,
                                  )
                                : _InfoRow(
                                    icon: Icons.person_outline_rounded,
                                    label: 'Full Name',
                                    value: _displayValue(_user.name),
                                  ),
                            _editing
                                ? _EditableRow(
                                    icon: Icons.home_work_outlined,
                                    label: 'Address',
                                    controller: _addressController,
                                  )
                                : _InfoRow(
                                    icon: Icons.home_work_outlined,
                                    label: 'Address',
                                    value: _displayValue(_user.address),
                                  ),
                            _InfoRow(
                              icon: Icons.phone_outlined,
                              label: 'Mobile',
                              value: _displayValue(_user.phone),
                            ),
                            _editing
                                ? _EditableRow(
                                    icon: Icons.mail_outline_rounded,
                                    label: 'Email',
                                    controller: _emailController,
                                  )
                                : _InfoRow(
                                    icon: Icons.mail_outline_rounded,
                                    label: 'Email',
                                    value: _displayValue(_user.email),
                                  ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SectionCard(
                        title: 'Learning Profile',
                        child: Column(
                          children: [
                            _InfoRow(
                              icon: Icons.menu_book_outlined,
                              label: 'Current Track',
                              value: _displayValue(_user.currentTrack),
                            ),
                            _InfoRow(
                              icon: Icons.school_outlined,
                              label: 'Level',
                              value: _displayValue(_user.learnerLevel),
                            ),
                            _InfoRow(
                              icon: Icons.workspace_premium_outlined,
                              label: 'Certificates Earned',
                              value: _user.certificatesEarned == 0
                                  ? ''
                                  : _user.certificatesEarned.toString(),
                            ),
                            _InfoRow(
                              icon: Icons.schedule_outlined,
                              label: 'Weekly Commitment',
                              value: _displayValue(_user.weeklyCommitment),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SectionCard(
                        title: 'Account Summary',
                        child: Column(
                          children: [
                            _InfoRow(
                              icon: Icons.play_circle_outline,
                              label: 'Active Courses',
                              value: _activeCourses.toString(),
                            ),
                            _InfoRow(
                              icon: Icons.analytics_outlined,
                              label: 'Completion Rate',
                              value: '$_completionRate%',
                            ),
                            _InfoRow(
                              icon: Icons.badge_outlined,
                              label: 'Member Profile',
                              value: _user.learnerLevel.isEmpty
                                  ? ''
                                  : '${_user.learnerLevel} learner',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SectionCard(
                        title: 'Device Access',
                        child: Column(
                          children: [
                            _InfoRow(
                              icon: Icons.contact_phone_outlined,
                              label: 'Contacts',
                              value: 'Open contacts after user permission',
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const ContactsScreen(),
                                    ),
                                  );
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: ProfileScreen._accent,
                                  foregroundColor: const Color(0xFF041615),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                icon: const Icon(Icons.contacts_rounded),
                                label: const Text('Open My Contacts'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (widget.controller.errorMessage != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEFE8),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            widget.controller.errorMessage!,
                            style: textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF9C3F1E),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: widget.controller.isBusy ? null : _logout,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFE16D77)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 18),
                          ),
                          icon: const Icon(
                            Icons.logout_rounded,
                            color: Color(0xFFFF8C96),
                          ),
                          label: Text(
                            'Log Out',
                            style: textTheme.titleMedium?.copyWith(
                              color: const Color(0xFFFF8C96),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }

  Widget _buildHeader(TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0E3F3B),
            Color(0xFF071716),
          ],
        ),
        border: Border.all(color: ProfileScreen._stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  _initials(_user.name),
                  style: textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _displayValue(_user.name),
                            style: textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: ProfileScreen._gold.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            _user.learnerLevel.isEmpty
                                ? 'Learning Profile'
                                : _user.learnerLevel,
                            style: textTheme.bodySmall?.copyWith(
                              color: ProfileScreen._gold,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => setState(() => _editing = !_editing),
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _editing
                                      ? Icons.close_rounded
                                      : Icons.edit_outlined,
                                  size: 14,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _editing ? 'Close' : 'Edit',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _displayValue(_user.phone),
                      style: textTheme.bodyMedium?.copyWith(
                        color: ProfileScreen._muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  value: '$_activeCourses',
                  label: 'Active Courses',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricTile(
                  value: '${_user.certificatesEarned}',
                  label: 'Certificates',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricTile(
                  value: '$_completionRate%',
                  label: 'Completion',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _saveProfile() async {
    final updated = _user.copyWith(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      address: _addressController.text.trim(),
    );
    final success = await widget.controller.updateProfile(updated);
    if (!mounted || !success) return;
    setState(() {
      _editing = false;
      _user = widget.controller.user ?? updated;
    });
  }

  Future<void> _logout() async {
    await widget.controller.signOut();
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
  }

  String _displayValue(String value) {
    return value.trim().isEmpty ? 'Not added yet' : value;
  }

  String _displayEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    final normalized = trimmed.toLowerCase();
    if (normalized.endsWith('@rook.local') ||
        normalized.endsWith('@placeholder.invalid')) {
      return '';
    }
    return trimmed;
  }

  String _initials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'P';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class _IconButtonShell extends StatelessWidget {
  const _IconButtonShell({
    required this.icon,
    this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: ProfileScreen._panel,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ProfileScreen._stroke),
        ),
        child: Icon(icon, color: ProfileScreen._text, size: 20),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ProfileScreen._panel,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ProfileScreen._stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: textTheme.titleLarge?.copyWith(
                    color: ProfileScreen._text,
                    fontSize: 18,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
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
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: ProfileScreen._panelSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: ProfileScreen._accent, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.bodySmall?.copyWith(
                    color: ProfileScreen._muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: textTheme.bodyLarge?.copyWith(
                    color: ProfileScreen._text,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EditableRow extends StatelessWidget {
  const _EditableRow({
    required this.icon,
    required this.label,
    required this.controller,
  });

  final IconData icon;
  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: ProfileScreen._panelSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: ProfileScreen._accent, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: TextField(
              controller: controller,
              style: const TextStyle(color: ProfileScreen._text),
              decoration: InputDecoration(
                labelText: label,
                labelStyle: const TextStyle(color: ProfileScreen._muted),
                filled: true,
                fillColor: ProfileScreen._panelSoft,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: ProfileScreen._stroke),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: ProfileScreen._stroke),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: ProfileScreen._accent),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
