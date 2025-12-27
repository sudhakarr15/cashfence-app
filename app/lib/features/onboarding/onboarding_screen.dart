import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../app/home_shell.dart';
import '../../main.dart'; // AppState
import 'onboarding_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final pages = const [
    OnboardingPage(
      icon: Icons.subscriptions_outlined,
      title: 'Track subscriptions easily',
      description:
          'CashFence helps you track subscriptions, bills, and recurring expenses in one place.',
    ),
    OnboardingPage(
      icon: Icons.notifications_active_outlined,
      title: 'Never miss a renewal',
      description:
          'Get reminders before renewals so you stay in control of your money.',
    ),
    OnboardingPage(
      icon: Icons.lock_outline,
      title: 'Privacy first',
      description:
          'Your data stays on your device. No SMS or permissions are required to get started.',
    ),
  ];

  /// ✅ Mark onboarding as completed (Hive-based)
  Future<void> _finishOnboarding() async {
    final box = Hive.box<AppState>('app_state');

    await box.put(
      'state',
      AppState(hasCompletedOnboarding: true),
    );

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeShell()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                children: pages,
              ),
            ),

            /// PAGE INDICATOR
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                pages.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 12 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            /// BUTTON
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _currentPage == pages.length - 1
                      ? _finishOnboarding
                      : () {
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                  child: Text(
                    _currentPage == pages.length - 1
                        ? 'Get Started'
                        : 'Next',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
