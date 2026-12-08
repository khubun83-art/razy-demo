import 'package:flutter/material.dart';

import '../data/courses.dart';
import '../data/guides.dart';
import '../state/progress.dart';
import '../widgets/course_picker.dart';
import '../widgets/lesson_path.dart';
import '../widgets/smooth_page_route.dart';
import 'guide_page.dart';

class LessonsPage extends StatelessWidget {
  const LessonsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Course course = ProgressScope.of(context).course;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const CoursePicker(),
        const SizedBox(height: 14),
        Text(
          course.tagline,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15),
        ),
        const SizedBox(height: 18),
        LessonPath(course: course),
        const Text('เอกสารให้อ่าน', style: TextStyle(fontSize: 18)),
        const SizedBox(height: 8),
        if (course.id == pythonCourse.id)
          Card(
            child: ListTile(
              leading: const Icon(Icons.api_rounded),
              title: const Text('คู่มือ discord.py API'),
              subtitle: const Text('สรุปคำสั่งที่ใช้บ่อย'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(
                SmoothPageRoute(
                  const GuidePage.reference(
                    title: 'discord.py API',
                    sections: pythonApiReference,
                  ),
                ),
              ),
            ),
          ),
        for (final lesson in course.lessons)
          Card(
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
          ),
      ],
    );
  }
}
