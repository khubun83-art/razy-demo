import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/raffle.dart';

/// Prizes people have claimed, for the admin to pay.
class ClaimsPage extends StatefulWidget {
  const ClaimsPage({super.key, required this.store});

  final RaffleStore store;

  @override
  State<ClaimsPage> createState() => _ClaimsPageState();
}

class _ClaimsPageState extends State<ClaimsPage> {
  late Future<List<PrizeCode>> _claims = widget.store.claims();

  Future<void> _paid(String code) async {
    try {
      await widget.store.markPaid(code);
    } catch (_) {
      // The reload shows it is still waiting.
    }
    if (mounted) setState(() => _claims = widget.store.claims());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('คำขอรับรางวัล')),
    body: SafeArea(
      child: FutureBuilder(
        future: _claims,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('โหลดไม่ได้ ตรวจกฎ Firestore'));
          }
          final claims = snapshot.data;
          if (claims == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (claims.isEmpty) {
            return const Center(child: Text('ยังไม่มีคนขอรับรางวัล'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final c in claims)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(c.prize.title),
                  subtitle: Text(
                    '${c.code}${c.phone.isEmpty ? '' : '  TrueMoney ${c.phone} (แตะเพื่อคัดลอก)'}',
                  ),
                  onTap: c.phone.isEmpty
                      ? null
                      : () => Clipboard.setData(ClipboardData(text: c.phone)),
                  trailing: c.paid
                      ? const Icon(Icons.check_circle_rounded)
                      : TextButton(
                          onPressed: () => _paid(c.code),
                          child: const Text('ส่งแล้ว'),
                        ),
                ),
            ],
          );
        },
      ),
    ),
  );
}
