import 'package:flutter/material.dart';

class ResourceScreen extends StatefulWidget {
  const ResourceScreen({super.key});

  @override
  State<ResourceScreen> createState() => _ResourceScreenState();
}

class _ResourceScreenState extends State<ResourceScreen> {
  int _selectedIndex = 0;
  String _selectedBroker = 'Dhan';

  static const List<String> _tabs = [
    'Broker APIs',
    'Strategies',
    'Utilities',
  ];

  static const List<String> _brokers = [
    'Dhan',
    'Kotak',
    'Zerodha',
    'Angel One',
    'Upstox',
  ];

  static const List<_ResourceTemplate> _brokerTemplates = [
    _ResourceTemplate(
      title: 'Order Placement Code',
      subtitle:
          'Ready-to-use order placement flow with authentication, payload structure, and response handling.',
      badge: 'Paid',
      price: '₹999',
      format: 'Flutter / Python',
    ),
    _ResourceTemplate(
      title: 'WebSocket Market Feed Code',
      subtitle:
          'Live WebSocket connection flow, reconnection handling, subscription setup, and feed parsing.',
      badge: 'Premium',
      price: '₹1,299',
      format: 'Python / Node',
    ),
    _ResourceTemplate(
      title: 'OHLC Data Fetch Pack',
      subtitle:
          'Historical OHLC fetch structure, symbol mapping, interval handling, and response parsing.',
      badge: 'Paid',
      price: '₹899',
      format: 'REST / Python',
    ),
  ];

  static const List<_ResourcePack> _strategyPacks = [
    _ResourcePack(
      title: 'Moving Average Crossover Strategy Code',
      subtitle: 'Configurable EMA/SMA crossover strategy with entry-exit rules and alert logic.',
      badge: 'Best Seller',
      price: '₹799',
      broker: 'Strategy',
      format: 'Pine / Python',
      imagePath: 'assets/images/strategy/ema_crossover.png',
    ),
    _ResourcePack(
      title: 'VWAP Intraday Strategy Pack',
      subtitle: 'Intraday VWAP logic with session filters, pullback confirmation, and risk controls.',
      badge: 'Paid',
      price: '₹899',
      broker: 'Strategy',
      format: 'Pine / Algo',
      imagePath: 'assets/images/strategy/vwap.png',
    ),
    _ResourcePack(
      title: 'MACD Momentum Strategy Code',
      subtitle: 'Momentum continuation strategy with crossover, histogram confirmation, and exits.',
      badge: 'Pro',
      price: '₹699',
      broker: 'Strategy',
      format: 'Pine / Python',
      imagePath: 'assets/images/strategy/macd.png',
    ),
  ];

  static const List<_ResourcePack> _utilityPacks = [
    _ResourcePack(
      title: 'Trade Journal Template Pack',
      subtitle: 'Professional trade review, setup tracking, and emotional log sheets for serious learners.',
      badge: 'Toolkit',
      price: '₹499',
      broker: 'Utility',
      format: 'Sheets / Notion',
      imagePath: 'assets/images/investor/iepf_recovery.png',
    ),
    _ResourcePack(
      title: 'Risk Calculator Bundle',
      subtitle: 'Position sizing and stop-loss calculators for equity, intraday, and derivatives.',
      badge: 'Paid',
      price: '₹599',
      broker: 'Utility',
      format: 'Excel / App',
      imagePath: 'assets/images/investor/recovery_of_lost.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final resources = switch (_selectedIndex) {
      0 => _buildBrokerPacks(_selectedBroker),
      1 => _strategyPacks,
      _ => _utilityPacks,
    };

    return Scaffold(
      backgroundColor: const Color(0xFF020707),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
          children: [
            Text(
              'Resource Vault',
              style: textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Premium code packs, broker integrations, and strategy resources prepared for paid download and practical use.',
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
                          'Premium Downloads',
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Paid only',
                        style: textTheme.bodySmall?.copyWith(
                          color: const Color(0xFFE8C46D),
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Premium broker and strategy code vault',
                    style: textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Paid packs for order placement, WebSocket integration, strategy automation, and downloadable code resources.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFFD5E2E1),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Row(
                      children: const [
                        Expanded(
                          child: _CompactHeroPoint(
                            icon: Icons.code_rounded,
                            label: 'API Packs',
                          ),
                        ),
                        Expanded(
                          child: _CompactHeroPoint(
                            icon: Icons.auto_graph_rounded,
                            label: 'Algo Code',
                          ),
                        ),
                        Expanded(
                          child: _CompactHeroPoint(
                            icon: Icons.lock_outline_rounded,
                            label: 'Paid Unlock',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: const [
                      Expanded(
                        child: _VaultMetric(value: '24', label: 'Code Packs'),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _VaultMetric(value: '8', label: 'Brokers'),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _VaultMetric(value: '100%', label: 'Paid Access'),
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
                children: List.generate(
                  _tabs.length,
                  (index) => Expanded(
                    child: _ResourceTab(
                      label: _tabs[index],
                      selected: _selectedIndex == index,
                      onTap: () => setState(() => _selectedIndex = index),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text(
                  _tabs[_selectedIndex],
                  style: textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  '${resources.length} items',
                  style: textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF8BA7D9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (_selectedIndex == 0) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF081414),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF143230)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Broker',
                      style: textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Choose a broker to view the standard paid code packages available for download.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFFB7C8C7),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D2221),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF143230)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedBroker,
                          dropdownColor: const Color(0xFF0D2221),
                          iconEnabledColor: const Color(0xFF1ED5D0),
                          isExpanded: true,
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                          items: _brokers
                              .map(
                                (broker) => DropdownMenuItem<String>(
                                  value: broker,
                                  child: Text(broker),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() => _selectedBroker = value);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            ...resources.map((resource) => _ResourceCard(resource: resource)),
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
                      Icons.verified_outlined,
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
                          'Paid access only',
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Downloads unlock only after successful payment. This section is ready for premium code and strategy file delivery.',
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

  List<_ResourcePack> _buildBrokerPacks(String broker) {
    final brokerImage = switch (broker) {
      'Dhan' => 'assets/images/broker/dhan_logo.jpeg',
      'Zerodha' => 'assets/images/broker/kite_zerodha.png',
      'Angel One' => 'assets/images/broker/angleone.png',
      'Kotak' => 'assets/images/slider/top_banner3.png',
      'Upstox' => 'assets/images/slider/top_banner2.png',
      _ => 'assets/images/slider/top_banner1.png',
    };

    return _brokerTemplates
        .map(
          (template) => _ResourcePack(
            title: '$broker ${template.title}',
            subtitle: '${template.subtitle} Built specifically for $broker APIs.',
            badge: template.badge,
            price: template.price,
            broker: broker,
            format: template.format,
            imagePath: brokerImage,
          ),
        )
        .toList();
  }
}

class _ResourceTab extends StatelessWidget {
  const _ResourceTab({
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
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: selected ? Colors.white : const Color(0xFF9AA9A8),
                fontWeight: FontWeight.w700,
              ),
        ),
      ),
    );
  }
}

class _CompactHeroPoint extends StatelessWidget {
  const _CompactHeroPoint({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: const Color(0xFF1ED5D0), size: 18),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
        ),
      ],
    );
  }
}

class _VaultMetric extends StatelessWidget {
  const _VaultMetric({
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

class _ResourceCard extends StatelessWidget {
  const _ResourceCard({
    required this.resource,
  });

  final _ResourcePack resource;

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
              height: 148,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    resource.imagePath,
                    fit: BoxFit.cover,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.56),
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
                        resource.broker,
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
                  color: const Color(0xFFE8C46D).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  resource.badge,
                  style: textTheme.bodySmall?.copyWith(
                    color: const Color(0xFFE8C46D),
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                resource.price,
                style: textTheme.titleMedium?.copyWith(
                  color: const Color(0xFF1ED5D0),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            resource.title,
            style: textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            resource.subtitle,
            style: textTheme.bodyMedium?.copyWith(
              color: const Color(0xFFB7C8C7),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _MetaPill(icon: Icons.code_rounded, label: resource.format),
              _MetaPill(icon: Icons.lock_outline_rounded, label: 'Paid unlock'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _ResourceDetailScreen(resource: resource),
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
                    'View Details',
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

class _MetaPill extends StatelessWidget {
  const _MetaPill({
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

class _ResourcePack {
  const _ResourcePack({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.price,
    required this.broker,
    required this.format,
    required this.imagePath,
  });

  final String title;
  final String subtitle;
  final String badge;
  final String price;
  final String broker;
  final String format;
  final String imagePath;
}

class _ResourceDetailScreen extends StatelessWidget {
  const _ResourceDetailScreen({
    required this.resource,
  });

  final _ResourcePack resource;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final contents = _detailItems(resource);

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
                    'Resource Details',
                    style: textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                height: 220,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      resource.imagePath,
                      fit: BoxFit.cover,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.74),
                            Colors.black.withValues(alpha: 0.12),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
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
                                  color: const Color(0xFFE8C46D).withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  resource.badge,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: const Color(0xFFE8C46D),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                resource.price,
                                style: textTheme.titleLarge?.copyWith(
                                  color: const Color(0xFF1ED5D0),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            resource.title,
                            style: textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            resource.subtitle,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFFE0EBEA),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF081414),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF143230)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _MetaPill(
                          icon: Icons.apartment_rounded,
                          label: resource.broker,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MetaPill(
                          icon: Icons.code_rounded,
                          label: resource.format,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'What you get',
                    style: textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...contents.map((item) => _DetailBullet(label: item)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF081414),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF143230)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Access & delivery',
                    style: textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const _DetailBullet(
                    label: 'Instant unlock after successful payment',
                  ),
                  const _DetailBullet(
                    label: 'Downloadable source files and setup notes included',
                  ),
                  const _DetailBullet(
                    label: 'Use as a reference pack for learning and integration',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF1ED5D0)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      'Buy Now',
                      style: textTheme.titleMedium?.copyWith(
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
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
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

  List<String> _detailItems(_ResourcePack resource) {
    final lowerTitle = resource.title.toLowerCase();
    if (lowerTitle.contains('order placement')) {
      return [
        'Authentication and session initialization flow',
        'Order request payload structure',
        'Market, limit, and stop order examples',
        'Response parsing and error handling notes',
      ];
    }
    if (lowerTitle.contains('websocket')) {
      return [
        'Socket connection and authorization flow',
        'Subscription example for live symbols',
        'Reconnect handling and heartbeat logic',
        'Feed parsing structure for real-time events',
      ];
    }
    if (lowerTitle.contains('ohlc')) {
      return [
        'Historical OHLC endpoint usage',
        'Interval and symbol mapping examples',
        'Response parsing and normalization notes',
        'Reusable fetch utility structure',
      ];
    }
    return [
      'Core source files for the selected pack',
      'Configuration notes and setup structure',
      'Reusable logic for strategy or utility workflows',
      'Ready-to-download premium reference material',
    ];
  }
}

class _DetailBullet extends StatelessWidget {
  const _DetailBullet({
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Icon(
              Icons.circle,
              size: 6,
              color: Color(0xFF1ED5D0),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFD5E2E1),
                    height: 1.45,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResourceTemplate {
  const _ResourceTemplate({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.price,
    required this.format,
  });

  final String title;
  final String subtitle;
  final String badge;
  final String price;
  final String format;
}
