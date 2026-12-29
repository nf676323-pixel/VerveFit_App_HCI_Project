import 'package:flutter/material.dart';
import '../main.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import 'auth_screen.dart';

/// Screen 1 — 3-Slide Visual Onboarding Carousel (HCI: User Control + Skip)
class OnboardingScreen extends StatefulWidget {
  final AppState appState;
  const OnboardingScreen({super.key, required this.appState});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _ctrl = PageController();
  int _page = 0;

  static const _slides = [
    {
      'badge': 'STEP 1 OF 3 • 24 CURATED PIECES',
      'title': 'Elevated style, tailored to your real proportions.',
      'desc': 'Explore 24 garments across Tops, Outerwear, Knitwear, Bottoms, Dresses & Activewear.',
      'img': 'assets/img/hero-banner.png',
    },
    {
      'badge': 'STEP 2 OF 3 • VIRTUAL FIT STUDIO',
      'title': 'Measure once, unlock instant fit confidence.',
      'desc': 'Adjust smooth sliders with a live proportional body silhouette. All data stays private on-device.',
      'img': 'assets/img/prod-wool-blazer.png',
    },
    {
      'badge': 'STEP 3 OF 3 • ZERO GUESSWORK',
      'title': 'Backed by free 30-day size exchanges.',
      'desc': 'Get size mismatch warnings before checkout and swap sizes in one tap from your Orders screen.',
      'img': 'assets/img/prod-cashmere-cardigan.png',
    },
  ];

  void _enterApp() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => MainNavigationShell(appState: widget.appState)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: VerveTheme.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.checkroom_rounded, color: Colors.white, size: 19),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'VerveFit',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.4),
                      ),
                    ],
                  ),
                  TextButton(onPressed: _enterApp, child: const Text('Skip')),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: PageView.builder(
                  controller: _ctrl,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemCount: _slides.length,
                  itemBuilder: (ctx, i) {
                    final s = _slides[i];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: VerveTheme.border),
                              color: VerveTheme.surfaceWarm,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(s['img']!, fit: BoxFit.cover),
                                Positioned(
                                  left: 14,
                                  right: 14,
                                  bottom: 14,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.95),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: VerveTheme.border),
                                    ),
                                    child: Text(
                                      s['badge']!,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.7,
                                        color: VerveTheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          s['title']!,
                          style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800, height: 1.15, letterSpacing: -0.4),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          s['desc']!,
                          style: const TextStyle(fontSize: 14, color: VerveTheme.inkSecondary, height: 1.45),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final active = i == _page;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 28 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? VerveTheme.primary : const Color(0xFFCDC7BC),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_page < 2) {
                      _ctrl.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
                    } else {
                      _enterApp();
                    }
                  },
                  child: Text(_page < 2 ? 'Continue →' : 'Start Shopping'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => AuthScreen(appState: widget.appState)),
                    );
                  },
                  child: const Text('Sign In / Create Account'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
