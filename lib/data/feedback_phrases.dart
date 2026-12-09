const correctPhrases = [
  'ถูกต้อง!',
  'เยี่ยมเลย!',
  'ใช่เลย!',
  'เก่งมาก!',
  'เป๊ะเลย!',
];

const wrongPhrases = [
  'ยังไม่ถูก ไม่เป็นไรนะ',
  'เกือบแล้ว!',
  'ข้อนี้จะกลับมาให้ลองใหม่',
];

/// The words on the answer card. [attempt] picks among them so they vary, and
/// three right answers in a row ([combo]) get named.
String feedbackPhrase(bool right, int attempt, int combo) {
  if (right && combo >= 3) return 'ถูกติดกัน $combo ข้อ!';
  final list = right ? correctPhrases : wrongPhrases;
  return list[attempt % list.length];
}
