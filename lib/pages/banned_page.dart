import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../state/app_config.dart';
import '../state/progress.dart';
import '../widgets/primary_button.dart';

/// Nothing else can be used while the account is banned.
class BannedPage extends StatelessWidget {
  const BannedPage({super.key});

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.block_rounded, size: 56),
              const SizedBox(height: 16),
              const Text('บัญชีนี้ถูกระงับ', style: TextStyle(fontSize: 20)),
              const SizedBox(height: 8),
              Text(
                'ติดต่อผู้ดูแลได้ที่ ${appConfig.email}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'ออกจากระบบ',
                onPressed: () async {
                  final navigator = Navigator.of(context);
                  final progress = ProgressScope.read(context);
                  await FirebaseAuth.instance.signOut();
                  progress.signOut();
                  navigator.popUntil((route) => route.isFirst);
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
