import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:eshop/core/constant/colors.dart';
import 'package:eshop/core/router/app_router.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  static const _slides = <_OnboardingSlide>[
    _OnboardingSlide(
      eyebrow: 'NOOR AZAR INTERNATIONAL GATEWAY',
      title: 'A world of products,\none trusted gateway.',
      description:
          'Discover products and business opportunities from Afghanistan to international markets.',
      icon: Icons.public_rounded,
      accent: Color(0xFFE9D7B4),
      tags: ['Global discovery', 'Local businesses'],
    ),
    _OnboardingSlide(
      eyebrow: 'BUILT FOR BUSINESS',
      title: 'Meet suppliers.\nBuild connections.',
      description:
          'Explore verified business profiles, compare wholesale offers and connect directly with suppliers.',
      icon: Icons.handshake_rounded,
      accent: Color(0xFFE7C8CE),
      tags: ['Supplier discovery', 'Business profiles'],
    ),
    _OnboardingSlide(
      eyebrow: 'FROM DISCOVERY TO DEALS',
      title: 'Source smarter.\nGrow together.',
      description:
          'Find products for retail, wholesale and export, then send inquiries for the opportunities that fit your business.',
      icon: Icons.inventory_2_rounded,
      accent: Color(0xFFD8E3D9),
      tags: ['Wholesale sourcing', 'Trade opportunities'],
    ),
  ];

  final PageController _controller = PageController();
  int _index = 0;
  bool _checking = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _checkFirstLaunch();
  }

  Future<void> _checkFirstLaunch() async {
    final preferences = await SharedPreferences.getInstance();
    if (preferences.getBool('na_onboarding_complete') == true && mounted) {
      Navigator.of(context).pushReplacementNamed(AppRouter.signIn);
      return;
    }
    if (mounted) setState(() => _checking = false);
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('na_onboarding_complete', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRouter.signIn);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        backgroundColor: kLightBackgroundColor,
        body: Center(child: CircularProgressIndicator(color: kLightPrimaryColor)),
      );
    }

    final isLast = _index == _slides.length - 1;
    return Scaffold(
      backgroundColor: kLightBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(
                children: [
                  const Icon(Icons.storefront_rounded,
                      color: kLightPrimaryColor, size: 25),
                  const SizedBox(width: 9),
                  const Expanded(
                    child: Text(
                      'NOOR AZAR',
                      style: TextStyle(
                        color: kLightPrimaryColor,
                        fontSize: 13,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _finish,
                    child: const Text('Skip'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (value) => setState(() => _index = value),
                itemBuilder: (context, index) =>
                    _OnboardingPoster(slide: _slides[index]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _slides.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _index == index ? 26 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: _index == index
                              ? kLightPrimaryColor
                              : const Color(0xFFD8CCC7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saving
                          ? null
                          : () {
                              if (isLast) {
                                _finish();
                              } else {
                                _controller.nextPage(
                                  duration: const Duration(milliseconds: 320),
                                  curve: Curves.easeOutCubic,
                                );
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: kLightPrimaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 17),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Text(
                        isLast ? 'Get started' : 'Continue',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Discover products. Connect with trusted suppliers.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: Color(0xFF777078)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.icon,
    required this.accent,
    required this.tags,
  });

  final String eyebrow;
  final String title;
  final String description;
  final IconData icon;
  final Color accent;
  final List<String> tags;
}

class _OnboardingPoster extends StatelessWidget {
  const _OnboardingPoster({required this.slide});

  final _OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: double.infinity,
            height: 285,
            decoration: BoxDecoration(
              color: kLightPrimaryColor,
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F641D32),
                  blurRadius: 28,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: -48,
                  right: -28,
                  child: Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.06),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  bottom: -70,
                  left: -35,
                  child: Container(
                    width: 210,
                    height: 210,
                    decoration: BoxDecoration(
                      color: slide.accent.withOpacity(.12),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 126,
                      height: 126,
                      decoration: BoxDecoration(
                        color: slide.accent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(slide.icon,
                          size: 64, color: kLightPrimaryColor),
                    ),
                    const SizedBox(height: 25),
                    Text(
                      slide.eyebrow,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFE9D7B4),
                        fontSize: 9,
                        letterSpacing: 1.7,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'NOOR AZAR',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        letterSpacing: 3,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 34),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: kLightTextColor,
              fontSize: 30,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -.6,
            ),
          ),
          const SizedBox(height: 13),
          Text(
            slide.description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF706A70),
              fontSize: 14,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 19),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: slide.tags
                .map(
                  (tag) => Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: slide.accent.withOpacity(.42),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      tag,
                      style: const TextStyle(
                        color: kLightPrimaryColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
