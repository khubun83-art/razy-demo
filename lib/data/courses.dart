import 'package:flutter/material.dart';

/// One question inside a lesson.
sealed class Exercise {
  const Exercise({required this.prompt, this.code, required this.explanation});

  /// Instruction shown above the exercise.
  final String prompt;

  /// Optional code shown with the prompt.
  final String? code;

  /// Shown after the learner checks an answer.
  final String explanation;
}

/// Pick one option.
class ChoiceExercise extends Exercise {
  const ChoiceExercise({
    required super.prompt,
    super.code,
    required this.options,
    required this.answer,
    required super.explanation,
  });

  final List<String> options;
  final int answer;
}

/// Fill the `____` gap in [code] with one word from [options].
class FillExercise extends Exercise {
  const FillExercise({
    required super.prompt,
    required String super.code,
    required this.options,
    required this.answer,
    required super.explanation,
  });

  final List<String> options;
  final String answer;
}

/// Put the code lines in the right order. [lines] is the correct order.
class ArrangeExercise extends Exercise {
  const ArrangeExercise({
    required super.prompt,
    required this.lines,
    required super.explanation,
  });

  final List<String> lines;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.exercises,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Exercise> exercises;
}

class Course {
  const Course({
    required this.id,
    required this.name,
    required this.tagline,
    required this.library,
    required this.color,
    required this.icon,
    required this.lessons,
  });

  final String id;
  final String name;
  final String tagline;
  final String library;
  final Color color;
  final IconData icon;
  final List<Lesson> lessons;
}

Course courseById(String id) =>
    courses.firstWhere((c) => c.id == id, orElse: () => courses.first);

const courses = <Course>[pythonCourse, javascriptCourse];

const pythonCourse = Course(
  id: 'python',
  name: 'Python',
  tagline: 'สร้าง Discord Bot ด้วย discord.py',
  library: 'discord.py',
  color: Color(0xFF3776AB),
  icon: Icons.code_rounded,
  lessons: [
    Lesson(
      id: 'py-basics',
      title: 'เริ่มต้น Python',
      subtitle: 'print และตัวแปร',
      icon: Icons.play_arrow_rounded,
      exercises: [
        ChoiceExercise(
          prompt: 'โค้ดนี้จะแสดงผลอะไร?',
          code: 'name = "Bot"\nprint("Hello " + name)',
          options: ['Hello Bot', 'Hello name', 'name Bot', 'เกิด Error'],
          answer: 0,
          explanation: 'ตัวแปร name เก็บค่า "Bot" เมื่อนำมาต่อกับ "Hello " จะได้ Hello Bot',
        ),
        FillExercise(
          prompt: 'เติมคำสั่งเพื่อแสดงข้อความบนหน้าจอ',
          code: '____("สวัสดี Discord")',
          options: ['print', 'echo', 'console.log', 'say'],
          answer: 'print',
          explanation: 'Python ใช้ฟังก์ชัน print() เพื่อแสดงผล',
        ),
        ChoiceExercise(
          prompt: 'ข้อใดสร้างตัวแปรเก็บตัวเลข 3 ได้ถูกต้อง?',
          options: [
            'level = 3',
            'int level == 3',
            'let level = 3',
            '3 = level',
          ],
          answer: 0,
          explanation:
              'Python สร้างตัวแปรด้วยการใช้ = โดยไม่ต้องประกาศชนิดข้อมูล',
        ),
        ArrangeExercise(
          prompt: 'เรียงโค้ดให้แสดงผล "XP: 10"',
          lines: ['xp = 10', 'text = "XP: " + str(xp)', 'print(text)'],
          explanation:
              'ต้องสร้างตัวแปรก่อนใช้ และแปลงตัวเลขเป็นข้อความด้วย str()',
        ),
      ],
    ),
    Lesson(
      id: 'py-logic',
      title: 'เงื่อนไขและฟังก์ชัน',
      subtitle: 'if และ def',
      icon: Icons.alt_route_rounded,
      exercises: [
        FillExercise(
          prompt: 'เติมคำเพื่อสร้างฟังก์ชัน',
          code: '____ greet(name):\n    return "Hi " + name',
          options: ['def', 'function', 'func', 'fn'],
          answer: 'def',
          explanation: 'Python สร้างฟังก์ชันด้วยคำว่า def',
        ),
        ChoiceExercise(
          prompt: 'ถ้า msg = "!ping" โค้ดนี้แสดงอะไร?',
          code: 'if msg == "!ping":\n    print("pong")\nelse:\n    print("?")',
          options: ['pong', '?', '!ping', 'ไม่แสดงอะไร'],
          answer: 0,
          explanation: 'msg ตรงกับ "!ping" เงื่อนไขจึงเป็นจริง และแสดง pong',
        ),
        ChoiceExercise(
          prompt: 'Python ใช้อะไรบอกว่าบรรทัดไหนอยู่ในบล็อก if?',
          options: [
            'การย่อหน้า (indentation)',
            'วงเล็บปีกกา { }',
            'คำว่า end',
            'เครื่องหมาย ;',
          ],
          answer: 0,
          explanation: 'Python ใช้การย่อหน้าแทนวงเล็บปีกกา',
        ),
        ArrangeExercise(
          prompt: 'เรียงโค้ดให้ฟังก์ชันตอบ pong เมื่อได้ !ping',
          lines: [
            'def reply(msg):',
            '    if msg == "!ping":',
            '        return "pong"',
            '    return "unknown"',
          ],
          explanation: 'บรรทัด def อยู่บนสุด ส่วน if และ return อยู่ในฟังก์ชันตามระดับการย่อหน้า',
        ),
      ],
    ),
    Lesson(
      id: 'py-first-bot',
      title: 'บอทตัวแรก',
      subtitle: 'Intents และ on_ready',
      icon: Icons.smart_toy_rounded,
      exercises: [
        ChoiceExercise(
          prompt: 'ต้องติดตั้งไลบรารีใดเพื่อเขียน Discord Bot ด้วย Python?',
          options: ['discord.py', 'discord.js', 'flask', 'pygame'],
          answer: 0,
          explanation: 'ติดตั้งด้วย pip install discord.py',
        ),
        FillExercise(
          prompt: 'เปิดสิทธิ์ให้บอทอ่านข้อความในแชทได้',
          code: 'intents = discord.Intents.default()\nintents.____ = True',
          options: ['message_content', 'read_all', 'messages_text', 'chat'],
          answer: 'message_content',
          explanation:
              'ต้องเปิด message_content ทั้งในโค้ดและใน Developer Portal',
        ),
        ChoiceExercise(
          prompt: 'ควรเก็บ Bot Token ไว้ที่ไหน?',
          options: [
            'ใน environment variable หรือไฟล์ .env ที่ไม่ขึ้น Git',
            'เขียนไว้ในโค้ดแล้ว push ขึ้น GitHub',
            'โพสต์ไว้ในห้องแชท',
            'ใส่ไว้ในชื่อบอท',
          ],
          answer: 0,
          explanation: 'Token คือรหัสผ่านของบอท ถ้าหลุดต้องรีเซ็ตใน Developer Portal ทันที',
        ),
        ArrangeExercise(
          prompt: 'เรียงโค้ดให้บอทแจ้งเมื่อออนไลน์',
          lines: [
            'client = discord.Client(intents=intents)',
            '@client.event',
            'async def on_ready():',
            '    print(f"Logged in as {client.user}")',
          ],
          explanation:
              'สร้าง client ก่อน แล้วใช้ @client.event ประกาศ event on_ready',
        ),
      ],
    ),
    Lesson(
      id: 'py-commands',
      title: 'คำสั่งของบอท',
      subtitle: 'commands.Bot',
      icon: Icons.terminal_rounded,
      exercises: [
        FillExercise(
          prompt: 'ตั้งให้คำสั่งขึ้นต้นด้วย !',
          code: 'bot = commands.Bot(command_prefix="____", intents=intents)',
          options: ['!', '/', '#', '@'],
          answer: '!',
          explanation: 'command_prefix กำหนดตัวอักษรนำหน้าคำสั่ง เช่น !ping',
        ),
        ChoiceExercise(
          prompt: 'คำสั่งนี้ทำอะไรเมื่อผู้ใช้พิมพ์ !ping?',
          code: '@bot.command()\nasync def ping(ctx):\n    await ctx.send("pong")',
          options: ['บอทตอบ pong', 'บอทลบข้อความ', 'บอทออฟไลน์', 'ไม่เกิดอะไร'],
          answer: 0,
          explanation: 'ctx.send() ส่งข้อความกลับไปที่ห้องเดิม',
        ),
        ChoiceExercise(
          prompt: 'ทำไมต้องใส่ await หน้า ctx.send()?',
          options: [
            'เพราะเป็นการทำงานแบบ async ที่ต้องรอผล',
            'เพื่อให้ข้อความเป็นตัวหนา',
            'เพื่อซ่อนข้อความ',
            'ไม่จำเป็น ใส่หรือไม่ใส่ก็ได้',
          ],
          answer: 0,
          explanation: 'discord.py เป็น async ต้อง await coroutine ไม่อย่างนั้นข้อความจะไม่ถูกส่ง',
        ),
        ArrangeExercise(
          prompt: 'เรียงโค้ดคำสั่ง !hello',
          lines: [
            '@bot.command()',
            'async def hello(ctx):',
            '    await ctx.send(f"Hello {ctx.author.name}")',
          ],
          explanation:
              'decorator อยู่เหนือฟังก์ชัน และตัวฟังก์ชันต้องเป็น async def',
        ),
      ],
    ),
  ],
);

const javascriptCourse = Course(
  id: 'javascript',
  name: 'JavaScript',
  tagline: 'สร้าง Discord Bot ด้วย discord.js',
  library: 'discord.js',
  color: Color(0xFFE0B000),
  icon: Icons.javascript_rounded,
  lessons: [
    Lesson(
      id: 'js-basics',
      title: 'เริ่มต้น JavaScript',
      subtitle: 'console.log และตัวแปร',
      icon: Icons.play_arrow_rounded,
      exercises: [
        FillExercise(
          prompt: 'เติมคำสั่งเพื่อแสดงข้อความในคอนโซล',
          code: '____("Hello Discord");',
          options: ['console.log', 'print', 'echo', 'System.out'],
          answer: 'console.log',
          explanation: 'JavaScript ใช้ console.log() แสดงผลในคอนโซล',
        ),
        ChoiceExercise(
          prompt: 'ข้อใดประกาศค่าคงที่ที่เปลี่ยนค่าไม่ได้?',
          options: [
            'const prefix = "!";',
            'var prefix == "!";',
            'prefix := "!";',
            'def prefix = "!"',
          ],
          answer: 0,
          explanation:
              'const ใช้กับค่าที่ไม่เปลี่ยน ส่วน let ใช้กับค่าที่เปลี่ยนได้',
        ),
        ChoiceExercise(
          prompt: 'โค้ดนี้แสดงอะไร?',
          code: 'const xp = 10;\nconsole.log(`XP: \${xp}`);',
          options: ['XP: 10', 'XP: \${xp}', 'xp: xp', 'เกิด Error'],
          answer: 0,
          explanation:
              'template string (backtick) แทนค่า \${xp} ด้วยค่าของตัวแปร',
        ),
        ArrangeExercise(
          prompt: 'เรียงโค้ดให้เพิ่ม XP แล้วแสดงผล',
          lines: ['let xp = 0;', 'xp += 10;', 'console.log(xp);'],
          explanation: 'ใช้ let เพราะค่า xp เปลี่ยน และต้องประกาศก่อนใช้งาน',
        ),
      ],
    ),
    Lesson(
      id: 'js-functions',
      title: 'ฟังก์ชันและเงื่อนไข',
      subtitle: 'if และ arrow function',
      icon: Icons.alt_route_rounded,
      exercises: [
        ChoiceExercise(
          prompt: 'JavaScript ใช้อะไรครอบบล็อกของ if?',
          options: [
            'วงเล็บปีกกา { }',
            'การย่อหน้าอย่างเดียว',
            'คำว่า end',
            'วงเล็บเหลี่ยม [ ]',
          ],
          answer: 0,
          explanation: 'JavaScript ใช้ { } กำหนดบล็อก',
        ),
        FillExercise(
          prompt: 'เติมเครื่องหมายเปรียบเทียบที่เทียบทั้งค่าและชนิดข้อมูล',
          code: 'if (msg ____ "!ping") {\n  console.log("pong");\n}',
          options: ['===', '=', '=>', '!='],
          answer: '===',
          explanation: '=== เปรียบเทียบแบบเข้มงวด ทั้งค่าและชนิดข้อมูล',
        ),
        ChoiceExercise(
          prompt: 'greet("Bot") คืนค่าอะไร?',
          code: 'const greet = (name) => `Hi \${name}`;',
          options: ['Hi Bot', 'Hi name', 'undefined', 'greet'],
          answer: 0,
          explanation:
              'arrow function แบบบรรทัดเดียวคืนค่าจากนิพจน์โดยอัตโนมัติ',
        ),
        ArrangeExercise(
          prompt: 'เรียงโค้ดฟังก์ชันตอบ pong',
          lines: [
            'function reply(msg) {',
            '  if (msg === "!ping") return "pong";',
            '  return "unknown";',
            '}',
          ],
          explanation: 'ฟังก์ชันเปิดด้วย { และปิดด้วย } ที่บรรทัดสุดท้าย',
        ),
      ],
    ),
    Lesson(
      id: 'js-first-bot',
      title: 'บอทตัวแรก',
      subtitle: 'Client และ ClientReady',
      icon: Icons.smart_toy_rounded,
      exercises: [
        ChoiceExercise(
          prompt: 'ติดตั้ง discord.js ด้วยคำสั่งใด?',
          options: [
            'npm install discord.js',
            'pip install discord.js',
            'apt install discord',
            'git install discord.js',
          ],
          answer: 0,
          explanation: 'discord.js เป็นแพ็กเกจ Node.js ติดตั้งผ่าน npm',
        ),
        FillExercise(
          prompt: 'เติม intent ขั้นต่ำที่บอทต้องใช้',
          code: 'const client = new Client({\n  intents: [GatewayIntentBits.____],\n});',
          options: ['Guilds', 'Everything', 'Admin', 'Users'],
          answer: 'Guilds',
          explanation:
              'GatewayIntentBits.Guilds ให้บอทรู้ข้อมูลเซิร์ฟเวอร์ที่อยู่',
        ),
        ChoiceExercise(
          prompt: 'วิธีใช้ Token ที่ปลอดภัยที่สุดคือข้อใด?',
          options: [
            'client.login(process.env.DISCORD_TOKEN)',
            'client.login("ใส่ token ตรงนี้แล้ว push")',
            'console.log(token)',
            'ส่ง token ให้เพื่อนช่วยเก็บ',
          ],
          answer: 0,
          explanation:
              'อ่าน token จาก environment variable และอย่าเผยแพร่ในโค้ด',
        ),
        ArrangeExercise(
          prompt: 'เรียงโค้ดให้บอทแจ้งเมื่อพร้อมใช้งาน',
          lines: [
            'const client = new Client({ intents: [GatewayIntentBits.Guilds] });',
            'client.once(Events.ClientReady, (c) => {',
            '  console.log(`Ready as \${c.user.tag}`);',
            '});',
            'client.login(process.env.DISCORD_TOKEN);',
          ],
          explanation:
              'สร้าง client ผูก event แล้วจึง login เป็นขั้นตอนสุดท้าย',
        ),
      ],
    ),
    Lesson(
      id: 'js-slash',
      title: 'Slash Command',
      subtitle: 'ตอบคำสั่ง /ping',
      icon: Icons.terminal_rounded,
      exercises: [
        FillExercise(
          prompt: 'เติมชื่อ event ที่รับคำสั่ง slash',
          code:
              'client.on(Events.____, async (interaction) => {\n  // ...\n});',
          options: [
            'InteractionCreate',
            'MessageDelete',
            'ClientReady',
            'GuildCreate',
          ],
          answer: 'InteractionCreate',
          explanation:
              'slash command ส่งมาในรูป interaction ผ่าน InteractionCreate',
        ),
        ChoiceExercise(
          prompt: 'บรรทัดนี้ทำหน้าที่อะไร?',
          code: 'if (!interaction.isChatInputCommand()) return;',
          options: [
            'ข้าม interaction ที่ไม่ใช่ slash command',
            'ลบคำสั่งทั้งหมด',
            'ปิดบอท',
            'ส่งข้อความหาทุกคน',
          ],
          answer: 0,
          explanation:
              'interaction มีหลายแบบ เช่นปุ่ม จึงต้องกรองเฉพาะ slash command',
        ),
        ChoiceExercise(
          prompt: 'ใช้คำสั่งใดตอบกลับ interaction?',
          options: [
            'interaction.reply("Pong!")',
            'print("Pong!")',
            'ctx.send("Pong!")',
            'return "Pong!"',
          ],
          answer: 0,
          explanation: 'interaction.reply() ตอบกลับผู้ใช้ที่เรียกคำสั่ง',
        ),
        ArrangeExercise(
          prompt: 'เรียงโค้ดให้ตอบ /ping',
          lines: [
            'client.on(Events.InteractionCreate, async (interaction) => {',
            '  if (!interaction.isChatInputCommand()) return;',
            '  if (interaction.commandName === "ping") {',
            '    await interaction.reply("Pong!");',
            '  }',
            '});',
          ],
          explanation: 'กรอง interaction ก่อน เช็กชื่อคำสั่ง แล้วจึงตอบกลับ',
        ),
      ],
    ),
  ],
);
