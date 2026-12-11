import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../state/bans.dart';

/// Switch an account off or back on.
class BanPage extends StatefulWidget {
  const BanPage({super.key});

  @override
  State<BanPage> createState() => _BanPageState();
}

class _BanPageState extends State<BanPage> {
  late var _accounts = accounts();

  Future<void> _set(String uid, String name, bool banned) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await setBanned(uid, banned, name: name);
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('ทำไม่สำเร็จ')));
    }
    if (mounted) setState(() => _accounts = accounts());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('แบนผู้ใช้')),
    body: SafeArea(
      child: FutureBuilder(
        future: _accounts,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('โหลดไม่ได้ ตรวจกฎ Firestore'));
          }
          final list = snapshot.data;
          if (list == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final me = FirebaseAuth.instance.currentUser?.uid;
          return ListView(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('แสดงบัญชีที่อยู่ในอันดับ เปิดสวิตช์เพื่อแบน'),
              ),
              for (final a in list)
                if (a.uid != me)
                  SwitchListTile(
                    title: Text(a.name.isEmpty ? a.uid : a.name),
                    subtitle: a.banned ? const Text('ถูกแบน') : null,
                    value: a.banned,
                    onChanged: (v) => _set(a.uid, a.name, v),
                  ),
            ],
          );
        },
      ),
    ),
  );
}
