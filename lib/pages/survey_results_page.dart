import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/survey.dart';
import '../state/satisfaction.dart';
import '../widgets/primary_button.dart';

/// The admin's averages, ready for a report, and the questions to ask.
class SurveyResultsPage extends StatefulWidget {
  const SurveyResultsPage({super.key});

  @override
  State<SurveyResultsPage> createState() => _SurveyResultsPageState();
}

class _SurveyResultsPageState extends State<SurveyResultsPage> {
  List<String> _questions = const [];
  List<List<int>> _scores = const [];
  List<String> _comments = const [];
  String _edited = '';
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final questions = await loadQuestions();
    var failed = false;
    var scores = <List<int>>[];
    var comments = <String>[];
    try {
      final answers = await loadAnswers();
      scores = answers.scores;
      comments = answers.comments;
    } catch (_) {
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _questions = questions;
      _edited = questions.join('\n');
      _scores = scores;
      _comments = comments;
      _failed = failed;
      _loading = false;
    });
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _save() async {
    final questions = [
      for (final line in _edited.split('\n'))
        if (line.trim().isNotEmpty) line.trim(),
    ];
    if (questions.isEmpty || questions.length > 10) {
      return _say('ใส่ 1 ถึง 10 ข้อ ข้อละบรรทัด');
    }
    try {
      await saveQuestions(questions);
      await _load();
      if (mounted) _say('บันทึกคำถามแล้ว');
    } catch (_) {
      if (mounted) _say('บันทึกไม่สำเร็จ');
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = summarise(_questions, _scores);
    return Scaffold(
      appBar: AppBar(title: const Text('ผลความพึงพอใจ')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_failed) const Text('โหลดคำตอบไม่ได้ ตรวจกฎ Firestore'),
                  Text(
                    'ผู้ตอบ ${result.people} คน',
                    style: const TextStyle(fontSize: 18),
                  ),
                  for (final r in result.rows)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(r.question),
                      subtitle: result.people == 0
                          ? null
                          : Text(
                              'ค่าเฉลี่ย ${r.mean.toStringAsFixed(2)}  '
                              'S.D. ${r.sd.toStringAsFixed(2)}  ${r.level}',
                            ),
                    ),
                  PrimaryButton(
                    label: 'คัดลอกตาราง',
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: surveyTable(_questions, _scores)),
                      );
                      if (mounted) _say('คัดลอกแล้ว วางใน Excel หรือ Word ได้');
                    },
                  ),
                  if (_comments.isNotEmpty) const Divider(height: 32),
                  for (final c in _comments) Text('• $c'),
                  const Divider(height: 32),
                  TextFormField(
                    initialValue: _edited,
                    onChanged: (v) => _edited = v,
                    maxLines: null,
                    decoration: const InputDecoration(
                      labelText: 'คำถาม ข้อละบรรทัด',
                      helperText: 'เปลี่ยนจำนวนข้อ คำตอบเดิมจะไม่ถูกนับ',
                    ),
                  ),
                  OutlinedButton(
                    onPressed: _save,
                    child: const Text('บันทึกคำถาม'),
                  ),
                ],
              ),
      ),
    );
  }
}
