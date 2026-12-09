import 'package:flutter/material.dart';

import '../data/courses.dart';
import '../state/progress.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';

/// A self-assessed level. [lessonsToCheck] lessons are tested before they are
/// skipped.
class _Level {
  const _Level(this.title, this.subtitle, this.icon, this.lessonsToCheck);

  final String title;
  final String subtitle;
  final IconData icon;
  final int Function(Course course) lessonsToCheck;
}

final _levels = <_Level>[
  _Level('เพิ่งเริ่มต้น', 'ไม่เคยเขียนโค้ดมาก่อน', Icons.egg_rounded, (_) => 0),
  _Level(
    'รู้พื้นฐานภาษา',
    'เขียนตัวแปร if และฟังก์ชันได้',
    Icons.eco_rounded,
    (_) => 2,
  ),
  _Level(
    'เคยทำบอทแล้ว',
    'รู้จัก Token, event และคำสั่ง',
    Icons.rocket_launch_rounded,
    (c) => c.id == pythonCourse.id ? 5 : 3,
  ),
];

/// Asks what the learner already knows, then picks where to start.
class PlacementPage extends StatefulWidget {
  const PlacementPage({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<PlacementPage> createState() => _PlacementPageState();
}

class _PlacementPageState extends State<PlacementPage> {
  Course? _course;

  /// One question per lesson that may be skipped. Null until a level is picked.
  List<Exercise>? _questions;
  int _index = 0;
  int? _selected;

  void _finish(int startAt) {
    final progress = ProgressScope.read(context);
    progress.place(_course!.id, startAt);
    widget.onDone();
  }

  void _pickLevel(_Level level) {
    final count = level.lessonsToCheck(_course!);
    if (count == 0) return _finish(0);
    setState(() {
      _questions = [
        for (final lesson in _course!.lessons.take(count))
          lesson.exercises.firstWhere((e) => e is! ArrangeExercise),
      ];
    });
  }

  /// Stops at the first wrong or unknown answer and starts from that lesson.
  void _answer() {
    final right = switch (_questions![_index]) {
      ChoiceExercise e => _selected == e.answer,
      FillExercise e => e.options[_selected!] == e.answer,
      ArrangeExercise() => false,
    };
    if (!right) return _finish(_index);
    if (_index + 1 == _questions!.length) return _finish(_index + 1);
    setState(() {
      _index++;
      _selected = null;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: _questions != null
            ? _buildQuestion()
            : _course == null
            ? _buildCourses()
            : _buildLevels(),
      ),
    ),
  );

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Text(
      text,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
    ),
  );

  Widget _choice(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) => Card(
    child: ListTile(
      leading: Icon(icon, color: AppColors.cyan, size: 32),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onTap,
    ),
  );

  List<Widget> _buildCourses() => [
    Image.asset(
      'image/Friendly blue-purple robot on transparency.png',
      height: 150,
    ),
    const SizedBox(height: 12),
    _title('อยากเรียนภาษาไหน?'),
    for (final course in courses)
      _choice(
        course.icon,
        course.name,
        course.tagline,
        () => setState(() => _course = course),
      ),
  ];

  List<Widget> _buildLevels() => [
    _title('คุณรู้ ${_course!.name} ระดับไหน?'),
    for (final level in _levels)
      _choice(level.icon, level.title, level.subtitle, () => _pickLevel(level)),
  ];

  List<Widget> _buildQuestion() {
    final exercise = _questions![_index];
    final options = switch (exercise) {
      ChoiceExercise e => e.options,
      FillExercise e => e.options,
      ArrangeExercise() => const <String>[],
    };
    return [
      Text(
        'เช็กความรู้ ข้อ ${_index + 1} / ${_questions!.length}',
        style: TextStyle(color: context.colors.muted),
      ),
      const SizedBox(height: 8),
      _title(exercise.prompt),
      if (exercise.code != null)
        Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(14),
          decoration: cardDecoration(context),
          child: Text(
            exercise.code!,
            style: const TextStyle(
              fontFamily: codeFont,
              fontFamilyFallback: codeFontFallback,
              fontSize: 13,
            ),
          ),
        ),
      for (var i = 0; i < options.length; i++)
        Card(
          color: _selected == i ? AppColors.purpleDark : null,
          child: ListTile(
            title: Text(
              options[i],
              style: TextStyle(color: _selected == i ? Colors.white : null),
            ),
            onTap: () => setState(() => _selected = i),
          ),
        ),
      const SizedBox(height: 12),
      PrimaryButton(
        label: 'ตอบ',
        onPressed: _selected == null ? null : _answer,
      ),
      TextButton(
        onPressed: () => _finish(_index),
        child: const Text('ไม่รู้ เริ่มเรียนจากตรงนี้'),
      ),
    ];
  }
}
