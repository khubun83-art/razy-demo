import 'dart:async';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/courses.dart';
import '../data/feedback_phrases.dart';
import '../state/effects.dart';
import '../state/progress.dart';
import '../theme.dart';
import '../widgets/confetti.dart';
import '../widgets/primary_button.dart';
import '../widgets/shake_box.dart';

/// Runs the exercises of one lesson. Wrong answers cost a heart and the
/// question comes back at the end of the queue.
class LessonPage extends StatefulWidget {
  const LessonPage({super.key, required this.course, required this.lesson});

  final Course course;
  final Lesson lesson;

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  late final List<Exercise> _queue = [...widget.lesson.exercises];
  int _solved = 0;
  int _mistakes = 0;
  int _attempt = 0;
  int _combo = 0;
  int _wrongs = 0;

  /// Selected option for choice and fill exercises.
  int? _selected;

  /// Original line indexes, in the order shown and in the order picked.
  late List<int> _shuffled;
  final List<int> _picked = [];

  /// Null until the answer is checked.
  bool? _correct;
  LessonResult? _result;

  /// Keeps the countdown to the next heart moving.
  Timer? _tick;

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  void _prepare() {
    _selected = null;
    _correct = null;
    _picked.clear();
    final exercise = _queue.first;
    if (exercise is ArrangeExercise) {
      _shuffled = List.generate(exercise.lines.length, (i) => i)..shuffle();
      // Never start already solved.
      if (List.generate(
        _shuffled.length,
        (i) => _shuffled[i] == i,
      ).every((same) => same)) {
        _shuffled = _shuffled.reversed.toList();
      }
    }
  }

  bool get _canCheck => switch (_queue.first) {
    ArrangeExercise e => _picked.length == e.lines.length,
    _ => _selected != null,
  };

  bool _isAnswerRight() => switch (_queue.first) {
    ChoiceExercise e => _selected == e.answer,
    FillExercise e => e.options[_selected!] == e.answer,
    // Compare text so identical lines are interchangeable.
    ArrangeExercise e => List.generate(
      e.lines.length,
      (i) => e.lines[_picked[i]] == e.lines[i],
    ).every((same) => same),
  };

  void _check() {
    final right = _isAnswerRight();
    final progress = ProgressScope.of(context);
    setState(() {
      _correct = right;
      if (right) {
        _combo++;
      } else {
        _combo = 0;
        _wrongs++;
      }
    });
    if (right) {
      effectCorrect(progress);
    } else {
      _mistakes++;
      progress.loseHeart();
      effectWrong(progress);
    }
  }

  void _next() {
    final progress = ProgressScope.of(context);
    setState(() {
      final exercise = _queue.removeAt(0);
      if (_correct!) {
        _solved++;
      } else {
        _queue.add(exercise);
      }
      _attempt++;
      if (_queue.isEmpty) {
        _result = progress.completeLesson(
          widget.course,
          widget.lesson,
          mistakes: _mistakes,
        );
        effectComplete(progress);
      } else {
        _prepare();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final result = _result;
    if (result != null) return LessonSummary(result: result);

    final outOfHearts = progress.hearts == 0 && _correct == null;
    if (outOfHearts) {
      _tick ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else {
      _tick?.cancel();
      _tick = null;
    }
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'ออกจากบทเรียน',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: _solved / widget.lesson.exercises.length,
            minHeight: 10,
            color: const Color(0xFF19A765),
            backgroundColor: context.colors.surfaceHigh,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.favorite_rounded, color: Color(0xFFF43F5E)),
                const SizedBox(width: 4),
                Text('${progress.hearts}'),
              ],
            ),
          ),
        ],
      ),
      body: ShakeBox(
        shakes: _wrongs,
        enabled: progress.vibrationOn,
        child: Stack(
          children: [
            SafeArea(
              child: outOfHearts
                  ? _buildOutOfHearts(progress)
                  : _buildExercise(),
            ),
            // A short burst for each right answer.
            if (_correct == true)
              Positioned.fill(
                child: ConfettiBurst(key: ValueKey(_attempt), pieces: 22),
              ),
          ],
        ),
      ),
    );
  }

  static String _left(Duration? time) {
    final seconds = time?.inSeconds ?? 0;
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')} นาที';
  }

  Widget _buildOutOfHearts(LearnerProgress progress) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.heart_broken_rounded,
          size: 72,
          color: Color(0xFFF43F5E),
        ),
        const SizedBox(height: 16),
        const Text('หัวใจหมดแล้ว', style: TextStyle(fontSize: 22)),
        const SizedBox(height: 8),
        Text(
          'ดวงต่อไปในอีก ${_left(progress.nextHeartIn)}',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'ซื้อ 1 ดวง (${LearnerProgress.heartPrice} XP)',
          onPressed: progress.spendableXp < LearnerProgress.heartPrice
              ? null
              : progress.buyHeart,
        ),
        const SizedBox(height: 8),
        Text(
          'XP ที่ใช้ได้ ${progress.spendableXp} (เลเวลไม่ลด)',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('กลับหน้าหลัก'),
        ),
      ],
    ),
  );

  Widget _buildExercise() {
    final exercise = _queue.first;
    final checked = _correct != null;
    return Column(
      children: [
        Expanded(
          child: ListView(
            key: ValueKey(_attempt),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            children: [
              Text(
                exercise.prompt,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (exercise.code != null) ...[
                const SizedBox(height: 14),
                _CodeBox(
                  exercise is FillExercise && _selected != null
                      ? exercise.code!.replaceFirst(
                          '____',
                          exercise.options[_selected!],
                        )
                      : exercise.code!,
                ),
              ],
              const SizedBox(height: 18),
              ...switch (exercise) {
                ChoiceExercise e => _buildOptions(e.options),
                FillExercise e => _buildOptions(e.options),
                ArrangeExercise e => _buildArrange(e),
              },
            ],
          ),
        ),
        _buildAnswerCard(exercise, checked),
      ],
    );
  }

  /// The card at the bottom: razybot reacts, says a few words, and explains.
  Widget _buildAnswerCard(Exercise exercise, bool checked) {
    final right = _correct == true;
    final still = MediaQuery.disableAnimationsOf(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      decoration: BoxDecoration(
        color: switch (_correct) {
          true => const Color(0xFF14532D),
          false => const Color(0xFF7F1D1D),
          null => Colors.transparent,
        },
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: checked ? Colors.white : null),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (checked)
              TweenAnimationBuilder<double>(
                key: ValueKey('card-$_attempt-$right'),
                tween: Tween(begin: still ? 1 : 0, end: 1),
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutBack,
                builder: (context, t, child) => Opacity(
                  opacity: t.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, (1 - t) * 36),
                    child: child,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _RobotReaction(
                        key: const ValueKey('feedback-robot'),
                        right: right,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .14),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(4),
                              topRight: Radius.circular(16),
                              bottomLeft: Radius.circular(16),
                              bottomRight: Radius.circular(16),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                feedbackPhrase(right, _attempt, _combo),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(exercise.explanation),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            PrimaryButton(
              label: checked ? 'ต่อไป' : 'ตรวจคำตอบ',
              onPressed: checked ? _next : (_canCheck ? _check : null),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildOptions(List<String> options) => [
    for (var i = 0; i < options.length; i++)
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _Tile(
          text: options[i],
          selected: _selected == i,
          onTap: _correct == null ? () => setState(() => _selected = i) : null,
        ),
      ),
  ];

  List<Widget> _buildArrange(ArrangeExercise exercise) {
    final enabled = _correct == null;
    return [
      Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 90),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.codeBackground,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            if (_picked.isEmpty)
              const Padding(
                padding: EdgeInsets.all(18),
                child: Text(
                  'แตะบรรทัดด้านล่างตามลำดับ',
                  style: TextStyle(color: AppColors.codeText),
                ),
              ),
            for (final i in _picked)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: _Tile(
                  text: exercise.lines[i],
                  code: true,
                  onTap: enabled
                      ? () => setState(() => _picked.remove(i))
                      : null,
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      for (final i in _shuffled)
        if (!_picked.contains(i))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _Tile(
              text: exercise.lines[i],
              code: true,
              onTap: enabled ? () => setState(() => _picked.add(i)) : null,
            ),
          ),
    ];
  }
}

class _CodeBox extends StatelessWidget {
  const _CodeBox(this.code);

  final String code;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.codeBackground,
      borderRadius: BorderRadius.circular(14),
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Text(
        code,
        style: const TextStyle(
          color: AppColors.codeText,
          fontFamily: codeFont,
          fontFamilyFallback: codeFontFallback,
          fontSize: 13,
          height: 1.6,
        ),
      ),
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.text,
    required this.onTap,
    this.selected = false,
    this.code = false,
  });

  final String text;
  final VoidCallback? onTap;
  final bool selected;
  final bool code;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppColors.accentDark : context.colors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(
        color: selected ? const Color(0xFFB57BFF) : context.colors.outline,
        width: 1.5,
      ),
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? Colors.white : null,
            fontFamily: code ? codeFont : null,
            fontSize: code ? 12 : 14,
          ),
        ),
      ),
    ),
  );
}

/// The end of a lesson: confetti, the XP counting up, and any rewards.
class LessonSummary extends StatelessWidget {
  const LessonSummary({super.key, required this.result});

  final LessonResult result;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: still ? 1 : .3, end: 1),
                              duration: const Duration(milliseconds: 700),
                              curve: Curves.elasticOut,
                              builder: (context, scale, child) =>
                                  Transform.scale(scale: scale, child: child),
                              child: Image.asset(
                                'image/Friendly blue-purple robot on transparency.png',
                                height: 160,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'จบบทเรียนแล้ว!',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 14),
                            TweenAnimationBuilder<double>(
                              tween: Tween(
                                begin: still ? result.xpEarned.toDouble() : 0,
                                end: result.xpEarned.toDouble(),
                              ),
                              duration: const Duration(milliseconds: 900),
                              builder: (context, value, _) => Text(
                                '+${value.round()} XP',
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.yellow,
                                ),
                              ),
                            ),
                            Text(
                              'เรียนต่อเนื่อง ${result.streak} วัน',
                              style: const TextStyle(fontSize: 16),
                            ),
                            if (result.goalBonus > 0)
                              _reward(
                                Icons.flag_rounded,
                                'โบนัสเป้าหมายรายวัน +${result.goalBonus} XP',
                              ),
                            for (final (days, xp) in result.streakRewards)
                              _reward(
                                Icons.local_fire_department_rounded,
                                'รางวัลเรียนต่อเนื่อง $days วัน +$xp XP',
                              ),
                            for (final a in result.newAchievements)
                              ListTile(
                                leading: Icon(a.icon, color: a.color, size: 32),
                                title: Text('ปลดล็อก: ${a.title}'),
                                subtitle: Text(a.description),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  PrimaryButton(
                    label: 'กลับไปเส้นทางเรียน',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
          const Positioned.fill(child: ConfettiBurst()),
        ],
      ),
    );
  }

  Widget _reward(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.orange),
        const SizedBox(width: 8),
        Flexible(child: Text(text)),
      ],
    ),
  );
}

/// razybot hops when the answer is right and wobbles when it is wrong.
class _RobotReaction extends StatelessWidget {
  const _RobotReaction({super.key, required this.right});

  final bool right;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 800),
      builder: (context, t, child) {
        final calm = 1 - t;
        return right
            ? Transform.translate(
                offset: Offset(0, -math.sin(t * math.pi * 3).abs() * 14 * calm),
                child: child,
              )
            : Transform.rotate(
                angle: math.sin(t * math.pi * 6) * .3 * calm,
                child: child,
              );
      },
      child: Image.asset(
        'image/Friendly blue-purple robot on transparency.png',
        width: 58,
        height: 58,
      ),
    );
  }
}
