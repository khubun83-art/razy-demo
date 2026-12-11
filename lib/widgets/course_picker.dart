import 'package:flutter/material.dart';

import '../data/courses.dart';
import '../data/lang.dart';
import '../state/progress.dart';
import '../theme.dart';

class CoursePicker extends StatelessWidget {
  const CoursePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    return Row(
      children: [
        for (final course in courses) ...[
          if (course != courses.first) const SizedBox(width: 12),
          Expanded(
            child: _CourseChip(
              course: course,
              selected: progress.course.id == course.id,
              done: progress.completedCount(course.id),
              onTap: () => progress.selectCourse(course.id),
            ),
          ),
        ],
      ],
    );
  }
}

class _CourseChip extends StatelessWidget {
  const _CourseChip({
    required this.course,
    required this.selected,
    required this.done,
    required this.onTap,
  });

  final Course course;
  final bool selected;
  final int done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(12),
      decoration: cardDecoration(
        context,
        border: selected ? course.color : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(course.icon, color: course.color),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  course.name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: done / course.lessons.length,
              minHeight: 7,
              color: course.color,
              backgroundColor: context.colors.surfaceHigh,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tr(
              context,
              '$done / ${course.lessons.length} บท',
              '$done / ${course.lessons.length} lessons',
            ),
            style: TextStyle(color: context.colors.muted, fontSize: 11),
          ),
        ],
      ),
    ),
  );
}
