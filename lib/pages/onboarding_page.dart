import 'package:flutter/material.dart';

import '../state/progress.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';

class _Step {
  const _Step(this.icon, this.title, this.lines);

  final IconData icon;
  final String title;
  final List<String> lines;
}

const _steps = [
  _Step(Icons.menu_book_rounded, 'เรียนทีละนิด', [
    'บทเรียนสั้น ๆ อ่านทีละหน้า แล้วทำแบบฝึกหัด',
    'ตอบถูกได้ XP ตอบผิดเสียหัวใจ เรียนต่อเนื่องทุกวันเพื่อเพิ่มไฟ',
    'ลองเริ่มจากบทแรกของ Python หรือ JavaScript',
  ]),
  _Step(Icons.extension_rounded, 'ต่อบล็อก ได้โค้ด', [
    'แท็บ สร้างบอท: ลากบล็อกมาต่อกัน แล้วกดดูโค้ด Python หรือ JavaScript',
    'ด่านฝึกต่อบล็อกมีโจทย์ 8 ด่าน ตรวจคำตอบให้ทันที',
    'บันทึกโปรเจกต์ไว้กับบัญชีได้ (ไอคอนแผ่นดิสก์บนหน้าต่อบล็อก)',
  ]),
  _Step(Icons.smart_toy_rounded, 'เตรียมบอทบน Discord ก่อนรัน', [
    '1. เปิด discord.com/developers/applications แล้วสร้าง Application',
    '2. เมนู Bot → Reset Token → คัดลอก Token (อย่าส่งให้ใคร ใส่ในแอปเท่านั้น)',
    '3. ในหน้าเดียวกัน เปิด Message Content Intent แล้วกดบันทึก',
    '4. เมนู OAuth2 → URL Generator ติ๊ก bot แล้วใช้ลิงก์เชิญบอทเข้าเซิร์ฟเวอร์ของคุณ',
  ]),
  _Step(Icons.emoji_events_rounded, 'สะสมรางวัล', [
    'เรียนจบบทและทำด่านเพื่อเก็บ XP เลเวล และความสำเร็จ',
    'ดูอันดับของเพื่อน เลือกรูปโปรไฟล์ได้ (ปิดการแสดงชื่อในอันดับได้ที่โปรไฟล์)',
    'ให้คะแนนและส่งความเห็นถึงเรา ที่โปรไฟล์ได้ตลอดเวลา',
  ]),
];

/// A short tour of the app, with the Discord setup everyone needs.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    ProgressScope.read(context).setOnboarded();
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == _steps.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: _finish, child: const Text('ข้าม')),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  for (final step in _steps)
                    SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        children: [
                          const SizedBox(height: 24),
                          Icon(step.icon, size: 84, color: AppColors.purple),
                          const SizedBox(height: 20),
                          Text(
                            step.title,
                            style: const TextStyle(fontSize: 24),
                          ),
                          const SizedBox(height: 16),
                          for (final line in step.lines)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(line, textAlign: TextAlign.start),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _steps.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.all(4),
                    width: i == _page ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _page
                          ? AppColors.purple
                          : context.colors.surfaceHigh,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: PrimaryButton(
                label: last ? 'เริ่มเลย' : 'ถัดไป',
                onPressed: last
                    ? _finish
                    : () => _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
