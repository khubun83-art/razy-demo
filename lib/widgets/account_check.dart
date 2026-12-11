import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../state/stats.dart';

/// Says why an account does or does not have admin rights.
Future<void> showAccountCheck(BuildContext context, User user) async {
  var current = user;
  var admin = false;
  try {
    await user.reload();
    current = FirebaseAuth.instance.currentUser ?? user;
    // A fresh sign-in token, so a just-verified email counts.
    await current.getIdToken(true);
    admin = await isAdmin(current.uid);
  } catch (_) {
    // Offline: shown as not an admin.
  }
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('ตรวจสิทธิ์บัญชี'),
      content: SelectableText(
        'อีเมล: ${current.email ?? '-'}\n'
        'ยืนยันอีเมล: ${current.emailVerified ? 'แล้ว' : 'ยังไม่ยืนยัน'}\n'
        'สิทธิ์ผู้ดูแล: ${admin ? 'ได้แล้ว ปิดแอปแล้วเปิดใหม่จะเห็นแท็บ' : 'ยังไม่ได้'}'
        '${admin ? '' : '\n\nผู้ดูแลต้องยืนยันอีเมล และมีกฎใน Firestore ที่อนุญาตอีเมลนี้'}',
      ),
      actions: [
        if (!current.emailVerified)
          TextButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              Navigator.of(context).pop();
              var sent = true;
              try {
                await current.sendEmailVerification();
              } catch (_) {
                sent = false;
              }
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    sent ? 'ส่งอีเมลยืนยันแล้ว' : 'ส่งไม่สำเร็จ ลองใหม่ภายหลัง',
                  ),
                ),
              );
            },
            child: const Text('ส่งอีเมลยืนยัน'),
          ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('ปิด'),
        ),
      ],
    ),
  );
}
