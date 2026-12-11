import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../data/lang.dart';
import '../state/app_config.dart';
import '../state/bans.dart';
import 'banned_page.dart';
import '../state/progress.dart';
import '../state/reminders.dart';
import '../state/stats.dart';
import '../widgets/app_bottom_navigation.dart';
import 'create_page.dart';
import 'discord_admin_page.dart';
import 'home_page.dart';
import 'lessons_page.dart';
import 'profile_page.dart';
import 'rewards_page.dart';
import 'terms_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.adminCheck});

  /// Replaceable in tests; by default asks the database rules.
  final Future<bool> Function()? adminCheck;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  bool _admin = false;

  Future<void> _checkAdmin() async {
    var admin = false;
    final check = widget.adminCheck;
    if (check != null) {
      admin = await check();
    } else if (Firebase.apps.isNotEmpty) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        try {
          // A just-verified email only counts with a fresh token.
          await user.reload();
          await FirebaseAuth.instance.currentUser?.getIdToken(true);
        } catch (_) {
          // Offline: keep the token we have.
        }
        admin = await isAdmin(user.uid);
      }
    }
    if (mounted && admin) setState(() => _admin = true);
  }

  /// Fades a tab in when it is chosen.
  late final _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: 1,
  );
  ReminderSync? _reminderSync;

  @override
  void initState() {
    super.initState();
    // Keeps the daily reminder matching the learner's settings.
    _reminderSync = ReminderSync(ProgressScope.read(context), reminders)
      ..start();
    _checkAdmin();
    if (Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _welcome());
    }
  }

  /// First time in: accept the terms, then get the starting bonus.
  Future<void> _welcome() async {
    if (!mounted) return;
    final progress = ProgressScope.read(context);
    if (!progress.acceptedTerms) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => TermsPage(onAccept: progress.acceptTerms),
        ),
      );
    }
    await loadAppConfig();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && await isBanned(user.uid)) {
      if (!mounted) return;
      await Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const BannedPage()));
      return;
    }
    if (mounted) progress.claimWelcome(appConfig.welcomeBonus);
  }

  @override
  void dispose() {
    _reminderSync?.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const HomePage(),
      const LessonsPage(),
      const CreatePage(),
      const RewardsPage(),
      const ProfilePage(),
      if (_admin) const DiscordAdminPage(),
    ];

    return Scaffold(
      appBar: _selectedIndex == 0
          ? null
          : AppBar(
              title: Text(
                [
                  tr(context, 'หน้าหลัก', 'Home'),
                  tr(context, 'บทเรียน', 'Lessons'),
                  tr(context, 'สร้างบอท', 'Create a bot'),
                  tr(context, 'รางวัล', 'Rewards'),
                  tr(context, 'โปรไฟล์', 'Profile'),
                  tr(context, 'แอดมิน', 'Admin'),
                ][_selectedIndex],
              ),
            ),
      body: SafeArea(
        // Home has no AppBar, so keep content below the status bar there.
        // Other tabs use an AppBar that already handles the top system inset.
        top: _selectedIndex == 0,
        child: FadeTransition(
          opacity: CurvedAnimation(parent: _fade, curve: Curves.easeOut),
          child: IndexedStack(index: _selectedIndex, children: pages),
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: _selectedIndex,
        admin: _admin,
        onSelected: (index) {
          if (index == _selectedIndex) return;
          setState(() => _selectedIndex = index);
          _fade.forward(from: 0);
        },
      ),
    );
  }
}
