import 'package:flutter/material.dart';

import '../widgets/smooth_page_route.dart';
import 'app_shell.dart';

class AppLoadingPage extends StatefulWidget {
  const AppLoadingPage({super.key});

  @override
  State<AppLoadingPage> createState() => _AppLoadingPageState();
}

class _AppLoadingPageState extends State<AppLoadingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
    lowerBound: 0.38,
    upperBound: 0.9,
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        SmoothPageRoute(const AppShell()),
      );
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, child) => Opacity(
              opacity: _pulse.value,
              child: child,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              children: const [
                Row(
                  children: [
                    _SkeletonBlock(width: 48, height: 48, radius: 24),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SkeletonBlock(width: 150, height: 16, radius: 8),
                          SizedBox(height: 8),
                          _SkeletonBlock(width: 205, height: 11, radius: 6),
                        ],
                      ),
                    ),
                    _SkeletonBlock(width: 28, height: 28, radius: 14),
                  ],
                ),
                SizedBox(height: 22),
                _SkeletonBlock(width: double.infinity, height: 92, radius: 18),
                SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _SkeletonBlock(
                        width: double.infinity,
                        height: 70,
                        radius: 16,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _SkeletonBlock(
                        width: double.infinity,
                        height: 70,
                        radius: 16,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 30),
                _SkeletonBlock(width: 160, height: 20, radius: 8),
                SizedBox(height: 16),
                _SkeletonBlock(width: double.infinity, height: 112, radius: 18),
                SizedBox(height: 12),
                _SkeletonBlock(width: double.infinity, height: 112, radius: 18),
              ],
            ),
          ),
        ),
      );
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.width,
    required this.height,
    required this.radius,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFF35445C),
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}
