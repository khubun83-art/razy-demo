import 'package:flutter/material.dart';

import '../data/courses.dart';
import '../state/progress.dart';

class CoursePicker extends StatelessWidget {
  const CoursePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    return SegmentedButton<String>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF15213A),
        selectedBackgroundColor: const Color(0xFF4657F5),
        selectedForegroundColor: Colors.white,
      ),
      segments: [
        for (final course in courses)
          ButtonSegment(
            value: course.id,
            icon: Icon(course.icon),
            label: Text(course.name),
          ),
      ],
      selected: {progress.course.id},
      onSelectionChanged: (ids) => progress.selectCourse(ids.first),
    );
  }
}
