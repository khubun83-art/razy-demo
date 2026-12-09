/// A look for the app's Thai text. [body] is for reading, [heading] for
/// titles and buttons.
class AppFont {
  const AppFont(this.id, this.name, this.body, this.heading);

  final String id;
  final String name;
  final String body;
  final String heading;
}

const appFonts = [
  AppFont('mix', 'ผสม (ค่าเริ่มต้น)', 'Sarabun', 'Mitr'),
  AppFont('sarabun', 'Sarabun เรียบ อ่านง่าย', 'Sarabun', 'Sarabun'),
  AppFont('prompt', 'Prompt ทันสมัย', 'Prompt', 'Prompt'),
  AppFont('kanit', 'Kanit เหลี่ยมมน', 'Kanit', 'Kanit'),
  AppFont('mitr', 'Mitr กลมหนา', 'Mitr', 'Mitr'),
];

AppFont appFontById(String? id) =>
    appFonts.firstWhere((f) => f.id == id, orElse: () => appFonts.first);
