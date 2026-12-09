import 'package:flutter/material.dart';

import '../data/admin_stats.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';

/// Asks how satisfied the learner is: stars and an optional comment.
class SurveyPage extends StatefulWidget {
  const SurveyPage({super.key, required this.submit});

  final Future<void> Function(int rating, String kind, String comment) submit;

  @override
  State<SurveyPage> createState() => _SurveyPageState();
}

class _SurveyPageState extends State<SurveyPage> {
  final _comment = TextEditingController();
  int _rating = 0;
  String _kind = 'suggestion';
  bool _sent = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_rating == 0) {
      setState(() => _error = 'เลือกดาวก่อนส่ง');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.submit(_rating, _kind, _comment.text.trim());
      if (mounted) setState(() => _sent = true);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'ส่งไม่สำเร็จ ตรวจอินเทอร์เน็ตแล้วลองใหม่');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ความพึงพอใจ')),
    body: SafeArea(
      child: _sent
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.favorite_rounded,
                    color: AppColors.pink,
                    size: 56,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'ขอบคุณสำหรับความเห็น',
                    style: TextStyle(fontSize: 18),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: const Text('กลับ'),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'คุณพอใจกับ razybot แค่ไหน',
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 1; i <= 5; i++)
                      IconButton(
                        tooltip: '$i ดาว',
                        iconSize: 40,
                        onPressed: () => setState(() => _rating = i),
                        icon: Icon(
                          i <= _rating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: AppColors.yellow,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('เรื่องที่อยากบอก'),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final entry in feedbackKinds.entries)
                      ChoiceChip(
                        label: Text(entry.value),
                        selected: _kind == entry.key,
                        onSelected: (_) => setState(() => _kind = entry.key),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _comment,
                  maxLines: 4,
                  maxLength: 300,
                  decoration: const InputDecoration(
                    hintText: 'เล่ารายละเอียด เช่น เจอบั๊กที่หน้าไหน หรืออยากได้อะไรเพิ่ม (ไม่บังคับ)',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: AppColors.pink),
                    ),
                  ),
                PrimaryButton(
                  label: 'ส่งความเห็น',
                  onPressed: _busy ? null : _send,
                ),
                const SizedBox(height: 8),
                Text(
                  'ส่งได้อีกครั้ง คำตอบใหม่จะแทนที่ของเดิม ผู้ดูแลเห็นเฉพาะดาวและข้อความ ไม่เห็นชื่อ',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.colors.muted, fontSize: 12),
                ),
              ],
            ),
    ),
  );
}
