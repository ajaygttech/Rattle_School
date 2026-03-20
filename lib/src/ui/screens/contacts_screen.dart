import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  static const Color _bg = Color(0xFF030808);
  static const Color _panel = Color(0xFF081414);
  static const Color _stroke = Color(0xFF17302F);
  static const Color _text = Color(0xFFEAF0EF);
  static const Color _muted = Color(0xFF8EA09D);
  static const Color _accent = Color(0xFF1ED5D0);

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<Contact> _contacts = [];
  bool _loading = true;
  bool _permissionDenied = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadContacts();
    _searchController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _isSupportedPlatform {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  Future<void> _loadContacts() async {
    if (!_isSupportedPlatform) {
      setState(() {
        _loading = false;
        _permissionDenied = false;
        _errorMessage =
            'Contacts access is available only on Android and iPhone builds.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _permissionDenied = false;
      _errorMessage = null;
    });

    try {
      final granted = await FlutterContacts.requestPermission(
        readonly: true,
      );
      if (!granted) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _permissionDenied = true;
        });
        return;
      }

      final contacts = await FlutterContacts.getContacts(
        withProperties: true,
        withPhoto: false,
      );
      contacts.sort((a, b) => a.displayName.compareTo(b.displayName));
      if (!mounted) return;
      setState(() {
        _contacts
          ..clear()
          ..addAll(contacts);
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = 'Failed to load contacts. $error';
      });
    }
  }

  List<Contact> get _filteredContacts {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _contacts;
    return _contacts.where((contact) {
      final haystack = [
        contact.displayName,
        ...contact.phones.map((phone) => phone.number),
        ...contact.emails.map((email) => email.address),
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filteredContacts = _filteredContacts;

    return Scaffold(
      backgroundColor: ContactsScreen._bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
          child: Column(
            children: [
              Row(
                children: [
                  _HeaderButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'My Contacts',
                    style: textTheme.titleLarge?.copyWith(
                      color: ContactsScreen._text,
                      fontSize: 20,
                    ),
                  ),
                  const Spacer(),
                  _HeaderButton(
                    icon: Icons.refresh_rounded,
                    onTap: _loadContacts,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: ContactsScreen._panel,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: ContactsScreen._stroke),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Access Contacts',
                      style: textTheme.titleMedium?.copyWith(
                        color: ContactsScreen._text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Contacts are shown only after the user grants permission on this device.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: ContactsScreen._muted,
                        height: 1.5,
                      ),
                    ),
                    if (_contacts.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      TextField(
                        controller: _searchController,
                        style: const TextStyle(color: ContactsScreen._text),
                        decoration: InputDecoration(
                          hintText: 'Search contacts',
                          hintStyle: const TextStyle(
                            color: ContactsScreen._muted,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: ContactsScreen._muted,
                          ),
                          filled: true,
                          fillColor: const Color(0xFF0B1515),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: ContactsScreen._stroke,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: ContactsScreen._accent,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            ContactsScreen._accent,
                          ),
                        ),
                      )
                    : _buildBody(context, filteredContacts),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, List<Contact> filteredContacts) {
    final textTheme = Theme.of(context).textTheme;

    if (_permissionDenied) {
      return _StateCard(
        title: 'Permission required',
        message:
            'Allow contact permission from the system prompt or app settings to view contacts.',
        buttonLabel: 'Try Again',
        onPressed: _loadContacts,
      );
    }

    if (_errorMessage != null) {
      return _StateCard(
        title: 'Unable to load contacts',
        message: _errorMessage!,
        buttonLabel: 'Retry',
        onPressed: _loadContacts,
      );
    }

    if (_contacts.isEmpty) {
      return const _StateCard(
        title: 'No contacts found',
        message: 'This device does not have any visible contacts yet.',
      );
    }

    if (filteredContacts.isEmpty) {
      return const _StateCard(
        title: 'No matching contacts',
        message: 'Try a different name, phone number, or email.',
      );
    }

    return ListView.separated(
      itemCount: filteredContacts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final contact = filteredContacts[index];
        final firstPhone = contact.phones.isEmpty ? '' : contact.phones.first.number;
        final firstEmail =
            contact.emails.isEmpty ? '' : contact.emails.first.address;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ContactsScreen._panel,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: ContactsScreen._stroke),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFF123C39),
                child: Text(
                  _initials(contact.displayName),
                  style: textTheme.titleMedium?.copyWith(
                    color: ContactsScreen._text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.displayName.isEmpty
                          ? 'Unnamed contact'
                          : contact.displayName,
                      style: textTheme.titleMedium?.copyWith(
                        color: ContactsScreen._text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (firstPhone.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        firstPhone,
                        style: textTheme.bodyMedium?.copyWith(
                          color: ContactsScreen._muted,
                        ),
                      ),
                    ],
                    if (firstEmail.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        firstEmail,
                        style: textTheme.bodySmall?.copyWith(
                          color: ContactsScreen._muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _initials(String displayName) {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return 'C';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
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
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ContactsScreen._stroke),
        ),
        child: Icon(icon, color: ContactsScreen._text, size: 20),
      ),
    );
  }
}

class _StateCard extends StatelessWidget {
  const _StateCard({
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
          color: ContactsScreen._panel,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: ContactsScreen._stroke),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                color: ContactsScreen._text,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: ContactsScreen._muted,
                height: 1.5,
              ),
            ),
            if (buttonLabel != null && onPressed != null) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onPressed,
                style: FilledButton.styleFrom(
                  backgroundColor: ContactsScreen._accent,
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
