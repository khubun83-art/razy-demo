import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../state/firestore_progress_store.dart';
import '../state/progress.dart';
import '../widgets/smooth_page_route.dart';
import 'app_shell.dart';
import 'onboarding_page.dart';
import 'placement_page.dart';

class AppLoadingPage extends StatefulWidget {
  const AppLoadingPage({super.key, this.load});

  /// Replaced in tests. Returns false if the progress could not be loaded.
  final Future<bool> Function()? load;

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
    _open();
  }

  /// Loads the signed-in learner's progress. Returns false if that failed.
  Future<bool> _loadProgress() async {
    if (Firebase.apps.isEmpty) return true;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return true;
    final progress = ProgressScope.read(context);
    // Right after the phone starts the network can be slow, so try twice
    // before bothering the learner.
    for (var attempt = 1; attempt <= 2; attempt++) {
      try {
        await progress
            .useStore(FirestoreProgressStore(user.uid))
            .timeout(const Duration(seconds: 15));
        return true;
      } catch (error) {
        debugPrint('Could not load progress (try $attempt): $error');
      }
    }
    return false;
  }

  bool _failed = false;

  Future<void> _open() async {
    if (_failed) setState(() => _failed = false);
    final pause = Future<void>.delayed(const Duration(milliseconds: 1200));
    final loaded = await (widget.load ?? _loadProgress)();
    await pause;
    if (!mounted) return;
    // Going on now would look like a brand new account, so ask first.
    if (!loaded) {
      setState(() => _failed = true);
      return;
    }
    _enter();
  }

  /// Goes on to the level check, the tour or the app.
  void _enter() {
    final navigator = Navigator.of(context);
    // Drop the welcome and login pages, so tabs have no back arrow.
    void openApp() => navigator.pushAndRemoveUntil(
      SmoothPageRoute(const AppShell()),
      (route) => false,
    );
    final progress = ProgressScope.read(context);
    // The first-run tour comes once, after the level check.
    void guideThenApp() {
      if (progress.onboarded) {
        openApp();
      } else {
        navigator.pushAndRemoveUntil(
          SmoothPageRoute(OnboardingPage(onDone: openApp)),
          (route) => false,
        );
      }
    }

    if (progress.placed) {
      guideThenApp();
    } else {
      navigator.pushAndRemoveUntil(
        SmoothPageRoute(PlacementPage(onDone: guideThenApp)),
        (route) => false,
      );
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _failed ? _retry() : _skeleton();

  Widget _retry() => Scaffold(
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 56),
              const SizedBox(height: 16),
              const Text(
                'โหลดความคืบหน้าไม่ได้',
                style: TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 8),
              const Text(
                'ตรวจอินเทอร์เน็ตแล้วลองใหม่ ข้อมูลที่เคยบันทึกไว้ยังอยู่',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),
              FilledButton(onPressed: _open, child: const Text('ลองใหม่')),
              TextButton(
                onPressed: _enter,
                child: const Text('เข้าใช้โดยไม่บันทึก'),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _skeleton() => Scaffold(
    body: SafeArea(
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) =>
            Opacity(opacity: _pulse.value, child: child),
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
      color: const Color(0xFF25284A),
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}
