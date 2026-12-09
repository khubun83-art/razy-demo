/// Plain-Thai advice for the errors beginners meet most when a bot fails.
List<String> explainErrors(String output) {
  final tips = <String>[];
  void add(bool found, String tip) {
    if (found && !tips.contains(tip)) tips.add(tip);
  }

  String? first(String pattern) => RegExp(pattern).firstMatch(output)?.group(1);

  add(
    output.contains('LoginFailure') || output.contains('Improper token'),
    'Token ไม่ถูกต้อง: คัดลอกจาก Developer Portal → Bot → Reset Token ใหม่ '
    'แล้ววางให้ครบ ไม่มีช่องว่างหน้าหลัง',
  );
  add(
    output.contains('PrivilegedIntentsRequired') ||
        output.contains('privileged intents'),
    'ต้องเปิด Intents ที่ Developer Portal → Bot → Privileged Gateway '
    'Intents เปิด Message Content Intent (และ Server Members Intent ถ้าใช้) '
    'แล้วกดบันทึก',
  );
  add(
    output.contains('Missing Permissions') ||
        output.contains('Forbidden') ||
        output.contains('error code: 50013'),
    'บอทไม่มีสิทธิ์ทำสิ่งนี้: ให้สิทธิ์บอทในเซิร์ฟเวอร์ (หรือย้ายยศบอทให้สูงกว่ายศที่จะจัดการ)',
  );
  add(
    output.contains('ClientConnectorError') ||
        output.contains('getaddrinfo') ||
        output.contains('Cannot connect to host'),
    'ต่ออินเทอร์เน็ตไม่ได้: ตรวจ Wi-Fi หรือเน็ตมือถือ แล้วลองรันใหม่',
  );
  final module = first(r"No module named '([^']+)'");
  add(
    module != null,
    "ไม่มีโมดูล '$module' ในแอปนี้: ใช้ได้เฉพาะ discord.py และไลบรารีมาตรฐานของ Python",
  );
  final name = first(r"NameError: name '([^']+)' is not defined");
  add(
    name != null,
    "ไม่รู้จักชื่อ '$name': ตรวจตัวสะกด ตัวพิมพ์เล็กใหญ่ และ import ให้ครบ",
  );
  if (output.contains('IndentationError')) {
    add(
      true,
      'ย่อหน้าผิด: บรรทัดในฟังก์ชันหรือ if ต้องเยื้องเข้าไป 4 ช่องเท่ากัน',
    );
  } else if (output.contains('SyntaxError')) {
    final line = first(r'line (\d+)');
    add(
      true,
      'โค้ดเขียนผิดรูปแบบ${line == null ? '' : ' ดูที่บรรทัด $line'}: '
      'ตรวจวงเล็บ เครื่องหมายคำพูด และเครื่องหมาย : ท้ายบรรทัด if/def',
    );
  }
  add(
    output.contains("missing 1 required keyword-only argument: 'intents'"),
    'ต้องใส่ intents ตอนสร้างบอท เช่น discord.Client(intents=intents)',
  );
  return tips;
}
