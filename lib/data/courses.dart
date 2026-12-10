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
    Lesson(
      id: 'py-buttons',
      title: 'ปุ่มกด',
      subtitle: 'discord.ui.View',
      icon: Icons.smart_button_rounded,
      exercises: [
        FillExercise(
          prompt: r'ปุ่มต้องอยู่ในคลาสที่สืบทอดจากอะไร',
          code: r'class MyView(discord.ui.____):',
          options: [r'View', r'Button', r'Embed', r'Client'],
          answer: r'View',
          explanation: r'View คือกล่องที่เก็บปุ่มและเมนู',
        ),
        ChoiceExercise(
          prompt: r'ส่งปุ่มไปกับข้อความอย่างไร',
          options: [
            r'await ctx.send("กดสิ", view=MyView())',
            r'await ctx.send(MyView)',
            r'await ctx.button(MyView())',
            r'print(MyView())',
          ],
          answer: 0,
          explanation: r'ส่ง View ผ่านพารามิเตอร์ view',
        ),
        FillExercise(
          prompt: r'ตอบให้เห็นเฉพาะคนกด',
          code: r'await interaction.response.send_message("กดแล้ว", ____=True)',
          options: [r'ephemeral', r'private', r'hidden', r'secret'],
          answer: r'ephemeral',
          explanation: r'ephemeral คือข้อความที่เห็นคนเดียว',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดปุ่มทักทาย',
          lines: [
            r'class Hello(discord.ui.View):',
            r'    @discord.ui.button(label="ทักทาย")',
            r'    async def hi(self, interaction, button):',
            r'        await interaction.response.send_message("hi")',
          ],
          explanation: r'ตัวตกแต่ง button ทำให้ฟังก์ชันกลายเป็นปุ่ม',
        ),
      ],
    ),
    Lesson(
      id: 'py-roles',
      title: 'สมาชิกและยศ',
      subtitle: 'member และ role',
      icon: Icons.shield_rounded,
      exercises: [
        FillExercise(
          prompt: r'ให้ยศกับสมาชิก',
          code: r'await member.____(role)',
          options: [r'add_roles', r'give', r'set_role', r'append'],
          answer: r'add_roles',
          explanation: r'add_roles เพิ่มยศ ส่วน remove_roles เอาออก',
        ),
        ChoiceExercise(
          prompt: r'บอทให้ยศได้ต้องมีสิทธิ์อะไร',
          options: [
            r'Manage Roles',
            r'Send Messages',
            r'Read History',
            r'Speak',
          ],
          answer: 0,
          explanation: r'และยศของบอทต้องอยู่สูงกว่ายศที่จะให้',
        ),
        FillExercise(
          prompt: r'เปิด intent เพื่อรู้เรื่องสมาชิก',
          code: r'intents.____ = True',
          options: [r'members', r'users', r'people', r'roles'],
          answer: r'members',
          explanation:
              r'ต้องเปิด Server Members Intent ใน Developer Portal ด้วย',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดแจกยศเมื่อมีคนเข้าใหม่',
          lines: [
            r'@bot.event',
            r'async def on_member_join(member):',
            r'    role = discord.utils.get(member.guild.roles, name="ใหม่")',
            r'    await member.add_roles(role)',
          ],
          explanation: r'หา role จากชื่อก่อน แล้วค่อยให้',
        ),
      ],
    ),
    Lesson(
      id: 'py-tasks',
      title: 'งานตามเวลา',
      subtitle: 'ext.tasks',
      icon: Icons.schedule_rounded,
      exercises: [
        FillExercise(
          prompt: r'นำเข้าเครื่องมือทำงานซ้ำ',
          code: r'from discord.ext import ____',
          options: [r'tasks', r'timer', r'loop', r'clock'],
          answer: r'tasks',
          explanation: r'tasks อยู่ใน discord.ext',
        ),
        ChoiceExercise(
          prompt: r'@tasks.loop(minutes=10) ทำอะไร',
          options: [
            r'ทำงานซ้ำทุก 10 นาที',
            r'ทำครั้งเดียวหลัง 10 นาที',
            r'หยุดบอท 10 นาที',
            r'จำกัดคำสั่ง 10 ครั้ง',
          ],
          answer: 0,
          explanation: r'loop เรียกฟังก์ชันซ้ำตามช่วงเวลา',
        ),
        FillExercise(
          prompt: r'เริ่มให้งานทำงาน',
          code: r'remind.____()',
          options: [r'start', r'run', r'open', r'go'],
          answer: r'start',
          explanation: r'ต้องเรียก start มักเรียกตอนบอทพร้อม',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดงานตามเวลา',
          lines: [
            r'@tasks.loop(hours=1)',
            r'async def remind():',
            r'    channel = bot.get_channel(123)',
            r'    await channel.send("ครบชั่วโมง")',
          ],
          explanation: r'123 คือ ID ของช่อง ให้เปลี่ยนเป็นของคุณ',
        ),
      ],
    ),
    Lesson(
      id: 'py-errors',
      title: 'จัดการ Error',
      subtitle: 'try และ on_command_error',
      icon: Icons.bug_report_rounded,
      exercises: [
        FillExercise(
          prompt: r'ดักข้อผิดพลาด',
          code: r'''try:
    n = int(text)
____ ValueError:
    n = 0''',
          options: [r'except', r'catch', r'else', r'error'],
          answer: r'except',
          explanation: r'Python ใช้ except ไม่ใช่ catch',
        ),
        ChoiceExercise(
          prompt: r'event ไหนรับข้อผิดพลาดจากคำสั่ง prefix',
          options: [
            r'on_command_error',
            r'on_error_message',
            r'on_ready',
            r'on_crash',
          ],
          answer: 0,
          explanation: r'ได้ ctx และ error มาให้จัดการ',
        ),
        FillExercise(
          prompt: r'เช็กว่าเป็นคำสั่งที่ไม่มีอยู่',
          code: r'if isinstance(error, commands.____):',
          options: [
            r'CommandNotFound',
            r'MissingCommand',
            r'NoCommand',
            r'Unknown',
          ],
          answer: r'CommandNotFound',
          explanation: r'CommandNotFound คือพิมพ์คำสั่งที่บอทไม่มี',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดแจ้งเมื่อใส่ข้อมูลไม่ครบ',
          lines: [
            r'@bot.event',
            r'async def on_command_error(ctx, error):',
            r'    if isinstance(error, commands.MissingRequiredArgument):',
            r'        await ctx.send("ใส่ข้อมูลไม่ครบ")',
          ],
          explanation: r'บอกผู้ใช้ว่าผิดตรงไหน ดีกว่าเงียบ',
        ),
      ],
    ),
    Lesson(
      id: 'py-prefix-deep',
      title: 'Prefix เชิงลึก',
      subtitle: 'ชนิดข้อมูลและชื่อเล่น',
      icon: Icons.keyboard_rounded,
      exercises: [
        FillExercise(
          prompt: r'รับข้อความที่เหลือทั้งหมดเป็นก้อนเดียว',
          code: r'async def say(ctx, ____, text):',
          options: [r'*', r'&', r'all', r'...'],
          answer: r'*',
          explanation: r'พารามิเตอร์หลัง * รับข้อความที่เหลือรวมช่องว่าง',
        ),
        FillExercise(
          prompt: r'ให้แปลงเป็นตัวเลขอัตโนมัติ',
          code: r'async def add(ctx, a: ____, b: int):',
          options: [r'int', r'number', r'str', r'num'],
          answer: r'int',
          explanation: r'เขียนชนิดไว้ discord.py จะแปลงให้',
        ),
        FillExercise(
          prompt: r'ตั้งชื่อเรียกอื่นของคำสั่ง',
          code: r'@bot.command(____=["p"])',
          options: [r'aliases', r'names', r'short', r'alt'],
          answer: r'aliases',
          explanation: r'พิมพ์ !p ได้เหมือน !ping',
        ),
        ChoiceExercise(
          prompt: r'async def info(ctx, member: discord.Member = None) ถ้าพิมพ์ !info เฉยๆ member คืออะไร',
          options: [r'None', r'คนพิมพ์', r'บอท', r'error'],
          answer: 0,
          explanation: r'ค่าเริ่มต้นคือ None จึงมักใช้ member or ctx.author',
        ),
      ],
    ),
    Lesson(
      id: 'py-checks',
      title: 'สิทธิ์และ Cooldown',
      subtitle: 'กันใช้คำสั่งผิดคน',
      icon: Icons.lock_rounded,
      exercises: [
        FillExercise(
          prompt: r'ให้เฉพาะคนที่จัดการข้อความได้',
          code: r'@commands.has_permissions(____=True)',
          options: [r'manage_messages', r'admin_only', r'delete', r'mod'],
          answer: r'manage_messages',
          explanation: r'เช็กสิทธิ์ของคนพิมพ์',
        ),
        FillExercise(
          prompt: r'ลบข้อความหลายอัน',
          code: r'await ctx.channel.____(limit=5)',
          options: [r'purge', r'clear', r'delete_all', r'remove'],
          answer: r'purge',
          explanation: r'purge ลบข้อความล่าสุดตามจำนวน',
        ),
        ChoiceExercise(
          prompt: r'@commands.cooldown(1, 10, commands.BucketType.user) แปลว่า',
          options: [
            r'คนละ 1 ครั้ง ต่อ 10 วินาที',
            r'10 ครั้งต่อวินาที',
            r'บอทหยุด 10 วินาที',
            r'ใช้ได้ 10 คน',
          ],
          answer: 0,
          explanation: r'เลขแรกคือจำนวนครั้ง เลขที่สองคือวินาที',
        ),
        ArrangeExercise(
          prompt: r'เรียงคำสั่งลบข้อความที่เช็กสิทธิ์',
          lines: [
            r'@bot.command()',
            r'@commands.has_permissions(manage_messages=True)',
            r'async def clear(ctx, amount: int):',
            r'    await ctx.channel.purge(limit=amount + 1)',
          ],
          explanation: r'+1 เพื่อลบข้อความคำสั่งด้วย',
        ),
      ],
    ),
    Lesson(
      id: 'py-cogs',
      title: 'Cogs',
      subtitle: 'แยกคำสั่งเป็นหมวด',
      icon: Icons.folder_rounded,
      exercises: [
        FillExercise(
          prompt: r'คลาสของหมวดคำสั่ง',
          code: r'class Fun(commands.____):',
          options: [r'Cog', r'Group', r'Module', r'Bot'],
          answer: r'Cog',
          explanation: r'Cog รวมคำสั่งและ event ที่เกี่ยวกัน',
        ),
        FillExercise(
          prompt: r'คำสั่งใน Cog',
          code: r'@commands.____()',
          options: [r'command', r'cmd', r'method', r'slash'],
          answer: r'command',
          explanation: r'ใน Cog ใช้ commands.command ไม่ใช่ bot.command',
        ),
        FillExercise(
          prompt: r'เพิ่ม Cog เข้าบอท',
          code: r'await bot.____(Fun())',
          options: [r'add_cog', r'load', r'register', r'add'],
          answer: r'add_cog',
          explanation: r'add_cog ต้อง await',
        ),
        ArrangeExercise(
          prompt: r'เรียง Cog ทอยลูกเต๋า',
          lines: [
            r'class Fun(commands.Cog):',
            r'    @commands.command()',
            r'    async def roll(self, ctx):',
            r'        await ctx.send(random.randint(1, 6))',
          ],
          explanation: r'เมธอดใน Cog มี self ก่อน ctx',
        ),
      ],
    ),
    Lesson(
      id: 'py-forms',
      title: 'เมนูและฟอร์ม',
      subtitle: 'Select และ Modal',
      icon: Icons.list_alt_rounded,
      exercises: [
        FillExercise(
          prompt: r'ฟอร์มกรอกข้อความ',
          code: r'class Report(discord.ui.____, title="แจ้งปัญหา"):',
          options: [r'Modal', r'Form', r'View', r'Dialog'],
          answer: r'Modal',
          explanation: r'Modal คือหน้าต่างให้กรอก',
        ),
        FillExercise(
          prompt: r'ช่องกรอกในฟอร์ม',
          code: r'detail = discord.ui.____(label="รายละเอียด")',
          options: [r'TextInput', r'Input', r'Field', r'Box'],
          answer: r'TextInput',
          explanation: r'TextInput คือช่องพิมพ์',
        ),
        ChoiceExercise(
          prompt: r'เปิด Modal จากอะไรได้',
          options: [
            r'interaction.response.send_modal',
            r'ctx.send_modal',
            r'message.modal',
            r'print',
          ],
          answer: 0,
          explanation: r'ต้องมี interaction เช่น จากปุ่มหรือ slash command',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดรับฟอร์ม',
          lines: [
            r'class Report(discord.ui.Modal, title="แจ้งปัญหา"):',
            r'    detail = discord.ui.TextInput(label="รายละเอียด")',
            r'    async def on_submit(self, interaction):',
            r'        await interaction.response.send_message("รับแล้ว")',
          ],
          explanation: r'on_submit ถูกเรียกเมื่อกดส่ง',
        ),
      ],
    ),
    Lesson(
      id: 'py-data',
      title: 'เก็บข้อมูลสมาชิก',
      subtitle: 'dict และไฟล์ JSON',
      icon: Icons.storage_rounded,
      exercises: [
        ChoiceExercise(
          prompt: r'จะเก็บคะแนนของสมาชิกแต่ละคน ควรใช้ชนิดข้อมูลไหน',
          options: [r'dict (ชื่อคู่ค่า)', r'int', r'bool', r'str'],
          answer: 0,
          explanation: r'dict เก็บเป็นคู่ เช่น รหัสสมาชิก → คะแนน',
        ),
        FillExercise(
          prompt: r'เพิ่มคะแนนทีละ 1 ถ้ายังไม่มีให้เริ่มที่ 0',
          code: r'scores["123"] = scores.____("123", 0) + 1',
          options: [r'get', r'add', r'find', r'read'],
          answer: r'get',
          explanation: r'get(คีย์, ค่าเริ่มต้น) ไม่พังถ้ายังไม่มีคีย์นั้น',
        ),
        ChoiceExercise(
          prompt: r'ทำไมต้องใช้ str(member.id) เป็นคีย์ตอนเก็บลงไฟล์ JSON',
          options: [
            r'คีย์ใน JSON ต้องเป็นข้อความ',
            r'เพื่อให้ไฟล์เล็กลง',
            r'เพราะ id เป็นความลับ',
            r'ไม่จำเป็นเลย',
          ],
          answer: 0,
          explanation:
              r'ถ้าใช้ตัวเลขเป็นคีย์ ตอนอ่านกลับมาจะกลายเป็นข้อความอยู่ดี',
        ),
        ChoiceExercise(
          prompt: r'ฟังก์ชันไหนบันทึก dict ลงไฟล์ JSON',
          options: [
            r'json.dump(data, f)',
            r'print(data)',
            r'f.save(data)',
            r'str(data)',
          ],
          answer: 0,
          explanation: r'json.dump เขียนข้อมูลลงไฟล์ที่เปิดไว้',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดบันทึกคะแนนลงไฟล์',
          lines: [
            r'import json',
            r'with open("scores.json", "w") as f:',
            r'    json.dump(scores, f)',
          ],
          explanation: r'with open(...) ปิดไฟล์ให้เองเมื่อเขียนเสร็จ',
        ),
      ],
    ),
    Lesson(
      id: 'py-project-welcome',
      title: 'โปรเจกต์: บอทต้อนรับ',
      subtitle: 'ทักสมาชิกใหม่',
      icon: Icons.waving_hand_rounded,
      exercises: [
        ChoiceExercise(
          prompt: r'บอทจะเห็นสมาชิกใหม่ ต้องเปิดอะไรใน Developer Portal',
          options: [
            r'Server Members Intent',
            r'Presence Intent',
            r'Public Bot',
            r'OAuth2 Code Grant',
          ],
          answer: 0,
          explanation: r'เปิดที่หน้า Bot แล้วกด Save ด้วย',
        ),
        FillExercise(
          prompt: r'เปิดสิทธิ์รับข้อมูลสมาชิกในโค้ด',
          code: r'intents.____ = True',
          options: [r'members', r'message_content', r'guilds', r'voice_states'],
          answer: r'members',
          explanation: r'ต้องเปิดทั้งในโค้ดและใน Developer Portal',
        ),
        FillExercise(
          prompt: r'ฟังก์ชันที่ทำงานเมื่อมีสมาชิกเข้าเซิร์ฟเวอร์',
          code: r'async def ____(member):',
          options: [
            r'on_member_join',
            r'on_join',
            r'on_ready',
            r'on_member_add',
          ],
          answer: r'on_member_join',
          explanation: r'discord.py เรียกชื่อนี้เมื่อมีคนใหม่เข้ามา',
        ),
        ChoiceExercise(
          prompt: r'หาห้องระบบของเซิร์ฟเวอร์จาก member ใช้อะไร',
          options: [
            r'member.guild.system_channel',
            r'member.channel',
            r'bot.channel',
            r'member.system',
          ],
          answer: 0,
          explanation: r'system_channel คือห้องที่ Discord ใช้ประกาศคนเข้าใหม่ (อาจเป็น None ถ้าไม่ได้ตั้งไว้)',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดทักสมาชิกใหม่',
          lines: [
            r'@bot.event',
            r'async def on_member_join(member):',
            r'    channel = member.guild.system_channel',
            r'    await channel.send(f"ยินดีต้อนรับ {member.mention}")',
          ],
          explanation: r'f-string ใส่ค่าตัวแปรในข้อความด้วย { }',
        ),
      ],
    ),
    Lesson(
      id: 'py-project-levels',
      title: 'โปรเจกต์: บอทเลเวล',
      subtitle: 'XP จากการพิมพ์',
      icon: Icons.trending_up_rounded,
      exercises: [
        FillExercise(
          prompt: r'บอทไม่ควรให้ XP กับข้อความของบอทด้วยกัน',
          code:
              r'if message.author.____:'
              '\n'
              r'    return',
          options: [r'bot', r'is_bot', r'robot', r'system'],
          answer: r'bot',
          explanation: r'message.author.bot เป็นจริงถ้าผู้ส่งเป็นบอท',
        ),
        ChoiceExercise(
          prompt: r'ทุก 100 XP ขึ้น 1 เลเวล (เริ่มที่เลเวล 1) คำนวณอย่างไร',
          options: [r'xp // 100 + 1', r'xp / 100', r'xp % 100', r'xp * 100'],
          answer: 0,
          explanation:
              r'// หารแล้วตัดทศนิยมทิ้ง เช่น 250 // 100 = 2 จึงเป็นเลเวล 3',
        ),
        ChoiceExercise(
          prompt: r'ถ้าเขียน on_message แล้วลืมเรียก bot.process_commands(message) จะเกิดอะไร',
          options: [
            r'คำสั่ง ! ของบอทใช้ไม่ได้',
            r'บอทปิดตัวเอง',
            r'ได้ XP สองเท่า',
            r'ไม่มีอะไรเกิดขึ้น',
          ],
          answer: 0,
          explanation:
              r'on_message แทนที่ตัวจัดการคำสั่งเดิม จึงต้องส่งต่อให้เอง',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดให้ XP ทุกข้อความ',
          lines: [
            r'@bot.event',
            r'async def on_message(message):',
            r'    if message.author.bot:',
            r'        return',
            r'    xp[message.author.id] = xp.get(message.author.id, 0) + 5',
            r'    await bot.process_commands(message)',
          ],
          explanation: r'ข้ามบอทก่อน แล้วเพิ่ม XP และส่งต่อให้คำสั่งทำงานต่อ',
        ),
      ],
    ),
    Lesson(
      id: 'py-project-game',
      title: 'โปรเจกต์: เกมทายเลข',
      subtitle: 'random และคำสั่ง guess',
      icon: Icons.casino_rounded,
      exercises: [
        FillExercise(
          prompt: r'โมดูลสำหรับสุ่มตัวเลข',
          code: r'import ____',
          options: [r'random', r'math', r'dice', r'numbers'],
          answer: r'random',
          explanation: r'random.randint(1, 10) สุ่มจำนวนเต็ม 1 ถึง 10 (รวม 10)',
        ),
        ChoiceExercise(
          prompt: r'ควรสุ่มเลขลับไว้ที่ไหน เพื่อไม่ให้เปลี่ยนทุกครั้งที่ทาย',
          options: [
            r'ตัวแปรนอกฟังก์ชันคำสั่ง ตอนเริ่มเกม',
            r'ในฟังก์ชัน guess ทุกครั้ง',
            r'ใน on_ready เท่านั้น แล้วลบทิ้ง',
            r'ไม่ต้องเก็บ',
          ],
          answer: 0,
          explanation: r'ถ้าสุ่มใหม่ในทุกคำสั่ง ก็ไม่มีทางทายถูกอย่างแน่นอน',
        ),
        FillExercise(
          prompt: r'รับเลขที่ผู้เล่นทายเป็นจำนวนเต็ม',
          code: r'async def guess(ctx, number: ____):',
          options: [r'int', r'str', r'number', r'float'],
          answer: r'int',
          explanation:
              r'ใส่ชนิดไว้ discord.py จะแปลงให้ และแจ้ง error ถ้าไม่ใช่ตัวเลข',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดตรวจคำตอบ',
          lines: [
            r'@bot.command()',
            r'async def guess(ctx, number: int):',
            r'    if number == secret:',
            r'        await ctx.send("ถูกต้อง!")',
            r'    else:',
            r'        await ctx.send("ผิด ลองใหม่")',
          ],
          explanation: r'ส่งผลทั้งสองกรณี ผู้เล่นจะได้รู้ว่าทายผิดหรือถูก',
        ),
      ],
    ),
    Lesson(
      id: 'py-sqlite',
      title: 'ฐานข้อมูล SQLite',
      subtitle: 'เก็บคะแนนแบบไม่หาย',
      icon: Icons.dns_rounded,
      exercises: [
        ChoiceExercise(
          prompt: r'ทำไมฐานข้อมูลจึงเหมาะกว่าไฟล์ JSON เมื่อข้อมูลเยอะขึ้น',
          options: [
            r'แก้ทีละแถวได้ ไม่ต้องเขียนทั้งไฟล์ใหม่',
            r'ทำให้บอทออนไลน์ตลอด',
            r'ไม่ต้องใช้โค้ด',
            r'เก็บ token ให้ปลอดภัย',
          ],
          answer: 0,
          explanation:
              r'ฐานข้อมูลแก้เฉพาะแถวที่ต้องการ และลดโอกาสไฟล์เสียตอนเขียนค้าง',
        ),
        FillExercise(
          prompt: r'เปิด (หรือสร้าง) ไฟล์ฐานข้อมูล',
          code: r'db = sqlite3.____("bot.db")',
          options: [r'connect', r'open', r'load', r'create'],
          answer: r'connect',
          explanation: r'ถ้ายังไม่มีไฟล์ SQLite จะสร้างให้',
        ),
        FillExercise(
          prompt: r'สร้างตารางเฉพาะเมื่อยังไม่มี',
          code: r'CREATE TABLE IF NOT ____ scores (user_id INTEGER PRIMARY KEY, xp INTEGER)',
          options: [r'EXISTS', r'FOUND', r'HAS', r'MADE'],
          answer: r'EXISTS',
          explanation: r'IF NOT EXISTS ทำให้รันบอทซ้ำได้โดยไม่ error',
        ),
        ChoiceExercise(
          prompt: r'หลังเพิ่มหรือแก้ข้อมูล ต้องเรียกอะไรจึงจะบันทึกจริง',
          options: [
            r'db.commit()',
            r'db.save()',
            r'db.print()',
            r'ไม่ต้องทำอะไร',
          ],
          answer: 0,
          explanation: r'ถ้าไม่ commit การเปลี่ยนแปลงจะหายเมื่อปิด',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดเตรียมฐานข้อมูล',
          lines: [
            r'import sqlite3',
            r'db = sqlite3.connect("bot.db")',
            r'db.execute("CREATE TABLE IF NOT EXISTS s (id INTEGER PRIMARY KEY)")',
            r'db.commit()',
          ],
          explanation: r'นำเข้า เปิดไฟล์ สร้างตาราง แล้วบันทึก',
        ),
      ],
    ),
    Lesson(
      id: 'py-sqlite-safe',
      title: 'บันทึกและอ่านอย่างปลอดภัย',
      subtitle: 'พารามิเตอร์และ upsert',
      icon: Icons.shield_rounded,
      exercises: [
        ChoiceExercise(
          prompt: r'วิธีใส่ค่าจากผู้ใช้ลงใน SQL แบบไหนปลอดภัย',
          options: [
            r'ใช้ ? แล้วส่งค่าแยก',
            r'ต่อข้อความด้วย +',
            r'ใช้ f-string',
            r'พิมพ์ค่าลงไปตรง ๆ',
          ],
          answer: 0,
          explanation: r'การต่อข้อความเปิดช่องให้คนแทรกคำสั่ง SQL เข้ามา (SQL injection)',
        ),
        FillExercise(
          prompt: r'อ่านผลลัพธ์แถวเดียว',
          code: r'row = db.execute("SELECT xp FROM scores WHERE user_id = ?", (uid,)).____()',
          options: [r'fetchone', r'first', r'read', r'getrow'],
          answer: r'fetchone',
          explanation: r'ได้ tuple หรือ None ถ้าไม่พบ',
        ),
        ChoiceExercise(
          prompt: r'ทำไม (uid,) ต้องมีจุลภาค',
          options: [
            r'เพื่อให้เป็น tuple ที่มีสมาชิกตัวเดียว',
            r'เป็นการพิมพ์ผิด',
            r'ทำให้เร็วขึ้น',
            r'บังคับให้เป็นตัวเลข',
          ],
          answer: 0,
          explanation: r'(uid) เป็นแค่วงเล็บครอบค่า แต่ (uid,) เป็น tuple',
        ),
        FillExercise(
          prompt: r'เพิ่มแถวใหม่ ถ้ามีอยู่แล้วให้บวก XP',
          code: r'INSERT INTO scores VALUES (?, 5) ON ____(user_id) DO UPDATE SET xp = xp + 5',
          options: [r'CONFLICT', r'DUPLICATE', r'ERROR', r'EXISTS'],
          answer: r'CONFLICT',
          explanation: r'เรียกว่า upsert ทำได้ในคำสั่งเดียว',
        ),
        ArrangeExercise(
          prompt: r'เรียงฟังก์ชันเพิ่ม XP',
          lines: [
            r'def add_xp(uid):',
            r'    db.execute(',
            r'        "INSERT INTO scores VALUES (?, 5) "',
            r'        "ON CONFLICT(user_id) DO UPDATE SET xp = xp + 5",',
            r'        (uid,))',
            r'    db.commit()',
          ],
          explanation: r'ส่งค่าแยกด้วย ? แล้ว commit',
        ),
      ],
    ),
    Lesson(
      id: 'py-async',
      title: 'async และ await',
      subtitle: 'ทำให้บอทไม่ค้าง',
      icon: Icons.hourglass_top_rounded,
      exercises: [
        ChoiceExercise(
          prompt: r'ถ้าใช้ time.sleep(10) ในคำสั่งของบอท จะเกิดอะไร',
          options: [
            r'บอททั้งตัวค้าง 10 วินาที',
            r'เฉพาะคนที่สั่งต้องรอ',
            r'ไม่มีผล',
            r'บอทรีสตาร์ต',
          ],
          answer: 0,
          explanation: r'time.sleep หยุดทุกอย่าง ต้องใช้ await asyncio.sleep',
        ),
        FillExercise(
          prompt: r'รอแบบไม่ทำให้บอทค้าง',
          code: r'await asyncio.____(10)',
          options: [r'sleep', r'wait', r'pause', r'delay'],
          answer: r'sleep',
          explanation: r'ต้องมี await นำหน้าเสมอ',
        ),
        ChoiceExercise(
          prompt: r'Discord ให้เวลาตอบ slash command ครั้งแรกประมาณเท่าไร',
          options: [r'3 วินาที', r'30 วินาที', r'5 นาที', r'ไม่จำกัด'],
          answer: 0,
          explanation:
              r'ถ้างานนานกว่านั้น ให้ defer ก่อน แล้วค่อยส่งคำตอบทีหลัง',
        ),
        FillExercise(
          prompt: r'บอก Discord ว่ากำลังทำงานอยู่',
          code: r'await interaction.response.____()',
          options: [r'defer', r'wait', r'hold', r'typing'],
          answer: r'defer',
          explanation: r'หลัง defer ต้องส่งคำตอบด้วย interaction.followup.send',
        ),
        ArrangeExercise(
          prompt: r'เรียงคำสั่งที่ใช้เวลานาน',
          lines: [
            r'@bot.tree.command()',
            r'async def slow(interaction):',
            r'    await interaction.response.defer()',
            r'    await asyncio.sleep(10)',
            r'    await interaction.followup.send("เสร็จแล้ว")',
          ],
          explanation: r'defer ก่อน ทำงาน แล้วส่งผลทาง followup',
        ),
      ],
    ),
    Lesson(
      id: 'py-slash-pro',
      title: 'Slash Command เชิงลึก',
      subtitle: 'ตัวเลือก ชนิดข้อมูล สิทธิ์',
      icon: Icons.tune_rounded,
      exercises: [
        FillExercise(
          prompt: r'กำหนดชนิดของค่าที่รับให้ Discord ตรวจให้',
          code: r'async def add(interaction, amount: ____):',
          options: [r'int', r'str', r'number', r'any'],
          answer: r'int',
          explanation: r'ผู้ใช้จะกรอกได้เฉพาะจำนวนเต็ม',
        ),
        FillExercise(
          prompt: r'จำกัดช่วงตัวเลข 1 ถึง 100',
          code: r'amount: app_commands.____[int, 1, 100]',
          options: [r'Range', r'Limit', r'Between', r'Clamp'],
          answer: r'Range',
          explanation: r'Discord จะไม่ให้ส่งค่านอกช่วง',
        ),
        ChoiceExercise(
          prompt: r'อยากให้ผู้ใช้เลือกจากรายการที่กำหนดเท่านั้น ใช้อะไร',
          options: [
            r'@app_commands.choices',
            r'print รายการ',
            r'if อย่างเดียว',
            r'@bot.event',
          ],
          answer: 0,
          explanation: r'ตัวเลือกจะขึ้นเป็นรายการให้กดใน Discord',
        ),
        ChoiceExercise(
          prompt: r'หลังเพิ่ม slash command ใหม่ ต้องทำอะไรให้ Discord เห็น',
          options: [
            r'sync ด้วย bot.tree.sync()',
            r'เปลี่ยน token',
            r'ลบบอทแล้วเชิญใหม่ทุกครั้ง',
            r'ไม่ต้องทำอะไร',
          ],
          answer: 0,
          explanation: r'sync เมื่อคำสั่งเปลี่ยน ไม่ต้องทุกครั้งที่ on_ready เพราะ Discord จำกัดจำนวนครั้ง',
        ),
        ArrangeExercise(
          prompt: r'เรียงคำสั่งที่จำกัดเฉพาะแอดมิน',
          lines: [
            r'@bot.tree.command()',
            r'@app_commands.default_permissions(administrator=True)',
            r'async def reset(interaction):',
            r'    await interaction.response.send_message("รีเซ็ตแล้ว", ephemeral=True)',
          ],
          explanation: r'default_permissions ซ่อนคำสั่งจากคนที่ไม่มีสิทธิ์ (แอดมินเซิร์ฟเวอร์ปรับได้)',
        ),
      ],
    ),
    Lesson(
      id: 'py-mod',
      title: 'ดูแลเซิร์ฟเวอร์',
      subtitle: 'เตะ ปิดปาก ลบข้อความ',
      icon: Icons.gavel_rounded,
      exercises: [
        ChoiceExercise(
          prompt: r'ก่อนทำคำสั่งเตะสมาชิก ควรทำอะไรก่อน',
          options: [
            r'ตรวจว่าคนสั่งมีสิทธิ์จริง',
            r'ทำให้บอทเร็วขึ้น',
            r'ซ่อน token',
            r'ไม่จำเป็น',
          ],
          answer: 0,
          explanation: r'ถ้าไม่ตรวจ ใครก็สั่งเตะได้',
        ),
        FillExercise(
          prompt: r'ให้เฉพาะคนที่เตะสมาชิกได้ใช้คำสั่ง',
          code: r'@commands.has_permissions(____=True)',
          options: [r'kick_members', r'kick', r'admin', r'mod'],
          answer: r'kick_members',
          explanation: r'ชื่อสิทธิ์ต้องตรงกับของ Discord',
        ),
        FillExercise(
          prompt: r'ปิดปากสมาชิก 10 นาที',
          code: r'await member.timeout(datetime.timedelta(____=10))',
          options: [r'minutes', r'mins', r'time', r'm'],
          answer: r'minutes',
          explanation: r'ใช้ timedelta บอกระยะเวลา',
        ),
        FillExercise(
          prompt: r'ลบข้อความล่าสุดในห้อง',
          code: r'await ctx.channel.____(limit=10)',
          options: [r'purge', r'clear', r'remove', r'erase'],
          answer: r'purge',
          explanation: r'บอทต้องมีสิทธิ์ Manage Messages',
        ),
        ArrangeExercise(
          prompt: r'เรียงคำสั่งเตะ',
          lines: [
            r'@bot.command()',
            r'@commands.has_permissions(kick_members=True)',
            r'async def kick(ctx, member: discord.Member):',
            r'    await member.kick()',
            r'    await ctx.send("เตะแล้ว")',
          ],
          explanation: r'ตรวจสิทธิ์ก่อน แล้วค่อยทำ',
        ),
      ],
    ),
    Lesson(
      id: 'py-economy',
      title: 'ระบบเหรียญและคูลดาวน์',
      subtitle: 'คำสั่งรับเหรียญรายวัน',
      icon: Icons.savings_rounded,
      exercises: [
        ChoiceExercise(
          prompt: r'คูลดาวน์ของคำสั่งมีไว้ทำอะไร',
          options: [
            r'กันคนสั่งรัว ๆ',
            r'ทำให้บอทเย็นลง',
            r'เก็บเงินจริง',
            r'ปิดบอท',
          ],
          answer: 0,
          explanation: r'จำกัดว่าใช้ซ้ำได้เมื่อไร',
        ),
        FillExercise(
          prompt: r'ใช้ได้ 1 ครั้งต่อ 86400 วินาที แยกตามคน',
          code: r'@commands.cooldown(1, 86400, commands.BucketType.____)',
          options: [r'user', r'guild', r'channel', r'bot'],
          answer: r'user',
          explanation: r'BucketType.user นับแยกแต่ละคน',
        ),
        FillExercise(
          prompt: r'เพิ่มเหรียญให้คนสั่ง เริ่มจาก 0 ถ้ายังไม่มี',
          code: r'coins[uid] = coins.____(uid, 0) + 50',
          options: [r'get', r'find', r'read', r'take'],
          answer: r'get',
          explanation: r'get คืนค่าเริ่มต้นเมื่อไม่มีคีย์',
        ),
        ChoiceExercise(
          prompt:
              r'ถ้าเก็บเหรียญไว้ใน dict อย่างเดียว เมื่อบอทปิดจะเป็นอย่างไร',
          options: [
            r'ข้อมูลหาย ต้องบันทึกลงไฟล์หรือฐานข้อมูล',
            r'ยังอยู่ครบ',
            r'Discord เก็บให้',
            r'เหรียญเพิ่มเอง',
          ],
          answer: 0,
          explanation: r'หน่วยความจำหายเมื่อโปรแกรมจบ',
        ),
        ArrangeExercise(
          prompt: r'เรียงคำสั่ง daily',
          lines: [
            r'@bot.command()',
            r'@commands.cooldown(1, 86400, commands.BucketType.user)',
            r'async def daily(ctx):',
            r'    coins[ctx.author.id] = coins.get(ctx.author.id, 0) + 50',
            r'    await ctx.send("รับ 50 เหรียญ")',
          ],
          explanation: r'คูลดาวน์ เพิ่มเหรียญ แล้วตอบ',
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
    Lesson(
      id: 'js-commands',
      title: 'คำสั่ง Prefix',
      subtitle: '!ping ด้วย messageCreate',
      icon: Icons.terminal_rounded,
      exercises: [
        FillExercise(
          prompt: r'รับเหตุการณ์เมื่อมีข้อความใหม่',
          code: r'client.on(Events.____, async (message) => {});',
          options: [r'MessageCreate', r'NewMessage', r'Chat', r'Ready'],
          answer: r'MessageCreate',
          explanation: r'MessageCreate เกิดเมื่อมีข้อความใหม่',
        ),
        ChoiceExercise(
          prompt: r'ทำไมต้องเช็ก message.author.bot',
          options: [
            r'กันบอทตอบบอทวนไม่จบ',
            r'ให้บอทเร็วขึ้น',
            r'ลบข้อความบอท',
            r'เปิด intent',
          ],
          answer: 0,
          explanation: r'ถ้าไม่เช็ก บอทอาจตอบตัวเองซ้ำๆ',
        ),
        FillExercise(
          prompt: r'ตอบกลับข้อความ',
          code: r'await message.____("pong");',
          options: [r'reply', r'answer', r'print', r'respond'],
          answer: r'reply',
          explanation: r'reply ตอบกลับคนส่ง',
        ),
        ArrangeExercise(
          prompt: r'เรียงคำสั่ง !ping',
          lines: [
            r'client.on(Events.MessageCreate, async (message) => {',
            r'  if (message.content === "!ping") {',
            r'    await message.reply("pong");',
            r'  }',
            r'});',
          ],
          explanation: r'เช็กข้อความก่อนแล้วค่อยตอบ',
        ),
      ],
    ),
    Lesson(
      id: 'js-events',
      title: 'Events',
      subtitle: 'เหตุการณ์ของบอท',
      icon: Icons.notifications_rounded,
      exercises: [
        FillExercise(
          prompt: r'event ที่เกิดเมื่อบอทออนไลน์',
          code: r'client.once(Events.____, () => {});',
          options: [r'ClientReady', r'Online', r'Start', r'Login'],
          answer: r'ClientReady',
          explanation: r'ClientReady เกิดครั้งเดียวตอนพร้อม',
        ),
        ChoiceExercise(
          prompt: r'client.once ต่างจาก client.on อย่างไร',
          options: [
            r'once ทำครั้งเดียว',
            r'once เร็วกว่า',
            r'on ใช้ไม่ได้',
            r'ไม่ต่างกัน',
          ],
          answer: 0,
          explanation: r'on ทำทุกครั้งที่เกิดเหตุการณ์',
        ),
        FillExercise(
          prompt: r'รับสมาชิกใหม่',
          code: r'client.on(Events.____, (member) => {});',
          options: [r'GuildMemberAdd', r'MemberJoin', r'NewUser', r'Welcome'],
          answer: r'GuildMemberAdd',
          explanation: r'ต้องเปิด intent GuildMembers ด้วย',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดต้อนรับสมาชิก',
          lines: [
            r'client.on(Events.GuildMemberAdd, async (member) => {',
            r'  const channel = member.guild.systemChannel;',
            r'  await channel?.send(`ยินดีต้อนรับ ${member}`);',
            r'});',
          ],
          explanation: r'?. กันพังเมื่อไม่มีช่องระบบ',
        ),
      ],
    ),
    Lesson(
      id: 'js-embed',
      title: 'Embed',
      subtitle: 'การ์ดข้อความ',
      icon: Icons.dashboard_rounded,
      exercises: [
        FillExercise(
          prompt: r'คลาสสร้าง Embed',
          code: r'const embed = new ____Builder();',
          options: [r'Embed', r'Card', r'Box', r'Message'],
          answer: r'Embed',
          explanation: r'EmbedBuilder สร้างการ์ดข้อความ',
        ),
        FillExercise(
          prompt: r'ใส่หัวข้อ',
          code: r'embed.____("razybot");',
          options: [r'setTitle', r'title', r'addTitle', r'name'],
          answer: r'setTitle',
          explanation: r'เมธอดของ builder ขึ้นต้นด้วย set หรือ add',
        ),
        ChoiceExercise(
          prompt: r'ส่ง embed อย่างไร',
          options: [
            r'await channel.send({ embeds: [embed] })',
            r'await channel.send(embed.text)',
            r'channel.embed = embed',
            r'console.log(embed)',
          ],
          answer: 0,
          explanation: r'embeds เป็นอาร์เรย์',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดสร้างและส่ง Embed',
          lines: [
            r'const embed = new EmbedBuilder()',
            r'  .setTitle("razybot")',
            r'  .setDescription("บอทของฉัน");',
            r'await message.channel.send({ embeds: [embed] });',
          ],
          explanation: r'ต่อเมธอดกันได้',
        ),
      ],
    ),
    Lesson(
      id: 'js-buttons',
      title: 'ปุ่มกด',
      subtitle: 'ButtonBuilder',
      icon: Icons.smart_button_rounded,
      exercises: [
        FillExercise(
          prompt: r'ปุ่มต้องใส่ในแถว',
          code: r'const row = new ____Builder().addComponents(button);',
          options: [r'ActionRow', r'Line', r'View', r'Group'],
          answer: r'ActionRow',
          explanation: r'ActionRow คือแถวของปุ่ม',
        ),
        FillExercise(
          prompt: r'ตั้งรหัสให้ปุ่ม',
          code: r'new ButtonBuilder().____("hi")',
          options: [r'setCustomId', r'setName', r'id', r'setKey'],
          answer: r'setCustomId',
          explanation: r'customId ใช้บอกว่ากดปุ่มไหน',
        ),
        ChoiceExercise(
          prompt: r'เช็กว่าการกดเป็นปุ่มด้วยอะไร',
          options: [
            r'interaction.isButton()',
            r'interaction.pressed',
            r'message.button',
            r'client.isClick()',
          ],
          answer: 0,
          explanation: r'InteractionCreate รับได้หลายชนิด จึงต้องเช็ก',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดตอบเมื่อกดปุ่ม',
          lines: [
            r'client.on(Events.InteractionCreate, async (interaction) => {',
            r'  if (!interaction.isButton()) return;',
            r'  await interaction.reply("กดแล้ว!");',
            r'});',
          ],
          explanation: r'กรองก่อนแล้วค่อยตอบ',
        ),
      ],
    ),
    Lesson(
      id: 'js-roles',
      title: 'สมาชิกและยศ',
      subtitle: 'member.roles',
      icon: Icons.shield_rounded,
      exercises: [
        FillExercise(
          prompt: r'ให้ยศกับสมาชิก',
          code: r'await member.roles.____(role);',
          options: [r'add', r'give', r'push', r'set_role'],
          answer: r'add',
          explanation: r'roles.add ให้ยศ ส่วน roles.remove ถอดยศ',
        ),
        FillExercise(
          prompt: r'หายศจากชื่อ',
          code: r'guild.roles.cache.____((r) => r.name === "ใหม่");',
          options: [r'find', r'search', r'get_name', r'look'],
          answer: r'find',
          explanation: r'cache เป็น Collection ใช้ find ได้',
        ),
        ChoiceExercise(
          prompt: r'บอทให้ยศได้ต้องมีสิทธิ์อะไร',
          options: [
            r'Manage Roles',
            r'Send Messages',
            r'Speak',
            r'Read History',
          ],
          answer: 0,
          explanation: r'และยศของบอทต้องอยู่สูงกว่า',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดให้ยศคนเข้าใหม่',
          lines: [
            r'client.on(Events.GuildMemberAdd, async (member) => {',
            r'  const role = member.guild.roles.cache.find((r) => r.name === "ใหม่");',
            r'  if (role) await member.roles.add(role);',
            r'});',
          ],
          explanation: r'เช็กว่าหายศเจอก่อนให้',
        ),
      ],
    ),
    Lesson(
      id: 'js-tasks',
      title: 'งานตามเวลา',
      subtitle: 'setInterval',
      icon: Icons.schedule_rounded,
      exercises: [
        FillExercise(
          prompt: r'ทำงานซ้ำตามเวลา',
          code: r'____(() => console.log("ครบ"), 60000);',
          options: [r'setInterval', r'setTimeout', r'repeat', r'loop'],
          answer: r'setInterval',
          explanation: r'setTimeout ทำครั้งเดียว setInterval ทำซ้ำ',
        ),
        ChoiceExercise(
          prompt: r'60000 ในที่นี้คือ',
          options: [
            r'1 นาที (มิลลิวินาที)',
            r'60000 วินาที',
            r'1 ชั่วโมง',
            r'60000 ครั้ง',
          ],
          answer: 0,
          explanation: r'หน่วยเป็นมิลลิวินาที',
        ),
        FillExercise(
          prompt: r'หยุดงานที่ตั้งไว้',
          code: r'____(timer);',
          options: [r'clearInterval', r'stop', r'cancel', r'removeTimer'],
          answer: r'clearInterval',
          explanation: r'เก็บค่าจาก setInterval ไว้เพื่อหยุด',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดส่งข้อความทุกชั่วโมง',
          lines: [
            r'client.once(Events.ClientReady, () => {',
            r'  setInterval(async () => {',
            r'    const channel = await client.channels.fetch("123");',
            r'    await channel.send("ครบชั่วโมง");',
            r'  }, 3600000);',
            r'});',
          ],
          explanation: r'เริ่มงานหลังบอทพร้อม',
        ),
      ],
    ),
    Lesson(
      id: 'js-errors',
      title: 'จัดการ Error',
      subtitle: 'try และ catch',
      icon: Icons.bug_report_rounded,
      exercises: [
        FillExercise(
          prompt: r'ดักข้อผิดพลาด',
          code: r'''try {
  await message.delete();
} ____ (error) {}''',
          options: [r'catch', r'except', r'else', r'error'],
          answer: r'catch',
          explanation: r'JavaScript ใช้ catch',
        ),
        ChoiceExercise(
          prompt: r'ทำไมต้อง await ใน try',
          options: [
            r'ไม่งั้น catch จับ error ของ promise ไม่ได้',
            r'ให้โค้ดสั้นลง',
            r'บังคับใช้ intent',
            r'ทำให้บอทเร็วขึ้น',
          ],
          answer: 0,
          explanation: r'ถ้าไม่ await error จะหลุดออกไป',
        ),
        FillExercise(
          prompt: r'รับ error ของ client',
          code: r'client.on(Events.____, console.error);',
          options: [r'Error', r'Crash', r'Fail', r'Bug'],
          answer: r'Error',
          explanation: r'ไม่ดักไว้ โปรแกรมอาจหยุด',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดลบข้อความแบบปลอดภัย',
          lines: [
            r'try {',
            r'  await message.delete();',
            r'} catch (error) {',
            r'  console.error("ลบไม่ได้", error);',
            r'}',
          ],
          explanation: r'เช่น บอทไม่มีสิทธิ์ Manage Messages',
        ),
      ],
    ),
    Lesson(
      id: 'js-forms',
      title: 'เมนูและฟอร์ม',
      subtitle: 'Select และ Modal',
      icon: Icons.list_alt_rounded,
      exercises: [
        FillExercise(
          prompt: r'สร้างเมนูเลือกแบบข้อความ',
          code:
              r'new ____()'
              '\n'
              r'  .setCustomId("color")',
          options: [
            r'StringSelectMenuBuilder',
            r'SelectBuilder',
            r'MenuBuilder',
            r'DropdownBuilder',
          ],
          answer: r'StringSelectMenuBuilder',
          explanation: r'เมนูต้องใส่ใน ActionRowBuilder เหมือนปุ่ม',
        ),
        ChoiceExercise(
          prompt: r'อ่านสิ่งที่ผู้ใช้เลือกจากเมนูได้จากอะไร',
          options: [
            r'interaction.values[0]',
            r'interaction.select',
            r'interaction.content',
            r'interaction.option',
          ],
          answer: 0,
          explanation: r'values คืนรายการค่าที่เลือก (ต้องเช็ก interaction.isStringSelectMenu() ก่อน)',
        ),
        FillExercise(
          prompt: r'เปิดฟอร์มให้กรอกข้อมูล',
          code: r'await interaction.____(modal);',
          options: [r'showModal', r'reply', r'openForm', r'send'],
          answer: r'showModal',
          explanation:
              r'showModal ใช้ได้กับ interaction เช่นจากปุ่มหรือ slash command',
        ),
        ChoiceExercise(
          prompt: r'อ่านข้อความที่ผู้ใช้กรอกในฟอร์ม ใช้อะไร',
          options: [
            r'interaction.fields.getTextInputValue("detail")',
            r'interaction.value',
            r'modal.text',
            r'interaction.content',
          ],
          answer: 0,
          explanation: r'ใช้ได้เมื่อ interaction.isModalSubmit() เป็นจริง และ "detail" คือ customId ของช่องกรอก',
        ),
      ],
    ),
    Lesson(
      id: 'js-data',
      title: 'เก็บข้อมูลสมาชิก',
      subtitle: 'object และไฟล์ JSON',
      icon: Icons.storage_rounded,
      exercises: [
        ChoiceExercise(
          prompt: r'จะเก็บคะแนนของสมาชิกแต่ละคน ควรใช้อะไร',
          options: [
            r'object ที่มีรหัสสมาชิกเป็นคีย์',
            r'ตัวเลขตัวเดียว',
            r'boolean',
            r'ไม่ต้องเก็บ',
          ],
          answer: 0,
          explanation: r'เช่น { "123": 10, "456": 3 }',
        ),
        FillExercise(
          prompt: r'เพิ่มคะแนน ถ้ายังไม่มีให้เริ่มที่ 0',
          code: r'scores["123"] = (scores["123"] ____ 0) + 1;',
          options: [r'??', r'&&', r'==', r'=>'],
          answer: r'??',
          explanation: r'a ?? b ใช้ b เมื่อ a เป็น undefined หรือ null',
        ),
        ChoiceExercise(
          prompt: r'แปลง object เป็นข้อความเพื่อเขียนลงไฟล์ ใช้อะไร',
          options: [
            r'JSON.stringify(scores)',
            r'JSON.parse(scores)',
            r'String.json(scores)',
            r'scores.toFile()',
          ],
          answer: 0,
          explanation: r'JSON.parse ทำย้อนกลับ คือแปลงข้อความเป็น object',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดบันทึกและอ่านไฟล์',
          lines: [
            r'const fs = require("node:fs");',
            r'fs.writeFileSync("scores.json", JSON.stringify(scores));',
            r'const data = JSON.parse(fs.readFileSync("scores.json", "utf8"));',
          ],
          explanation: r'เขียนเป็นข้อความ แล้วอ่านกลับมาแปลงเป็น object',
        ),
      ],
    ),
    Lesson(
      id: 'js-project-welcome',
      title: 'โปรเจกต์: บอทต้อนรับ',
      subtitle: 'ทักสมาชิกใหม่',
      icon: Icons.waving_hand_rounded,
      exercises: [
        ChoiceExercise(
          prompt: r'บอทจะเห็นสมาชิกใหม่ ต้องเปิดอะไรใน Developer Portal',
          options: [
            r'Server Members Intent',
            r'Presence Intent',
            r'Public Bot',
            r'Message Content Intent',
          ],
          answer: 0,
          explanation: r'เปิดที่หน้า Bot แล้วกด Save ด้วย',
        ),
        FillExercise(
          prompt: r'ขอสิทธิ์รับข้อมูลสมาชิกในโค้ด',
          code: r'intents: [GatewayIntentBits.____]',
          options: [r'GuildMembers', r'Members', r'GuildUsers', r'Guilds'],
          answer: r'GuildMembers',
          explanation: r'ต้องเปิดทั้งในโค้ดและใน Developer Portal',
        ),
        FillExercise(
          prompt: r'event ที่ทำงานเมื่อมีสมาชิกเข้าเซิร์ฟเวอร์',
          code: r'client.on(Events.____, async (member) => {',
          options: [
            r'GuildMemberAdd',
            r'MemberJoin',
            r'UserJoin',
            r'ClientReady',
          ],
          answer: r'GuildMemberAdd',
          explanation: r'ส่ง member ที่เพิ่งเข้ามาให้ฟังก์ชัน',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดทักสมาชิกใหม่',
          lines: [
            r'client.on(Events.GuildMemberAdd, async (member) => {',
            r'  const channel = member.guild.systemChannel;',
            r'  if (channel) await channel.send(`ยินดีต้อนรับ ${member}`);',
            r'});',
          ],
          explanation: r'systemChannel อาจเป็น null จึงเช็กก่อนส่ง และ ${member} จะกลายเป็นการแท็กชื่อ',
        ),
      ],
    ),
    Lesson(
      id: 'js-project-levels',
      title: 'โปรเจกต์: บอทเลเวล',
      subtitle: 'XP จากการพิมพ์',
      icon: Icons.trending_up_rounded,
      exercises: [
        ChoiceExercise(
          prompt: r'อ่านข้อความของสมาชิกได้ ต้องเปิดอะไรเพิ่ม',
          options: [
            r'Message Content Intent',
            r'Server Members Intent',
            r'Presence Intent',
            r'ไม่ต้องเปิดอะไร',
          ],
          answer: 0,
          explanation: r'เปิดใน Developer Portal และใส่ GatewayIntentBits.MessageContent ในโค้ด',
        ),
        FillExercise(
          prompt: r'ข้ามข้อความที่ส่งโดยบอท',
          code: r'if (message.author.____) return;',
          options: [r'bot', r'isBot', r'robot', r'system'],
          answer: r'bot',
          explanation: r'ไม่งั้นบอทอาจให้ XP กันเองไม่จบ',
        ),
        ChoiceExercise(
          prompt: r'ทุก 100 XP ขึ้น 1 เลเวล (เริ่มที่เลเวล 1) คำนวณอย่างไร',
          options: [
            r'Math.floor(xp / 100) + 1',
            r'xp / 100',
            r'xp % 100',
            r'xp * 100',
          ],
          answer: 0,
          explanation: r'Math.floor ตัดทศนิยมทิ้ง เช่น 250 / 100 = 2.5 → 2 จึงเป็นเลเวล 3',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดให้ XP ทุกข้อความ',
          lines: [
            r'client.on(Events.MessageCreate, (message) => {',
            r'  if (message.author.bot) return;',
            r'  const id = message.author.id;',
            r'  xp[id] = (xp[id] ?? 0) + 5;',
            r'});',
          ],
          explanation: r'ข้ามบอทก่อน แล้วค่อยบวก XP ให้ผู้ส่ง',
        ),
      ],
    ),
    Lesson(
      id: 'js-project-game',
      title: 'โปรเจกต์: เกมทายเลข',
      subtitle: 'Math.random และ /guess',
      icon: Icons.casino_rounded,
      exercises: [
        ChoiceExercise(
          prompt: r'สุ่มจำนวนเต็ม 1 ถึง 10 เขียนอย่างไร',
          options: [
            r'Math.floor(Math.random() * 10) + 1',
            r'Math.random(10)',
            r'random(1, 10)',
            r'Math.random() * 10',
          ],
          answer: 0,
          explanation:
              r'Math.random() ได้ 0 ถึงน้อยกว่า 1 คูณ 10 แล้วตัดทศนิยม บวก 1',
        ),
        ChoiceExercise(
          prompt: r'ควรสุ่มเลขลับไว้ที่ไหน เพื่อไม่ให้เปลี่ยนทุกครั้งที่ทาย',
          options: [
            r'ตัวแปร let นอกฟังก์ชันรับคำสั่ง',
            r'ในฟังก์ชันรับคำสั่งทุกครั้ง',
            r'ไม่ต้องเก็บ',
            r'ใน console.log',
          ],
          answer: 0,
          explanation: r'ถ้าสุ่มใหม่ในทุกคำสั่ง ก็ไม่มีทางทายถูกอย่างแน่นอน',
        ),
        FillExercise(
          prompt: r'อ่านเลขที่ผู้เล่นทายจาก /guess',
          code: r'const n = interaction.options.____("number");',
          options: [r'getInteger', r'getString', r'getNumberValue', r'get'],
          answer: r'getInteger',
          explanation:
              r'ตอนลงทะเบียนคำสั่งต้องตั้งตัวเลือกชื่อ number เป็นชนิด Integer',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดตรวจคำตอบ',
          lines: [
            r'if (n === secret) {',
            r'  await interaction.reply("ถูกต้อง!");',
            r'  secret = Math.floor(Math.random() * 10) + 1;',
            r'} else {',
            r'  await interaction.reply("ผิด ลองใหม่");',
            r'}',
          ],
          explanation: r'ทายถูกแล้วสุ่มเลขใหม่ เพื่อเริ่มรอบต่อไป',
        ),
      ],
    ),
    Lesson(
      id: 'js-sqlite',
      title: 'ฐานข้อมูล SQLite',
      subtitle: 'เก็บคะแนนแบบไม่หาย',
      icon: Icons.dns_rounded,
      exercises: [
        FillExercise(
          prompt: r'ติดตั้งไลบรารี SQLite ที่ใช้ในบทนี้',
          code: r'npm install better-____',
          options: [r'sqlite3', r'database', r'sql', r'store'],
          answer: r'sqlite3',
          explanation: r'better-sqlite3 เขียนง่าย ทำงานกับไฟล์เดียว',
        ),
        FillExercise(
          prompt: r'เปิด (หรือสร้าง) ไฟล์ฐานข้อมูล',
          code: r'const db = new ____("bot.db");',
          options: [r'Database', r'File', r'Table', r'SQLite'],
          answer: r'Database',
          explanation: r'ถ้ายังไม่มีไฟล์จะสร้างให้',
        ),
        ChoiceExercise(
          prompt: r'PRIMARY KEY ในคอลัมน์ user_id หมายความว่าอะไร',
          options: [
            r'ค่าห้ามซ้ำ หนึ่งคนมีแถวเดียว',
            r'เป็นรหัสผ่าน',
            r'เป็นคอลัมน์แรกเฉย ๆ',
            r'ห้ามแก้ตาราง',
          ],
          answer: 0,
          explanation: r'ใช้รหัสสมาชิก Discord เป็นคีย์ได้พอดี',
        ),
        ChoiceExercise(
          prompt: r'รหัสสมาชิก Discord ควรเก็บเป็นชนิดไหนใน JavaScript',
          options: [
            r'ข้อความ (TEXT)',
            r'ตัวเลข Number',
            r'true/false',
            r'วันที่',
          ],
          answer: 0,
          explanation: r'รหัสยาวเกินความแม่นยำของ Number จึงใช้ข้อความ',
        ),
        ArrangeExercise(
          prompt: r'เรียงโค้ดเตรียมฐานข้อมูล',
          lines: [
            r'const Database = require("better-sqlite3");',
            r'const db = new Database("bot.db");',
            r'db.exec("CREATE TABLE IF NOT EXISTS s (id TEXT PRIMARY KEY)");',
          ],
          explanation: r'นำเข้า เปิดไฟล์ แล้วสร้างตาราง',
        ),
      ],
    ),
    Lesson(
      id: 'js-sqlite-safe',
      title: 'บันทึกและอ่านอย่างปลอดภัย',
      subtitle: 'prepare และ upsert',
      icon: Icons.shield_rounded,
      exercises: [
        ChoiceExercise(
          prompt: r'วิธีใส่ค่าจากผู้ใช้ลงใน SQL แบบไหนปลอดภัย',
          options: [
            r'ใช้ ? แล้วส่งค่าแยก',
            r'ต่อข้อความด้วย +',
            r'ใช้ template literal',
            r'พิมพ์ค่าลงไปตรง ๆ',
          ],
          answer: 0,
          explanation:
              r'การต่อข้อความเปิดช่องให้แทรกคำสั่ง SQL (SQL injection)',
        ),
        FillExercise(
          prompt: r'อ่านผลลัพธ์แถวเดียว',
          code: r'const row = db.prepare("SELECT xp FROM scores WHERE user_id = ?").____(id);',
          options: [r'get', r'one', r'read', r'first'],
          answer: r'get',
          explanation: r'ได้ object ของแถว หรือ undefined ถ้าไม่พบ',
        ),
        FillExercise(
          prompt: r'สั่งคำสั่งที่แก้ข้อมูล',
          code: r'db.prepare("DELETE FROM scores WHERE user_id = ?").____(id);',
          options: [r'run', r'get', r'all', r'save'],
          answer: r'run',
          explanation: r'run ใช้กับ INSERT UPDATE DELETE และบันทึกให้ทันที',
        ),
        FillExercise(
          prompt: r'เพิ่มแถวใหม่ ถ้ามีอยู่แล้วให้บวก XP',
          code: r'INSERT INTO scores VALUES (?, 5) ON ____(user_id) DO UPDATE SET xp = xp + 5',
          options: [r'CONFLICT', r'DUPLICATE', r'ERROR', r'EXISTS'],
          answer: r'CONFLICT',
          explanation: r'เรียกว่า upsert ทำได้ในคำสั่งเดียว',
        ),
        ChoiceExercise(
          prompt: r'ต้องการ 5 อันดับคะแนนสูงสุด ใช้อะไร',
          options: [
            r'ORDER BY xp DESC LIMIT 5',
            r'ORDER BY xp LIMIT 5',
            r'TOP xp 5',
            r'SORT 5',
          ],
          answer: 0,
          explanation: r'DESC คือมากไปน้อย แล้วตัดเหลือ 5 แถว',
        ),
      ],
    ),
    Lesson(
      id: 'js-async',
      title: 'async และ await',
      subtitle: 'ทำให้บอทไม่ค้าง',
      icon: Icons.hourglass_top_rounded,
      exercises: [
        ChoiceExercise(
          prompt: r'ถ้าวนลูปคำนวณนาน 10 วินาทีในคำสั่งของบอท จะเกิดอะไร',
          options: [
            r'บอททั้งตัวค้างจนลูปจบ',
            r'เฉพาะคนที่สั่งต้องรอ',
            r'ไม่มีผล',
            r'บอทรีสตาร์ต',
          ],
          answer: 0,
          explanation: r'JavaScript ทำโค้ดทีละอย่าง งานที่ไม่ปล่อยมือจะกันงานอื่นทั้งหมด',
        ),
        FillExercise(
          prompt: r'รอแบบไม่ทำให้บอทค้าง',
          code: r'const { setTimeout: sleep } = require("node:timers/promises"); ____ sleep(10000);',
          options: [r'await', r'async', r'return', r'new'],
          answer: r'await',
          explanation: r'await รอผลโดยปล่อยให้งานอื่นทำต่อ',
        ),
        ChoiceExercise(
          prompt: r'ต้องตอบ interaction ครั้งแรกภายในประมาณเท่าไร',
          options: [r'3 วินาที', r'30 วินาที', r'5 นาที', r'ไม่จำกัด'],
          answer: 0,
          explanation: r'ถ้างานนานกว่านั้น ให้ deferReply ก่อน',
        ),
        FillExercise(
          prompt: r'ส่งคำตอบหลังจาก deferReply แล้ว',
          code: r'await interaction.____("เสร็จแล้ว");',
          options: [r'editReply', r'reply', r'sendReply', r'defer'],
          answer: r'editReply',
          explanation: r'หลัง deferReply เรียก reply ซ้ำไม่ได้',
        ),
        ArrangeExercise(
          prompt: r'เรียงคำสั่งที่ใช้เวลานาน',
          lines: [
            r'async function execute(interaction) {',
            r'  await interaction.deferReply();',
            r'  await sleep(10000);',
            r'  await interaction.editReply("เสร็จแล้ว");',
            r'}',
          ],
          explanation: r'ขอเวลาก่อน ทำงาน แล้วแก้คำตอบ',
        ),
      ],
    ),
    Lesson(
      id: 'js-slash-pro',
      title: 'Slash Command เชิงลึก',
      subtitle: 'ตัวเลือก ชนิดข้อมูล สิทธิ์',
      icon: Icons.tune_rounded,
      exercises: [
        FillExercise(
          prompt: r'เพิ่มช่องรับจำนวนเต็ม',
          code: r'command.add____Option((o) => o.setName("amount").setDescription("จำนวน"));',
          options: [r'Integer', r'String', r'Number', r'Int'],
          answer: r'Integer',
          explanation: r'ผู้ใช้จะกรอกได้เฉพาะจำนวนเต็ม',
        ),
        FillExercise(
          prompt: r'กำหนดค่าต่ำสุดของตัวเลข',
          code: r'o.setName("amount").____(1)',
          options: [r'setMinValue', r'setMin', r'min', r'atLeast'],
          answer: r'setMinValue',
          explanation: r'คู่กับ setMaxValue สำหรับค่าสูงสุด',
        ),
        FillExercise(
          prompt: r'อ่านค่าที่ผู้ใช้กรอก',
          code: r'const amount = interaction.options.____("amount");',
          options: [r'getInteger', r'getValue', r'read', r'getString'],
          answer: r'getInteger',
          explanation: r'ชนิดของ get ต้องตรงกับชนิดของ option',
        ),
        ChoiceExercise(
          prompt: r'อยากให้คำตอบเห็นเฉพาะคนที่สั่ง ใช้อะไร',
          options: [
            r'flags: MessageFlags.Ephemeral',
            r'private: true',
            r'hidden: true',
            r'ส่งใน console',
          ],
          answer: 0,
          explanation: r'ใส่ใน object ของ interaction.reply',
        ),
        ChoiceExercise(
          prompt: r'setDefaultMemberPermissions ใช้ทำอะไร',
          options: [
            r'กำหนดว่าใครเห็นคำสั่งเป็นค่าเริ่มต้น',
            r'ให้สิทธิ์บอทเป็นแอดมิน',
            r'เปลี่ยน token',
            r'แจกยศให้สมาชิก',
          ],
          answer: 0,
          explanation: r'แอดมินเซิร์ฟเวอร์ปรับได้ภายหลัง และต้อง deploy คำสั่งใหม่หลังแก้',
        ),
      ],
    ),
    Lesson(
      id: 'js-mod',
      title: 'ดูแลเซิร์ฟเวอร์',
      subtitle: 'เตะ ปิดปาก ลบข้อความ',
      icon: Icons.gavel_rounded,
      exercises: [
        ChoiceExercise(
          prompt: r'ก่อนทำคำสั่งเตะสมาชิก ควรทำอะไรก่อน',
          options: [
            r'ตรวจว่าคนสั่งมีสิทธิ์จริง',
            r'ทำให้บอทเร็วขึ้น',
            r'ซ่อน token',
            r'ไม่จำเป็น',
          ],
          answer: 0,
          explanation: r'ถ้าไม่ตรวจ ใครก็สั่งเตะได้',
        ),
        FillExercise(
          prompt: r'ตรวจสิทธิ์เตะของคนสั่ง',
          code: r'interaction.memberPermissions.has(PermissionFlagsBits.____)',
          options: [r'KickMembers', r'Kick', r'Admin', r'Mod'],
          answer: r'KickMembers',
          explanation: r'ชื่อสิทธิ์ต้องตรงกับของ Discord',
        ),
        FillExercise(
          prompt: r'ปิดปากสมาชิก 10 นาที (หน่วยมิลลิวินาที)',
          code: r'await member.____(10 * 60 * 1000);',
          options: [r'timeout', r'mute', r'silence', r'ban'],
          answer: r'timeout',
          explanation: r'timeout รับเวลาเป็นมิลลิวินาที',
        ),
        FillExercise(
          prompt: r'ลบ 10 ข้อความล่าสุด',
          code: r'await interaction.channel.____(10);',
          options: [r'bulkDelete', r'purge', r'clear', r'deleteAll'],
          answer: r'bulkDelete',
          explanation: r'ลบได้เฉพาะข้อความที่อายุไม่เกิน 14 วัน',
        ),
        ArrangeExercise(
          prompt: r'เรียงคำสั่งเตะ',
          lines: [
            r'async function execute(interaction) {',
            r'  const member = interaction.options.getMember("target");',
            r'  await member.kick();',
            r'  await interaction.reply("เตะแล้ว");',
            r'}',
          ],
          explanation: r'หาเป้าหมาย เตะ แล้วรายงาน',
        ),
      ],
    ),
    Lesson(
      id: 'js-economy',
      title: 'ระบบเหรียญและคูลดาวน์',
      subtitle: 'คำสั่งรับเหรียญรายวัน',
      icon: Icons.savings_rounded,
      exercises: [
        ChoiceExercise(
          prompt: r'คูลดาวน์ของคำสั่งมีไว้ทำอะไร',
          options: [
            r'กันคนสั่งรัว ๆ',
            r'ทำให้บอทเย็นลง',
            r'เก็บเงินจริง',
            r'ปิดบอท',
          ],
          answer: 0,
          explanation: r'จำกัดว่าใช้ซ้ำได้เมื่อไร',
        ),
        FillExercise(
          prompt: r'โครงสร้างสำหรับจำเวลาล่าสุดของแต่ละคน',
          code: r'const last = new ____();',
          options: [r'Map', r'List', r'Dict', r'Table'],
          answer: r'Map',
          explanation: r'Map จับคู่รหัสคนกับค่า',
        ),
        FillExercise(
          prompt: r'เวลาปัจจุบันเป็นมิลลิวินาที',
          code: r'const now = Date.____();',
          options: [r'now', r'time', r'get', r'ms'],
          answer: r'now',
          explanation: r'ใช้ลบกับเวลาครั้งก่อน',
        ),
        ChoiceExercise(
          prompt: r'ถ้าเก็บเหรียญไว้ใน Map อย่างเดียว เมื่อบอทปิดจะเป็นอย่างไร',
          options: [
            r'ข้อมูลหาย ต้องบันทึกลงไฟล์หรือฐานข้อมูล',
            r'ยังอยู่ครบ',
            r'Discord เก็บให้',
            r'เหรียญเพิ่มเอง',
          ],
          answer: 0,
          explanation: r'หน่วยความจำหายเมื่อโปรแกรมจบ',
        ),
        ArrangeExercise(
          prompt: r'เรียงการตรวจคูลดาวน์',
          lines: [
            r'const now = Date.now();',
            r'if (now - (last.get(id) ?? 0) < 86400000) {',
            r'  return interaction.reply("รอพรุ่งนี้");',
            r'}',
            r'last.set(id, now);',
          ],
          explanation: r'ตรวจก่อน ผ่านแล้วค่อยจดเวลา',
        ),
      ],
    ),
  ],
);
