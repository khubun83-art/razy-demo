import 'package:flutter/material.dart';

import '../data/lang.dart';
import '../state/satisfaction.dart';
import '../widgets/primary_button.dart';

/// Rate each statement from 1 to 5.
class SatisfactionPage extends StatefulWidget {
  const SatisfactionPage({super.key, required this.uid});

  final String uid;

  @override
  State<SatisfactionPage> createState() => _SatisfactionPageState();
}

class _SatisfactionPageState extends State<SatisfactionPage> {
  List<String>? _questions;
  final _scores = <int, int>{};
  String _comment = '';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    loadQuestions().then((q) {
      if (mounted) setState(() => _questions = q);
    });
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _send(int count) async {
    if (_scores.length < count) return _say('ให้คะแนนให้ครบทุกข้อ');
    setState(() => _busy = true);
    try {
      await sendAnswers(widget.uid, [
        for (var i = 0; i < count; i++) _scores[i]!,
      ], _comment.trim());
      if (!mounted) return;
      _say('ขอบคุณสำหรับคำตอบ');
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      _say('ส่งไม่สำเร็จ ลองใหม่');
    }
  }

  @override
  Widget build(BuildContext context) {
    final questions = _questions;
    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'แบบประเมินความพึงพอใจ', 'Satisfaction form')),
      ),
      body: SafeArea(
        child: questions == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    tr(
                      context,
                      '5 = มากที่สุด, 1 = น้อยที่สุด ผลใช้ในโครงงานโดยไม่ระบุชื่อ',
                      '5 is best, 1 is worst. Used anonymously in a school project.',
                    ),
                  ),
                  for (final (i, q) in questions.indexed) ...[
                    const SizedBox(height: 18),
                    Text('${i + 1}. $q'),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (var v = 1; v <= 5; v++)
                          ChoiceChip(
                            label: Text('$v'),
                            selected: _scores[i] == v,
                            onSelected: (_) => setState(() => _scores[i] = v),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 18),
                  TextField(
                    maxLength: 300,
                    onChanged: (v) => _comment = v,
                    decoration: InputDecoration(
                      labelText: tr(context, 'ข้อเสนอแนะ', 'Comments'),
                    ),
                  ),
                  PrimaryButton(
                    label: tr(context, 'ส่งคำตอบ', 'Send'),
                    onPressed: _busy ? null : () => _send(questions.length),
                  ),
                ],
              ),
      ),
    );
  }
}
