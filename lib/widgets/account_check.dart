import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/lang.dart';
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
      title: Text(tr(context, 'ตรวจสิทธิ์บัญชี', 'Account rights')),
      content: SelectableText(
        '${tr(context, 'อีเมล', 'Email')}: ${current.email ?? '-'}\n'
        '${tr(context, 'ยืนยันอีเมล', 'Email verified')}: ${current.emailVerified ? tr(context, 'แล้ว', 'yes') : tr(context, 'ยังไม่ยืนยัน', 'not verified')}\n'
        '${tr(context, 'สิทธิ์ผู้ดูแล', 'Admin')}: ${admin ? tr(context, 'ได้แล้ว ปิดแอปแล้วเปิดใหม่จะเห็นแท็บ', 'yes, reopen the app to see the tab') : tr(context, 'ยังไม่ได้', 'no')}'
        '${admin ? '' : '\n\n${tr(context, 'ผู้ดูแลต้องยืนยันอีเมล และมีกฎใน Firestore ที่อนุญาตอีเมลนี้', 'An admin needs a verified email that the Firestore rules allow')}'}',
      ),
      actions: [
        if (!current.emailVerified)
          TextButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final done = tr(
                context,
                'ส่งอีเมลยืนยันแล้ว',
                'Verification email sent',
              );
              final failed = tr(
                context,
                'ส่งไม่สำเร็จ ลองใหม่ภายหลัง',
                'Could not send, try later',
              );
              Navigator.of(context).pop();
              var sent = true;
              try {
                await current.sendEmailVerification();
              } catch (_) {
                sent = false;
              }
              messenger.showSnackBar(
                SnackBar(content: Text(sent ? done : failed)),
              );
            },
            child: Text(
              tr(context, 'ส่งอีเมลยืนยัน', 'Send verification email'),
            ),
          ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(tr(context, 'ปิด', 'Close')),
        ),
      ],
    ),
  );
}
