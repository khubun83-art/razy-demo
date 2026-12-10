import 'package:flutter/material.dart';

import '../data/avatars.dart';
import '../state/progress.dart';
import '../theme.dart';

/// One learner's public line in the ranking. No email is stored.
class Rank {
  const Rank(this.id, this.name, this.xp, [this.avatar]);

  final String id;
  final String name;
  final int xp;
  final String? avatar;
}

/// Learners ordered by XP.
class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key, required this.load, required this.myId});

  /// Returns the top learners, highest XP first.
  final Future<List<Rank>> Function() load;
  final String myId;

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  late Future<List<Rank>> _ranks = widget.load();

  static const _medals = [
    AppColors.yellow,
    Color(0xFF9CA3AF),
    Color(0xFFB45309),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('อันดับผู้เรียน')),
    body: FutureBuilder<List<Rank>>(
      future: _ranks,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('โหลดอันดับไม่ได้ ตรวจอินเทอร์เน็ตแล้วลองใหม่'),
                TextButton(
                  onPressed: () => setState(() {
                    _ranks = widget.load();
                  }),
                  child: const Text('ลองใหม่'),
                ),
              ],
            ),
          );
        }
        final ranks = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (var i = 0; i < ranks.length; i++) _row(i, ranks[i]),
            if (ranks.every((r) => r.id != widget.myId))
              const Text(
                'คุณยังไม่ติด 50 อันดับแรก',
                textAlign: TextAlign.center,
              ),
          ],
        );
      },
    ),
  );

  Widget _row(int index, Rank rank) {
    final me = rank.id == widget.myId;
    final name = rank.name.isEmpty ? 'ผู้เรียน' : rank.name;
    final level = 'เลเวล ${rank.xp ~/ LearnerProgress.xpPerLevel + 1}';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: cardDecoration(context, border: me ? AppColors.accent : null),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          leading: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 30,
                child: index < _medals.length
                    ? Icon(Icons.emoji_events_rounded, color: _medals[index])
                    : Text('${index + 1}', textAlign: TextAlign.center),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                child: Text(
                  avatarEmoji(rank.avatar) ??
                      name.characters.first.toUpperCase(),
                ),
              ),
            ],
          ),
          title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(me ? '$level • คุณ' : level),
          trailing: Text('${rank.xp} XP'),
        ),
      ),
    );
  }
}
