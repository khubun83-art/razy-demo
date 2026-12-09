import 'package:flutter/material.dart';

import '../theme.dart';
import '../data/courses.dart';
import '../data/guides.dart';
import '../state/progress.dart';
import '../widgets/primary_button.dart';
import '../widgets/smooth_page_route.dart';
import 'lesson_page.dart';

/// The document for one lesson, read before (or without) the exercises.
class GuidePage extends StatefulWidget {
  const GuidePage({
    super.key,
    required this.course,
    required this.lesson,
    this.canPractise = true,
  }) : title = null,
       sections = null;

  /// A document that is not tied to a lesson.
  const GuidePage.reference({
    super.key,
    required String this.title,
    required List<GuideSection> this.sections,
  }) : course = null,
       lesson = null,
       canPractise = false;

  final Course? course;
  final Lesson? lesson;
  final String? title;
  final List<GuideSection>? sections;
  final bool canPractise;

  @override
  State<GuidePage> createState() => _GuidePageState();
}

/// One idea per screen, told by the razybot, instead of one long page.
class _GuidePageState extends State<GuidePage> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final sections = widget.sections ?? guides[widget.lesson!.id]!;
    final last = _step == sections.length - 1;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title ?? widget.lesson!.title)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (_step + 1) / sections.length,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.green,
                      backgroundColor: context.colors.surfaceHigh,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('${_step + 1}/${sections.length}'),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: ListView(
                  key: ValueKey(_step),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  children: [_Section(sections[_step])],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  if (_step > 0) ...[
                    IconButton.filledTonal(
                      tooltip: 'ย้อนกลับ',
                      onPressed: () => setState(() => _step--),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: PrimaryButton(
                      label: !last
                          ? 'ต่อไป'
                          : widget.canPractise
                          ? 'เริ่มทำแบบฝึก'
                          : 'อ่านจบแล้ว',
                      onPressed: () {
                        if (!last) {
                          setState(() => _step++);
                        } else if (widget.canPractise) {
                          ProgressScope.read(context)
                              .markRead(widget.lesson!.id);
                          Navigator.of(context).pushReplacement(
                            SmoothPageRoute(
                              LessonPage(
                                course: widget.course!,
                                lesson: widget.lesson!,
                              ),
                            ),
                          );
                        } else {
                          Navigator.of(context).pop(true);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatefulWidget {
  const _Section(this.section);

  final GuideSection section;

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  /// The code part the learner tapped.
  int? _part;

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Image.asset(AppColors.logo, height: 72),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: cardDecoration(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      section.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(section.body, style: const TextStyle(height: 1.6)),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (section.code != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.codeBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SelectableText(
                section.code!,
                style: const TextStyle(
                  color: AppColors.codeText,
                  fontFamily: codeFont,
                  fontFamilyFallback: codeFontFallback,
                  fontSize: 12,
                  height: 1.6,
                ),
              ),
            ),
          ),
        ],
        if (section.parts.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text('แตะดูว่าแต่ละส่วนทำอะไร'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < section.parts.length; i++)
                ChoiceChip(
                  label: Text(
                    section.parts[i].$1,
                    style: const TextStyle(
                      fontFamily: codeFont,
                      fontFamilyFallback: codeFontFallback,
                    ),
                  ),
                  selected: _part == i,
                  onSelected: (_) => setState(() => _part = i),
                ),
            ],
          ),
          if (_part != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                section.parts[_part!].$2,
                style: const TextStyle(height: 1.6),
              ),
            ),
        ],
      ],
    );
  }
}
