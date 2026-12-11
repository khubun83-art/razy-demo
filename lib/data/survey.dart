import 'dart:math';

/// The satisfaction questions until the admin writes their own.
const defaultQuestions = [
  'การออกแบบหน้าจอสวยงามและอ่านง่าย',
  'แอพใช้งานง่าย ไม่ซับซ้อน',
  'เนื้อหาบทเรียนเข้าใจง่าย',
  'การสร้างและรันบอททำได้ตามต้องการ',
  'ความพึงพอใจต่อแอพโดยรวม',
];

class QuestionScore {
  const QuestionScore(this.question, this.mean, this.sd);

  final String question;
  final double mean;

  /// Sample standard deviation.
  final double sd;

  String get level => mean >= 4.51
      ? 'มากที่สุด'
      : mean >= 3.51
      ? 'มาก'
      : mean >= 2.51
      ? 'ปานกลาง'
      : mean >= 1.51
      ? 'น้อย'
      : 'น้อยที่สุด';
}

QuestionScore _score(String question, List<int> values) {
  if (values.isEmpty) return QuestionScore(question, 0, 0);
  final mean = values.reduce((a, b) => a + b) / values.length;
  final spread = values.fold(0.0, (sum, v) => sum + (v - mean) * (v - mean));
  final sd = values.length < 2 ? 0.0 : sqrt(spread / (values.length - 1));
  return QuestionScore(question, mean, sd);
}

/// One row per question, then all answers together. Answers given to a
/// different number of questions are left out.
({int people, List<QuestionScore> rows}) summarise(
  List<String> questions,
  List<List<int>> answers,
) {
  final used = [
    for (final a in answers)
      if (a.length == questions.length) a,
  ];
  return (
    people: used.length,
    rows: [
      for (final (i, q) in questions.indexed)
        _score(q, [for (final a in used) a[i]]),
      _score('รวมทุกข้อ', [for (final a in used) ...a]),
    ],
  );
}

/// Tab separated, so it pastes into a spreadsheet or a document table.
String surveyTable(List<String> questions, List<List<int>> answers) {
  final result = summarise(questions, answers);
  return [
    'รายการประเมิน\tค่าเฉลี่ย\tS.D.\tระดับ',
    for (final r in result.rows)
      '${r.question}\t${r.mean.toStringAsFixed(2)}\t'
          '${r.sd.toStringAsFixed(2)}\t${result.people == 0 ? '-' : r.level}',
    'ผู้ตอบ ${result.people} คน',
  ].join('\n');
}
