import 'package:flutter/material.dart';

import '../theme.dart';
import '../data/courses.dart';
import '../data/guides.dart';
import '../state/progress.dart';
import '../widgets/primary_button.dart';
import '../widgets/smooth_page_route.dart';
import 'lesson_page.dart';

/// The document for one lesson, read before (or without) the exercises.
class GuidePage extends StatelessWidget {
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title ?? lesson!.title)),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              children: [
                for (final section in sections ?? guides[lesson!.id]!)
                  _Section(section),
              ],
            ),
          ),
          if (canPractise)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: PrimaryButton(
                label: 'เริ่มทำแบบฝึก',
                onPressed: () {
                  ProgressScope.read(context).markRead(lesson!.id);
                  Navigator.of(context).pushReplacement(
                    SmoothPageRoute(
                      LessonPage(course: course!, lesson: lesson!),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section(this.section);

  final GuideSection section;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 26),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          section.title,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(section.body, style: const TextStyle(height: 1.6)),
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
                  fontFamily: 'monospace',
                  fontSize: 12,
                  height: 1.6,
                ),
              ),
            ),
          ),
        ],
        if (section.parts.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text(
            'อธิบายแต่ละส่วน',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          for (final (code, meaning) in section.parts)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: code,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        color: AppColors.purple,
                      ),
                    ),
                    TextSpan(text: '  —  $meaning'),
                  ],
                ),
              ),
            ),
        ],
      ],
    ),
  );
}
