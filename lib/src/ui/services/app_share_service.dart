import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AppShareService {
  const AppShareService._();

  static Future<void> showShareOptions(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF081414),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFF17302F),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Share $title',
                  style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'WhatsApp, SMS, Email, ya kisi bhi app me share karo.',
                  style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF93A3A1),
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _ShareOption(
                      icon: Icons.chat_rounded,
                      label: 'WhatsApp',
                      iconColor: Color(0xFF25D366),
                      backgroundColor: Color(0x1425D366),
                      borderColor: Color(0xFF1E7F4F),
                      onTap: () async {
                        Navigator.of(sheetContext).pop();
                        await _openWhatsApp(sheetContext, message);
                      },
                    ),
                    _ShareOption(
                      icon: Icons.sms_outlined,
                      label: 'Message',
                      onTap: () async {
                        Navigator.of(sheetContext).pop();
                        await _openSms(sheetContext, message);
                      },
                    ),
                    _ShareOption(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      onTap: () async {
                        Navigator.of(sheetContext).pop();
                        await _openEmail(sheetContext, title, message);
                      },
                    ),
                    _ShareOption(
                      icon: Icons.share_outlined,
                      label: 'More',
                      onTap: () async {
                        Navigator.of(sheetContext).pop();
                        await Share.share(message, subject: title);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Future<void> _openWhatsApp(BuildContext context, String message) async {
    final primary = Uri.parse(
      'whatsapp://send?text=${Uri.encodeComponent(message)}',
    );
    final fallback = Uri.parse(
      'https://wa.me/?text=${Uri.encodeComponent(message)}',
    );
    await _launchWithFallback(context, primary, fallback);
  }

  static Future<void> _openSms(BuildContext context, String message) async {
    final uri = Uri.parse('sms:?body=${Uri.encodeComponent(message)}');
    await _launchWithFallback(context, uri, null);
  }

  static Future<void> _openEmail(
    BuildContext context,
    String subject,
    String message,
  ) async {
    final uri = Uri(
      scheme: 'mailto',
      queryParameters: {
        'subject': subject,
        'body': message,
      },
    );
    await _launchWithFallback(context, uri, null);
  }

  static Future<void> _launchWithFallback(
    BuildContext context,
    Uri primary,
    Uri? fallback,
  ) async {
    if (await launchUrl(primary, mode: LaunchMode.externalApplication)) {
      return;
    }
    if (fallback != null &&
        await launchUrl(fallback, mode: LaunchMode.externalApplication)) {
      return;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Share app open nahi hua. "More" option use karo.'),
        ),
      );
    }
  }
}

class _ShareOption extends StatelessWidget {
  const _ShareOption({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor = const Color(0xFF1ED5D0),
    this.backgroundColor = const Color(0xFF0D1E1D),
    this.borderColor = const Color(0xFF17302F),
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color iconColor;
  final Color backgroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 104,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
