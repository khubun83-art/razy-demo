import 'package:flutter/material.dart';

import '../data/blocks.dart';
import '../data/challenges.dart';
import '../state/progress.dart';
import '../theme.dart';
import '../widgets/smooth_page_route.dart';
import 'builder_page.dart';

/// The stages, opened one after another.
class ChallengesPage extends StatelessWidget {
  const ChallengesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('ด่านฝึกต่อบล็อก')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'ทำได้ ${progress.challengesDone} จาก ${challenges.length} ด่าน '
            'ด่านละ ${LearnerProgress.challengeXp} XP',
            style: TextStyle(color: context.colors.muted),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < challenges.length; i++)
            _tile(context, progress, i),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, LearnerProgress progress, int i) {
    final c = challenges[i];
    final done = progress.isChallengeDone(c.id);
    final open = i == 0 || progress.isChallengeDone(challenges[i - 1].id);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: cardDecoration(context),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          leading: Icon(
            done
                ? Icons.check_circle_rounded
                : open
                ? Icons.play_circle_rounded
                : Icons.lock_rounded,
            color: done
                ? AppColors.green
                : open
                ? AppColors.accent
                : context.colors.muted,
          ),
          title: Text(c.title),
          subtitle: Text(c.goal, maxLines: 2, overflow: TextOverflow.ellipsis),
          onTap: () {
            if (!open) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(content: Text('ผ่านด่านก่อนหน้านี้ก่อน')),
                );
              return;
            }
            Navigator.of(context)
                .push(SmoothPageRoute(ChallengePage(challenge: c)));
          },
        ),
      ),
    );
  }
}

/// One stage: the goal on top, the block builder below, and a check button.
class ChallengePage extends StatefulWidget {
  ChallengePage({
    super.key,
    required this.challenge,
    List<TriggerBlock>? blocks,
  }) : blocks = blocks ?? challenge.start();

  final Challenge challenge;

  /// The learner's blocks. The builder edits this same list.
  final List<TriggerBlock> blocks;

  @override
  State<ChallengePage> createState() => _ChallengePageState();
}

class _ChallengePageState extends State<ChallengePage> {
  String? _hint;

  Future<void> _check() async {
    final problem = widget.challenge.check(widget.blocks);
    if (problem != null) {
      setState(() => _hint = problem);
      return;
    }
    setState(() => _hint = null);
    final earned = ProgressScope.read(context)
        .completeChallenge(widget.challenge.id);
    final code = generatePython(widget.blocks);
    final navigator = Navigator.of(context);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(earned > 0 ? 'ผ่านแล้ว! +$earned XP' : 'ผ่านแล้ว!'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('บล็อกของคุณกลายเป็นโค้ด Python แบบนี้'),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SelectableText(
                  code,
                  style: const TextStyle(
                    fontFamily: codeFont,
                    fontFamilyFallback: codeFontFallback,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('กลับไปเลือกด่าน'),
          ),
        ],
      ),
    );
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.challenge.title)),
    body: SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            padding: const EdgeInsets.all(12),
            decoration: cardDecoration(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.challenge.goal),
                const SizedBox(height: 4),
                Text(
                  'คำใบ้: ${widget.challenge.tip}',
                  style: TextStyle(color: context.colors.muted, fontSize: 12),
                ),
                if (_hint != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'ยังไม่ถูก: $_hint',
                    style: const TextStyle(color: AppColors.pink),
                  ),
                ],
                const SizedBox(height: 8),
                FilledButton(onPressed: _check, child: const Text('ตรวจคำตอบ')),
              ],
            ),
          ),
          Expanded(child: BuilderPage(blocks: widget.blocks)),
        ],
      ),
    ),
  );
}
