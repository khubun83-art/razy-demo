import 'package:flutter/material.dart';

import '../data/courses.dart';
import '../state/progress.dart';
import '../widgets/course_picker.dart';
import '../widgets/lesson_path.dart';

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
      ],
    );
  }
}
