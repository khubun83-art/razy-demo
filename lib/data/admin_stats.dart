/// What the admin may know about a learner: numbers only, no name or email.
Map<String, dynamic> statsFrom(Map<String, dynamic> progress) {
  final completed = progress['completed'];
  final courses = <String, int>{};
  if (completed is Map) {
    for (final entry in completed.entries) {
      final count = (entry.value as List).length;
      if (count > 0) courses[entry.key as String] = count;
    }
  }
  final day = progress['lastStudyDay'] as String?;
  return {
    'xp': (progress['xp'] as num?)?.toInt() ?? 0,
    'lessons': courses.values.fold(0, (a, b) => a + b),
    'streak': (progress['streak'] as num?)?.toInt() ?? 0,
    'day': day == null || day.length < 10 ? null : day.substring(0, 10),
    'courses': courses,
  };
}

class SurveyComment {
  const SurveyComment(this.rating, this.text, this.at);

  final int rating;
  final String text;
  final String at;
}

/// The admin's summary of every learner and every survey answer.
class AdminStats {
  const AdminStats({
    required this.learners,
    required this.totalXp,
    required this.lessons,
    required this.activeToday,
    required this.byCourse,
    required this.answers,
    required this.averageRating,
    required this.ratingCounts,
    required this.comments,
  });

  factory AdminStats.from(
    List<Map<String, dynamic>> learners,
    List<Map<String, dynamic>> surveys,
    DateTime today,
  ) {
    final day =
        '${today.year.toString().padLeft(4, '0')}-'
        '${today.month.toString().padLeft(2, '0')}-'
        '${today.day.toString().padLeft(2, '0')}';
    final byCourse = <String, int>{};
    for (final l in learners) {
      final courses = l['courses'];
      if (courses is Map) {
        for (final e in courses.entries) {
          byCourse.update(
            e.key as String,
            (n) => n + (e.value as num).toInt(),
            ifAbsent: () => (e.value as num).toInt(),
          );
        }
      }
    }
    int number(Map<String, dynamic> m, String key) =>
        (m[key] as num?)?.toInt() ?? 0;
    final ratings = [
      for (final s in surveys)
        if (number(s, 'rating') >= 1 && number(s, 'rating') <= 5)
          number(s, 'rating'),
    ];
    final counts = List.filled(5, 0);
    for (final r in ratings) {
      counts[r - 1]++;
    }
    final comments = [
      for (final s in surveys)
        if (((s['comment'] as String?) ?? '').trim().isNotEmpty)
          SurveyComment(
            number(s, 'rating'),
            (s['comment'] as String).trim(),
            (s['at'] as String?) ?? '',
          ),
    ]..sort((a, b) => b.at.compareTo(a.at));
    return AdminStats(
      learners: learners.length,
      totalXp: learners.fold(0, (a, l) => a + number(l, 'xp')),
      lessons: learners.fold(0, (a, l) => a + number(l, 'lessons')),
      activeToday: learners.where((l) => l['day'] == day).length,
      byCourse: byCourse,
      answers: ratings.length,
      averageRating: ratings.isEmpty
          ? null
          : ratings.fold(0, (a, b) => a + b) / ratings.length,
      ratingCounts: counts,
      comments: comments,
    );
  }

  final int learners;
  final int totalXp;
  final int lessons;
  final int activeToday;
  final Map<String, int> byCourse;
  final int answers;
  final double? averageRating;
  final List<int> ratingCounts;
  final List<SurveyComment> comments;

  double get averageXp => learners == 0 ? 0 : totalXp / learners;
}
