import 'dart:convert';

import 'package:flutter/material.dart';

import '../state/community.dart';
import '../state/donations.dart';

/// Admins see who sent coffee money, with each slip.
class DonationsPage extends StatefulWidget {
  const DonationsPage({super.key});

  @override
  State<DonationsPage> createState() => _DonationsPageState();
}

class _DonationsPageState extends State<DonationsPage> {
  late final _all = Donations().all();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('โดเนท')),
    body: SafeArea(
      child: FutureBuilder(
        future: _all,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('โหลดไม่ได้ ตรวจกฎ Firestore'));
          }
          final all = snapshot.data;
          if (all == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (all.isEmpty) return const Center(child: Text('ยังไม่มีสลิป'));
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final d in all)
                ExpansionTile(
                  title: Text(d.name),
                  subtitle: Text(
                    '${payMethods[d.method] ?? d.method}  ${d.at.split('.').first.replaceFirst('T', ' ')}',
                  ),
                  children: [Image.memory(base64Decode(d.slip), height: 320)],
                ),
            ],
          );
        },
      ),
    ),
  );
}
