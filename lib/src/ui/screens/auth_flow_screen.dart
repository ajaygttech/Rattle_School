import 'package:flutter/material.dart';

class AuthFlowScreen extends StatefulWidget {
  const AuthFlowScreen({super.key});

  @override
  State<AuthFlowScreen> createState() => _AuthFlowScreenState();
}

class _AuthFlowScreenState extends State<AuthFlowScreen> {
  static const List<String> _stepAssets = [
    'assets/images/auth/steps/step_0.png',
    'assets/images/auth/steps/step_1.png',
    'assets/images/auth/steps/step_2.png',
    'assets/images/auth/steps/step_3.png',
    'assets/images/auth/steps/step_4.png',
    'assets/images/auth/steps/step_5.png',
    'assets/images/auth/steps/step_6.png',
    'assets/images/auth/steps/step_7.png',
    'assets/images/auth/steps/step_8.png',
    'assets/images/auth/steps/step_9.png',
    'assets/images/auth/steps/step_10.png',
    'assets/images/auth/steps/step_11.png',
    'assets/images/auth/steps/step_12.png',
    'assets/images/auth/steps/step_13.png',
    'assets/images/auth/steps/step_14.png',
    'assets/images/auth/steps/step_15.png',
  ];

  final PageController _pageController = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registration Flow'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Text(
                    'Step ${_index + 1}/${_stepAssets.length}',
                    style: textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _index > 0 ? _goPrevious : null,
                    child: const Text('Prev'),
                  ),
                  FilledButton(
                    onPressed: _index < _stepAssets.length - 1 ? _goNext : null,
                    child: const Text('Next'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _stepAssets.length,
                onPageChanged: (value) => setState(() => _index = value),
                itemBuilder: (context, pageIndex) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            blurRadius: 22,
                            color: Color(0x1F000000),
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          _stepAssets[pageIndex],
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              height: 20,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
                itemBuilder: (context, dotIndex) {
                  final active = dotIndex == _index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: active ? 18 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: active ? const Color(0xFF6400CD) : Colors.black26,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemCount: _stepAssets.length,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _goNext() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  void _goPrevious() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }
}
