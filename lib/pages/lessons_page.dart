import 'package:flutter/material.dart';

import '../data/courses.dart';
import '../state/progress.dart';
import '../data/lang.dart';
import '../theme.dart';
import '../widgets/course_picker.dart';
import '../widgets/lesson_path.dart';
import '../widgets/smooth_page_route.dart';
import 'docs_page.dart';
import 'guide_page.dart';

class LessonsPage extends StatefulWidget {
  const LessonsPage({super.key});

  @override
  State<LessonsPage> createState() => _LessonsPageState();
}

class _LessonsPageState extends State<LessonsPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Widget _document(Course course, Lesson lesson) => Card(
    child: ListTile(
      leading: const Icon(Icons.description_outlined),
      title: Text(lesson.title),
      subtitle: Text(lesson.subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => Navigator.of(context).push(
        SmoothPageRoute(
          GuidePage(course: course, lesson: lesson, canPractise: false),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final Course course = ProgressScope.of(context).course;
    final query = _search.text.trim().toLowerCase();
    // While searching, only the matching documents are shown.
    final found = [
      for (final l in course.lessons)
        if ('${l.title} ${l.subtitle}'.toLowerCase().contains(query)) l,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const CoursePicker(),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('lesson-search'),
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: tr(context, 'ค้นหาบทเรียน', 'Search lessons'),
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: context.colors.surface,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: context.colors.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
            ),
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    tooltip: tr(context, 'ล้าง', 'Clear'),
                    onPressed: () => setState(_search.clear),
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        if (query.isNotEmpty) ...[
          const SizedBox(height: 10),
          if (found.isEmpty)
            Text(
              tr(context, 'ไม่พบบทเรียน', 'No lessons found'),
              textAlign: TextAlign.center,
            ),
          for (final lesson in found) _document(course, lesson),
        ] else ...[
          const SizedBox(height: 14),
          Text(
            course.tagline,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 18),
          if (course.id == pythonCourse.id)
            Card(
              child: ListTile(
                leading: const Icon(Icons.library_books_rounded),
                title: Text(
                  tr(
                    context,
                    'บท 0: รู้จัก discord.py',
                    'Chapter 0: meet discord.py',
                  ),
                ),
                subtitle: Text(
                  tr(context, 'คลังความรู้แยกตามหมวด', 'Reference by topic'),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    Navigator.of(context)
                        .push(SmoothPageRoute(const DocsPage())),
              ),
            ),
          LessonPath(course: course),
          Text(
            tr(context, 'เอกสารให้อ่าน', 'Reading'),
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 8),
          for (final lesson in course.lessons) _document(course, lesson),
        ],
      ],
    );
  }
}
