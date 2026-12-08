import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../data/courses.dart';
import '../main.dart';
import '../state/progress.dart';
import '../widgets/smooth_page_route.dart';
import 'placement_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _signOut(BuildContext context) async {
    final progress = ProgressScope.of(context);
    final navigator = Navigator.of(context);
    if (Firebase.apps.isNotEmpty) await FirebaseAuth.instance.signOut();
    progress.signOut();
    navigator.pushAndRemoveUntil(
      // Firebase start-up has long finished by the time anyone signs out.
      SmoothPageRoute(WelcomePage(firebaseReady: Future<void>.value())),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final email = Firebase.apps.isNotEmpty
        ? FirebaseAuth.instance.currentUser?.email
        : null;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const CircleAvatar(
          radius: 42,
          backgroundColor: Color(0xFF8D36F2),
          child: Icon(Icons.person_rounded, size: 48, color: Colors.white),
        ),
        const SizedBox(height: 10),
        Text(
          email ?? 'ผู้เรียนทดสอบ',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18),
        ),
        const SizedBox(height: 20),
        Card(
          child: Column(
            children: [
              _row('เลเวล', '${progress.level}'),
              _row('XP รวม', '${progress.xp}'),
              _row('เรียนต่อเนื่อง', '${progress.streak} วัน'),
              _row('บทเรียนที่จบ', '${progress.totalCompleted}'),
              for (final course in courses)
                _row(
                  course.name,
                  '${progress.completedCount(course.id)} / ${course.lessons.length} บท',
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          email != null
              ? 'บันทึกความคืบหน้าไว้กับบัญชีของคุณ'
              : 'โหมดเดโม: ความคืบหน้าจะหายเมื่อปิดแอปหรือออกจากระบบ',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () {
            final navigator = Navigator.of(context);
            navigator.push(
              SmoothPageRoute(PlacementPage(onDone: navigator.pop)),
            );
          },
          icon: const Icon(Icons.straighten_rounded),
          label: const Text('วัดระดับใหม่'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _signOut(context),
          icon: const Icon(Icons.logout_rounded),
          label: const Text('ออกจากระบบ'),
        ),
      ],
    );
  }

  Widget _row(String label, String value) => ListTile(
    dense: true,
    title: Text(label),
    trailing: Text(value, style: const TextStyle(fontSize: 14)),
  );
}
