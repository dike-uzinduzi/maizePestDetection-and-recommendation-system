import 'dart:ui';

import 'package:flutter/material.dart';

import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<_OnboardingItem> _items = const [
    _OnboardingItem(
      title: 'Offline Pest Detection',
      description:
          'Capture or upload maize images and detect pests directly on the device, even without internet access.',
      highlight: 'Detect pests anywhere, anytime.',
      imagePath: 'assets/images/onboarding_1.png',
      overlayStart: Color(0xCC163D24),
      overlayEnd: Color(0xCC79B84B),
    ),
    _OnboardingItem(
      title: 'Instant Recommendations',
      description:
          'Get pest-specific treatment advice, preventive actions, and risk guidance immediately after detection.',
      highlight: 'Receive immediate pest management advice.',
      imagePath: 'assets/images/onboarding_2.png',
      overlayStart: Color(0xCC1F4D2E),
      overlayEnd: Color(0xCC8BC34A),
    ),
    _OnboardingItem(
      title: 'History and Farm Tracking',
      description:
          'Store detections by farmer and farm, review previous scans, and monitor pest incidents over time.',
      highlight: 'Track detections by farm and farmer.',
      imagePath: 'assets/images/onboarding_3.png',
      overlayStart: Color(0xCC245534),
      overlayEnd: Color(0xCC93C95A),
    ),
    _OnboardingItem(
      title: 'Dataset Growth for Retraining',
      description:
          'Save scans to a dataset, relabel wrong predictions, and build better training data for future model improvement.',
      highlight: 'Turn field data into better future models.',
      imagePath: 'assets/images/onboarding_4.png',
      overlayStart: Color(0xCC2F5D1D),
      overlayEnd: Color(0xCCA4D66A),
    ),
  ];

  void _goNext() {
    if (_currentIndex < _items.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  Widget _buildDot(int index) {
    final selected = index == _currentIndex;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: selected ? 28 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: selected ? Colors.white : Colors.white.withOpacity(0.45),
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }

  Widget _buildGlassBox({
    required Widget child,
    double radius = 24,
    EdgeInsets padding = const EdgeInsets.all(16),
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: Colors.white.withOpacity(0.18),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildSlide(_OnboardingItem slide) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmall = constraints.maxHeight < 700;
        final titleSize = isSmall ? 28.0 : 38.0;
        final bodySize = isSmall ? 15.0 : 17.0;
        final badgeFont = isSmall ? 15.0 : 16.0;

        return Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(slide.imagePath, fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    slide.overlayStart,
                    slide.overlayStart.withOpacity(0.72),
                    slide.overlayEnd,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 150),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 40,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildGlassBox(
                        radius: 22,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                'assets/images/logo.png',
                                width: 34,
                                height: 34,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'MaizeGuard AI',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: isSmall ? 140 : 210),
                      _buildGlassBox(
                        radius: 30,
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              slide.title,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: titleSize,
                                fontWeight: FontWeight.w800,
                                height: 1.06,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              slide.description,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.96),
                                fontSize: bodySize,
                                height: 1.55,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.10),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                slide.highlight,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: badgeFont,
                                  fontWeight: FontWeight.w600,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBottomControls() {
    final item = _items[_currentIndex];
    final isLast = _currentIndex == _items.length - 1;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        child: _buildGlassBox(
          radius: 30,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_items.length, _buildDot),
              ),
              const SizedBox(height: 18),
              if (!isLast)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _goToLogin,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withOpacity(0.85),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: const Text(
                          'Skip',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _goNext,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: item.overlayStart,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: const Text(
                          'Next',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _goToLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: item.overlayStart,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: const Text(
                      'Get Started',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _items.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) => _buildSlide(_items[index]),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildBottomControls(),
          ),
        ],
      ),
    );
  }
}

class _OnboardingItem {
  final String title;
  final String description;
  final String highlight;
  final String imagePath;
  final Color overlayStart;
  final Color overlayEnd;

  const _OnboardingItem({
    required this.title,
    required this.description,
    required this.highlight,
    required this.imagePath,
    required this.overlayStart,
    required this.overlayEnd,
  });
}