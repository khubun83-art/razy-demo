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
      id: 'py-token',
      title: 'รับ Token ของบอท',
      subtitle: 'Developer Portal',
      icon: Icons.key_rounded,
      exercises: [
        ChoiceExercise(
          prompt: 'สร้างบอทใหม่ต้องเริ่มที่ไหน?',
          options: [
            'Discord Developer Portal',
            'หน้าตั้งค่าโปรไฟล์',
            'ห้องแชทของเซิร์ฟเวอร์',
            'เว็บ PyPI',
          ],
          answer: 0,
          explanation:
              'เข้า discord.com/developers/applications แล้วกด New Application',
        ),
        ChoiceExercise(
          prompt: 'ถ้า Token หลุดขึ้น GitHub ควรทำอย่างไร?',
          options: [
            'Reset Token ทันที แล้วใช้อันใหม่',
            'ลบไฟล์แล้วจบ',
            'เปลี่ยนชื่อบอท',
            'ไม่ต้องทำอะไร',
          ],
          answer: 0,
          explanation: 'ลบไฟล์ไม่พอ เพราะยังอยู่ในประวัติ Git การ reset ทำให้ Token เก่าใช้ไม่ได้',
        ),
        FillExercise(
          prompt: 'อ่าน Token จาก environment variable',
          code: 'token = os.environ["____"]',
          options: [
            'DISCORD_TOKEN',
            'PASSWORD_123',
            'BOT_NAME',
            'CLIENT_SECRET',
          ],
          answer: 'DISCORD_TOKEN',
          explanation: 'ชื่อตัวแปรต้องตรงกับที่ตั้งไว้ และห้ามใช้ Client Secret แทน Token',
        ),
        ArrangeExercise(
          prompt: 'เรียงขั้นตอนตั้งแต่สร้างบอทจนเข้าเซิร์ฟเวอร์',
          lines: [
            '1. New Application',
            '2. แท็บ Bot แล้วคัดลอก Token',
            '3. OAuth2 > URL Generator เลือก scope bot',
            '4. เปิดลิงก์ เลือกเซิร์ฟเวอร์ แล้ว Authorize',
          ],
          explanation: 'ต้องมีแอปก่อน จึงได้ Token และสร้างลิงก์เชิญ',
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
    Lesson(
      id: 'py-args',
      title: 'รับค่าจากคำสั่ง',
      subtitle: 'ctx และ argument',
      icon: Icons.input_rounded,
      exercises: [
        ChoiceExercise(
          prompt: 'พารามิเตอร์แรกของคำสั่งคืออะไร?',
          options: ['ctx', 'message', 'self_bot', 'token'],
          answer: 0,
          explanation: 'ทุกคำสั่งรับ ctx (Context) เป็นตัวแรก',
        ),
        FillExercise(
          prompt: 'ให้ Python แปลงค่าที่รับมาเป็นจำนวนเต็ม',
          code:
              'async def add(ctx, a: ____, b: int):\n    await ctx.send(a + b)',
          options: ['int', 'str', 'list', 'number'],
          answer: 'int',
          explanation: 'type hint ทำให้ discord.py แปลงข้อความเป็นตัวเลขให้',
        ),
        FillExercise(
          prompt: 'รับข้อความทั้งประโยครวมช่องว่าง',
          code: 'async def say(ctx, ____, text):\n    await ctx.send(text)',
          options: ['*', '&', 'all', '+'],
          answer: '*',
          explanation: 'เครื่องหมาย * ทำให้ text เก็บข้อความที่เหลือทั้งหมด',
        ),
        ArrangeExercise(
          prompt: 'เรียงคำสั่ง !add',
          lines: [
            '@bot.command()',
            'async def add(ctx, a: int, b: int):',
            '    await ctx.send(a + b)',
          ],
          explanation: 'decorator อยู่บนสุด ตามด้วยฟังก์ชัน',
        ),
      ],
    ),
    Lesson(
      id: 'py-events',
      title: 'เหตุการณ์ (Events)',
      subtitle: 'on_message และสมาชิกใหม่',
      icon: Icons.notifications_active_rounded,
      exercises: [
        FillExercise(
          prompt: 'กันบอทตอบข้อความของตัวเอง',
          code: 'if message.author == client.____:\n    return',
          options: ['user', 'me_id', 'bot', 'self'],
          answer: 'user',
          explanation: 'client.user คือบัญชีของบอทเอง ถ้าไม่กันอาจตอบวนไม่จบ',
        ),
        ChoiceExercise(
          prompt: 'อยากรู้ว่ามีสมาชิกใหม่เข้า ต้องเปิด intent ใด?',
          options: ['members', 'message_content', 'typing', 'voice_states'],
          answer: 0,
          explanation:
              'เปิดทั้ง intents.members และ Server Members Intent ใน Portal',
        ),
        ChoiceExercise(
          prompt: 'เหตุการณ์ใดทำงานเมื่อมีข้อความใหม่?',
          options: ['on_message', 'on_ready', 'on_member_join', 'on_chat'],
          answer: 0,
          explanation: 'on_message ได้รับ object message',
        ),
        ArrangeExercise(
          prompt: 'เรียงโค้ดต้อนรับสมาชิกใหม่',
          lines: [
            '@client.event',
            'async def on_member_join(member):',
            '    channel = member.guild.system_channel',
            '    if channel:',
            '        await channel.send(f"ยินดีต้อนรับ {member.mention}")',
          ],
          explanation: 'ต้องเช็กว่าเซิร์ฟเวอร์มี system channel ก่อนส่ง',
        ),
      ],
    ),
    Lesson(
      id: 'py-embed',
      title: 'ข้อความสวยด้วย Embed',
      subtitle: 'discord.Embed',
      icon: Icons.dashboard_customize_rounded,
      exercises: [
        FillExercise(
          prompt: 'สร้างการ์ดข้อความ',
          code: 'card = discord.____(title="โปรไฟล์")',
          options: ['Embed', 'Card', 'Box', 'Message'],
          answer: 'Embed',
          explanation: 'discord.Embed คือข้อความแบบการ์ด',
        ),
        ChoiceExercise(
          prompt: 'เพิ่มหัวข้อย่อยใน Embed ใช้เมธอดใด?',
          options: ['add_field', 'add_row', 'append', 'new_line'],
          answer: 0,
          explanation: 'add_field(name=..., value=...)',
        ),
        FillExercise(
          prompt: 'ส่ง Embed ไปที่ห้อง',
          code: 'await ctx.send(____=card)',
          options: ['embed', 'content', 'card', 'file'],
          answer: 'embed',
          explanation: 'ต้องส่งผ่านพารามิเตอร์ embed',
        ),
        ArrangeExercise(
          prompt: 'เรียงโค้ดส่ง Embed',
          lines: [
            'card = discord.Embed(title="XP")',
            'card.add_field(name="เลเวล", value="3")',
            'await ctx.send(embed=card)',
          ],
          explanation: 'สร้าง เติมข้อมูล แล้วส่ง',
        ),
      ],
    ),
    Lesson(
      id: 'py-slash',
      title: 'Slash Command',
      subtitle: 'app_commands',
      icon: Icons.bolt_rounded,
      exercises: [
        FillExercise(
          prompt: 'สร้างที่เก็บ slash command ให้ client',
          code: 'tree = app_commands.____(client)',
          options: ['CommandTree', 'SlashList', 'Router', 'Menu'],
          answer: 'CommandTree',
          explanation: 'CommandTree เก็บและลงทะเบียน slash command',
        ),
        ChoiceExercise(
          prompt: 'ต้องเรียกอะไรเพื่อให้ Discord รู้จักคำสั่งใหม่?',
          options: [
            'await tree.sync()',
            'await tree.save()',
            'print(tree)',
            'client.reload()',
          ],
          answer: 0,
          explanation: 'sync ส่งรายการคำสั่งขึ้น Discord ไม่ควรเรียกซ้ำบ่อยๆ',
        ),
        FillExercise(
          prompt: 'ตอบกลับ slash command',
          code: 'await interaction.response.____("Pong!")',
          options: ['send_message', 'send', 'reply_all', 'print'],
          answer: 'send_message',
          explanation: 'interaction ตอบครั้งแรกด้วย response.send_message',
        ),
        ArrangeExercise(
          prompt: 'เรียงโค้ดคำสั่ง /ping',
          lines: [
            '@tree.command(description="ทดสอบบอท")',
            'async def ping(interaction: discord.Interaction):',
            '    await interaction.response.send_message("Pong!")',
          ],
          explanation: 'ชื่อฟังก์ชันกลายเป็นชื่อคำสั่ง',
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
