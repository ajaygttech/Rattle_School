import 'package:flutter/material.dart';

class CertificatesScreen extends StatelessWidget {
  const CertificatesScreen({super.key});

  static const List<_CertificateItem> _certificates = [
    _CertificateItem(
      title: 'Technical Analysis Mastery',
      issuedOn: 'Feb 12, 2026',
      credentialId: 'RA-TA-2026-1187',
      instructor: 'Team Rattle',
      imagePath: 'assets/images/auth/registration_flow_strip_4x.png',
    ),
    _CertificateItem(
      title: 'Intraday Trading Playbook',
      issuedOn: 'Jan 28, 2026',
      credentialId: 'RA-IT-2026-0921',
      instructor: 'Ranjit Saha',
      imagePath: 'assets/images/featured/feature_course_stock_market_made.png',
    ),
    _CertificateItem(
      title: 'Moving Average Crossover Strategy',
      issuedOn: 'Dec 10, 2025',
      credentialId: 'RA-MA-2025-7734',
      instructor: 'Soham Sharma',
      imagePath: 'assets/images/featured/feature_course_master_on_price.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: const Color(0xFF020707),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
          children: [
            Row(
              children: [
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF2C403F)),
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Color(0xFFDCE4E3),
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Certificates',
                    style: textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Icon(Icons.workspace_premium_outlined,
                    color: Color(0xFFE8C46D)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'All your earned certificates are stored here. Download or verify anytime.',
              style: textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF9AA9A8),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF081414),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFF143230)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _MetricTile(
                      label: 'Total',
                      value: _certificates.length.toString(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: _MetricTile(
                      label: 'Verified',
                      value: '3',
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: _MetricTile(
                      label: 'Shareable',
                      value: '3',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ..._certificates
                .map((certificate) => _CertificateCard(certificate: certificate)),
          ],
        ),
      ),
    );
  }
}

class _CertificateCard extends StatelessWidget {
  const _CertificateCard({
    required this.certificate,
  });

  final _CertificateItem certificate;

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
              height: 150,
              width: double.infinity,
              child: Image.asset(
                certificate.imagePath,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            certificate.title,
            style: textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Instructor: ${certificate.instructor}',
            style: textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF9DB0AE),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _InfoPill(
                icon: Icons.calendar_month_outlined,
                label: certificate.issuedOn,
              ),
              const SizedBox(width: 10),
              _InfoPill(
                icon: Icons.verified_outlined,
                label: 'Verified',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Credential ID: ${certificate.credentialId}',
            style: textTheme.bodySmall?.copyWith(
              color: const Color(0xFFB7C8C7),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _CertificatePreviewScreen(
                          certificate: certificate,
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF1ED5D0)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  child: Text(
                    'View',
                    style: textTheme.titleSmall?.copyWith(
                      color: const Color(0xFF1ED5D0),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {},
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1ED5D0),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: const Text(
                    'Download',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0D2221),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF1ED5D0), size: 16),
          const SizedBox(width: 6),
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

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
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

class _CertificateItem {
  const _CertificateItem({
    required this.title,
    required this.issuedOn,
    required this.credentialId,
    required this.instructor,
    required this.imagePath,
  });

  final String title;
  final String issuedOn;
  final String credentialId;
  final String instructor;
  final String imagePath;
}

class _CertificatePreviewScreen extends StatelessWidget {
  const _CertificatePreviewScreen({
    required this.certificate,
  });

  final _CertificateItem certificate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: const Color(0xFF020707),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
          children: [
            Row(
              children: [
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF2C403F)),
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Color(0xFFDCE4E3),
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Certificate Preview',
                    style: textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 20,
                    ),
                  ),
                ),
                const Icon(
                  Icons.verified_outlined,
                  color: Color(0xFFE8C46D),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                height: 260,
                width: double.infinity,
                child: Image.asset(
                  certificate.imagePath,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              certificate.title,
              style: textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Issued to: Ajay Gupta',
              style: textTheme.bodyMedium?.copyWith(
                color: const Color(0xFFB7C8C7),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Instructor: ${certificate.instructor}',
              style: textTheme.bodyMedium?.copyWith(
                color: const Color(0xFFB7C8C7),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Issued on: ${certificate.issuedOn}',
              style: textTheme.bodyMedium?.copyWith(
                color: const Color(0xFFB7C8C7),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Credential ID: ${certificate.credentialId}',
              style: textTheme.bodySmall?.copyWith(
                color: const Color(0xFF9DB0AE),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF1ED5D0)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text(
                      'Share',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {},
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF1ED5D0),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text(
                      'Download',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
