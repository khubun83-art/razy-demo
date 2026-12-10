/// One part of a lesson document: what it is, an example, and what each
/// piece of the example does.
class GuideSection {
  const GuideSection(this.title, this.body, [this.code, this.parts = const []]);

  final String title;
  final String body;
  final String? code;

  /// (piece of code, what it does)
  final List<(String, String)> parts;
}

/// Reading material, keyed by lesson id.
const guides = <String, List<GuideSection>>{
  'py-basics': [
    GuideSection(
      'แสดงข้อความด้วย print',
      'print() คือคำสั่งให้โปรแกรมแสดงข้อความออกทางหน้าจอ ใช้ตรวจว่าโค้ดทำงานถึงไหนแล้ว',
      r'print("สวัสดี Discord")',
      [
        ('print', 'ชื่อฟังก์ชันที่ใช้แสดงผล'),
        ('( )', 'ใส่สิ่งที่ต้องการแสดงไว้ข้างใน'),
        ('"..."', 'ข้อความ (string) ต้องอยู่ในเครื่องหมายคำพูด'),
      ],
    ),
    GuideSection(
      'ตัวแปร',
      'ตัวแปรคือชื่อที่ใช้เก็บค่าไว้ใช้ภายหลัง ต้องสร้างก่อนจึงเรียกใช้ได้',
      r'''name = "Bot"
xp = 10
print(name + " XP: " + str(xp))''',
      [
        ('=', 'นำค่าทางขวาไปเก็บในชื่อทางซ้าย'),
        ('+', 'ต่อข้อความเข้าด้วยกัน'),
        ('str(xp)', 'แปลงตัวเลขเป็นข้อความก่อนนำไปต่อ'),
      ],
    ),
  ],
  'py-logic': [
    GuideSection(
      'เงื่อนไข if / else',
      'ใช้ให้โปรแกรมเลือกทำตามเงื่อนไข Python ใช้การย่อหน้าบอกว่าบรรทัดไหนอยู่ในบล็อก',
      r'''if msg == "!ping":
    print("pong")
else:
    print("?")''',
      [
        ('==', 'เปรียบเทียบว่าเท่ากันไหม (ต่างจาก = ที่เก็บค่า)'),
        (':', 'จบบรรทัดเงื่อนไข บรรทัดถัดไปต้องย่อหน้า'),
        ('else', 'ทำเมื่อเงื่อนไขไม่จริง'),
      ],
    ),
    GuideSection(
      'ฟังก์ชัน',
      'ฟังก์ชันคือชุดคำสั่งที่ตั้งชื่อไว้ เรียกใช้ซ้ำได้',
      r'''def greet(name):
    return "Hi " + name''',
      [
        ('def', 'เริ่มสร้างฟังก์ชัน'),
        ('name', 'ค่าที่ส่งเข้ามาในฟังก์ชัน'),
        ('return', 'ส่งผลลัพธ์กลับไปให้ผู้เรียก'),
      ],
    ),
  ],
  'py-token': [
    GuideSection(
      '1. สร้างแอปและบอท',
      'Token หรือที่หลายคนเรียกว่า key ของบอท คือรหัสที่โค้ดใช้เข้าสู่ระบบเป็นบอทของคุณ\n\n'
          '1. เข้า https://discord.com/developers/applications แล้วล็อกอิน\n'
          '2. กด New Application ตั้งชื่อ แล้วกด Create\n'
          '3. เปิดแท็บ Bot ทางซ้าย',
    ),
    GuideSection(
      '2. เอา Token',
      'ในแท็บ Bot กด Reset Token แล้วกด Copy (หน้าเว็บอาจแสดง Token ให้เห็นครั้งเดียว ถ้าลืมให้ reset ใหม่)\n\n'
          'Token คือรหัสผ่านของบอท ห้ามส่งให้ใคร ห้ามถ่ายภาพหน้าจอ ห้ามใส่ในโค้ดที่ขึ้น GitHub ถ้าหลุดให้ Reset Token ทันที\n\n'
          'อย่าสับสนกับ Client Secret ในหน้า General Information ซึ่งใช้แทน Token ไม่ได้',
    ),
    GuideSection(
      '3. เปิด Intents',
      'ในแท็บ Bot เลื่อนลงไปที่ Privileged Gateway Intents แล้วเปิดเท่าที่ใช้ เช่น Message Content Intent (อ่านข้อความ) และ Server Members Intent (สมาชิกเข้าออก)',
    ),
    GuideSection(
      '4. เชิญบอทเข้าเซิร์ฟเวอร์',
      'ไปที่ OAuth2 > URL Generator เลือก scope bot (และ applications.commands ถ้าจะใช้ slash command) เลือกสิทธิ์เท่าที่จำเป็น เช่น Send Messages ไม่ควรให้ Administrator\n\n'
          'คัดลอกลิงก์ไปเปิดในเบราว์เซอร์ เลือกเซิร์ฟเวอร์ แล้วกด Authorize (ต้องมีสิทธิ์ Manage Server)',
    ),
    GuideSection(
      '5. ใช้ Token อย่างปลอดภัย',
      'ตั้ง Token เป็น environment variable แล้วให้โค้ดอ่าน ตัวอย่างบน Windows PowerShell',
      r'''py -3 -m pip install -U discord.py
$env:DISCORD_TOKEN = "วาง token ที่นี่"
py -3 bot.py''',
      [
        ('pip install', 'ติดตั้ง discord.py (ใช้ Python 3.8 ขึ้นไป)'),
        (r'$env:DISCORD_TOKEN', 'เก็บ Token ไว้เฉพาะหน้าต่าง PowerShell นี้'),
        ('py -3 bot.py', 'รันไฟล์บอท'),
      ],
    ),
  ],
  'py-first-bot': [
    GuideSection(
      'เตรียมบอท',
      'สร้างแอปที่ Discord Developer Portal เพิ่ม Bot แล้วติดตั้งไลบรารีด้วย pip install discord.py\n\nToken คือรหัสผ่านของบอท ห้ามเขียนลงในโค้ดหรือส่งให้ใคร',
    ),
    GuideSection(
      'บอทที่เล็กที่สุด',
      'โค้ดนี้ทำให้บอทออนไลน์และพิมพ์ชื่อตัวเองเมื่อพร้อมใช้งาน',
      r'''import os
import discord

intents = discord.Intents.default()
intents.message_content = True
client = discord.Client(intents=intents)

@client.event
async def on_ready():
    print(f"Logged in as {client.user}")

client.run(os.environ["DISCORD_TOKEN"])''',
      [
        ('import', 'นำไลบรารีเข้ามาใช้'),
        ('intents', 'บอกว่าบอทขอรับข้อมูลอะไรบ้าง'),
        (
          'message_content',
          'สิทธิ์อ่านข้อความ ต้องเปิดใน Developer Portal ด้วย',
        ),
        ('@client.event', 'ผูกฟังก์ชันข้างล่างเข้ากับเหตุการณ์'),
        ('on_ready', 'เหตุการณ์ตอนบอทออนไลน์แล้ว'),
        ('client.run', 'เชื่อมต่อ Discord ด้วย Token'),
      ],
    ),
  ],
  'py-commands': [
    GuideSection(
      'คำสั่งด้วย commands.Bot',
      'commands.Bot ช่วยสร้างคำสั่งได้ง่าย โดยชื่อฟังก์ชันจะเป็นชื่อคำสั่ง (ใช้ intents แบบเดียวกับบทก่อน)',
      r'''from discord.ext import commands

bot = commands.Bot(command_prefix="!", intents=intents)

@bot.command()
async def ping(ctx):
    await ctx.send("pong")''',
      [
        ('command_prefix', 'ตัวอักษรนำหน้าคำสั่ง ในที่นี้คือ !ping'),
        ('@bot.command()', 'ทำให้ฟังก์ชันข้างล่างเป็นคำสั่ง'),
        ('ctx', 'ข้อมูลของการเรียกคำสั่ง เช่น ใครเรียก ห้องไหน'),
        ('async / await', 'งานที่ต้องรอ เช่นส่งข้อความ ต้องใส่ await'),
        ('ctx.send', 'ส่งข้อความกลับไปที่ห้องเดิม'),
      ],
    ),
  ],
  'py-args': [
    GuideSection(
      'รับค่าที่ผู้ใช้พิมพ์ต่อท้าย',
      'พารามิเตอร์หลัง ctx คือคำที่พิมพ์ต่อจากคำสั่ง เช่น !add 2 3 (โค้ดนี้ใช้ bot จากบท "คำสั่งของบอท")',
      r'''@bot.command()
async def add(ctx, a: int, b: int):
    await ctx.send(a + b)

@bot.command()
async def say(ctx, *, text):
    await ctx.send(text)''',
      [
        ('ctx', 'บริบทของคำสั่ง ต้องเป็นตัวแรกเสมอ'),
        ('a: int', 'แปลงข้อความเป็นจำนวนเต็มให้อัตโนมัติ'),
        ('*, text', 'รับข้อความที่เหลือทั้งหมดเป็นก้อนเดียว'),
      ],
    ),
  ],
  'py-events': [
    GuideSection(
      'Event คืออะไร',
      'Event คือเหตุการณ์ที่ Discord แจ้งมาให้บอท เขียนฟังก์ชันชื่อตรงกับเหตุการณ์เพื่อตอบสนอง (โค้ดนี้ใช้ client จากบท "บอทตัวแรก" และต้องเปิด intents.message_content กับ intents.members)',
      r'''@client.event
async def on_message(message):
    if message.author == client.user:
        return
    if message.content.startswith("!hello"):
        await message.channel.send("Hello!")

@client.event
async def on_member_join(member):
    channel = member.guild.system_channel
    if channel:
        await channel.send(f"ยินดีต้อนรับ {member.mention}")''',
      [
        ('on_message', 'ทำงานเมื่อมีข้อความใหม่'),
        ('client.user', 'ตัวบอทเอง ใช้กันการตอบตัวเอง'),
        ('startswith', 'เช็กว่าข้อความขึ้นต้นด้วยคำนี้'),
        ('on_member_join', 'ทำงานเมื่อมีสมาชิกใหม่'),
        ('member.mention', 'แท็กสมาชิกคนนั้น'),
      ],
    ),
  ],
  'py-embed': [
    GuideSection(
      'Embed',
      'Embed คือข้อความแบบการ์ด มีหัวข้อ สี และช่องข้อมูล บอทต้องมีสิทธิ์ Embed Links',
      r'''@bot.command()
async def profile(ctx):
    card = discord.Embed(title="โปรไฟล์", color=0x8B5CF6)
    card.add_field(name="ชื่อ", value=ctx.author.display_name)
    card.set_footer(text="razybot")
    await ctx.send(embed=card)''',
      [
        ('title / color', 'หัวข้อและสีแถบด้านข้าง'),
        ('add_field', 'เพิ่มช่องข้อมูล'),
        ('set_footer', 'ข้อความเล็กด้านล่าง'),
        ('embed=card', 'ส่งการ์ดไปที่ห้อง'),
      ],
    ),
  ],
  'py-slash': [
    GuideSection(
      'Slash Command ด้วย app_commands',
      'คำสั่งที่ขึ้นต้นด้วย / Discord จะแสดงรายการให้เลือก ไม่ต้องใช้ Message Content Intent',
      r'''import os
import discord
from discord import app_commands

class MyClient(discord.Client):
    def __init__(self):
        super().__init__(intents=discord.Intents.default())
        self.tree = app_commands.CommandTree(self)

    async def setup_hook(self):
        await self.tree.sync()

client = MyClient()

@client.tree.command(description="ทดสอบบอท")
async def ping(interaction: discord.Interaction):
    await interaction.response.send_message("Pong!")

client.run(os.environ["DISCORD_TOKEN"])''',
      [
        ('CommandTree', 'เก็บรายการ slash command'),
        ('setup_hook', 'ทำครั้งเดียวก่อนบอทออนไลน์'),
        ('tree.sync', 'ลงทะเบียนคำสั่งกับ Discord'),
        ('interaction', 'ข้อมูลการเรียกคำสั่ง'),
        ('send_message', 'ตอบกลับ (ตอบครั้งแรกได้ครั้งเดียว)'),
      ],
    ),
  ],
  'py-buttons': [
    GuideSection(
      r'ปุ่มคืออะไร',
      r'ข้อความใส่ปุ่มได้ ปุ่มทั้งหมดอยู่ใน View',
      r'''class MyView(discord.ui.View):
    @discord.ui.button(label="กดฉัน")
    async def press(self, interaction, button):
        await interaction.response.send_message("กดแล้ว!")''',
      [
        (r'View', r'กล่องเก็บปุ่ม'),
        (r'label', r'ข้อความบนปุ่ม'),
        (r'interaction', r'ข้อมูลของคนที่กด'),
      ],
    ),
    GuideSection(
      r'ส่งปุ่มออกไป',
      r'สร้าง View แล้วส่งไปกับข้อความ ใส่ ephemeral=True ถ้าอยากให้เห็นคนเดียว',
      r'''@bot.command()
async def button(ctx):
    await ctx.send("ลองกดดู", view=MyView())''',
      [(r'view=', r'แนบปุ่มไปกับข้อความ')],
    ),
  ],
  'py-roles': [
    GuideSection(
      r'ให้และถอดยศ',
      r'บอทต้องมีสิทธิ์ Manage Roles และยศของบอทต้องอยู่สูงกว่ายศที่จะจัดการ',
      r'''role = discord.utils.get(ctx.guild.roles, name="นักเรียน")
await ctx.author.add_roles(role)
await ctx.author.remove_roles(role)''',
      [
        (r'discord.utils.get', r'หาของจากรายการตามชื่อ'),
        (r'add_roles', r'ให้ยศ'),
        (r'remove_roles', r'ถอดยศ'),
      ],
    ),
    GuideSection(
      r'สมาชิกใหม่',
      r'ต้องเปิด Server Members Intent ทั้งในโค้ดและใน Developer Portal',
      r'''intents.members = True

@bot.event
async def on_member_join(member):
    print(f"{member.name} เข้ามาแล้ว")''',
      [
        (r'members', r'intent สำหรับข้อมูลสมาชิก'),
        (r'on_member_join', r'ถูกเรียกเมื่อมีคนเข้า'),
      ],
    ),
  ],
  'py-tasks': [
    GuideSection(
      r'ทำงานซ้ำตามเวลา',
      r'ใช้ tasks.loop กำหนดว่าให้ทำทุกกี่วินาที นาที หรือชั่วโมง',
      r'''from discord.ext import tasks

@tasks.loop(minutes=10)
async def remind():
    print("ครบ 10 นาที")''',
      [(r'tasks.loop', r'ตั้งรอบการทำงาน')],
    ),
    GuideSection(
      r'เริ่มและหยุด',
      r'เริ่มงานตอนบอทพร้อม เช็กก่อนว่ายังไม่ได้เริ่ม',
      r'''@bot.event
async def on_ready():
    if not remind.is_running():
        remind.start()''',
      [(r'is_running', r'งานกำลังทำอยู่ไหม'), (r'start', r'เริ่มงาน')],
    ),
  ],
  'py-errors': [
    GuideSection(
      r'try และ except',
      r'โค้ดที่อาจพังให้ใส่ใน try แล้วบอกว่าจะทำอะไรใน except',
      r'''try:
    number = int("abc")
except ValueError:
    print("ไม่ใช่ตัวเลข")''',
      [(r'try', r'ลองทำ'), (r'except', r'ทำเมื่อพัง')],
    ),
    GuideSection(
      r'Error ของคำสั่ง',
      r'บอกผู้ใช้ว่าพิมพ์ผิดตรงไหน',
      r'''@bot.event
async def on_command_error(ctx, error):
    if isinstance(error, commands.CommandNotFound):
        await ctx.send("ไม่มีคำสั่งนี้")''',
      [(r'ctx', r'ข้อมูลของคำสั่ง'), (r'isinstance', r'เช็กชนิดของ error')],
    ),
  ],
  'py-prefix-deep': [
    GuideSection(
      r'รับค่าหลายแบบ',
      r'ใส่ชนิดข้อมูลหลังชื่อพารามิเตอร์ บอทจะแปลงจากข้อความให้',
      r'''@bot.command()
async def add(ctx, a: int, b: int):
    await ctx.send(a + b)''',
      [(r'a: int', r'!add 2 3 ได้ 5 ไม่ใช่ 23')],
    ),
    GuideSection(
      r'ข้อความยาวและชื่อเล่น',
      r'ใช้ * เพื่อรับทั้งประโยค และ aliases เพื่อพิมพ์สั้นลง',
      r'''@bot.command(aliases=["s"])
async def say(ctx, *, text):
    await ctx.send(text)''',
      [(r'*, text', r'รับทั้งประโยค'), (r'aliases', r'!s ใช้แทน !say')],
    ),
    GuideSection(
      r'รับสมาชิก',
      r'ระบุชนิดเป็น discord.Member แล้วแท็กคนได้เลย',
      r'''@bot.command()
async def info(ctx, member: discord.Member = None):
    member = member or ctx.author
    await ctx.send(f"{member.name} เข้ามาเมื่อ {member.joined_at:%d/%m/%Y}")''',
      [(r'= None', r'ไม่ใส่ก็ได้')],
    ),
  ],
  'py-checks': [
    GuideSection(
      r'เช็กสิทธิ์',
      r'คำสั่งอันตรายต้องเช็กก่อนว่าใครใช้ได้',
      r'''@bot.command()
@commands.has_permissions(manage_messages=True)
async def clear(ctx, amount: int):
    await ctx.channel.purge(limit=amount + 1)''',
      [(r'has_permissions', r'สิทธิ์ของคนพิมพ์'), (r'purge', r'ลบหลายข้อความ')],
    ),
    GuideSection(
      r'กันกดรัว',
      r'cooldown จำกัดความถี่ของคำสั่ง',
      r'''@bot.command()
@commands.cooldown(1, 10, commands.BucketType.user)
async def daily(ctx):
    await ctx.send("รับรางวัลแล้ว")''',
      [(r'BucketType.user', r'นับแยกแต่ละคน')],
    ),
  ],
  'py-cogs': [
    GuideSection(
      r'ทำไมต้อง Cog',
      r'บอทที่มีหลายคำสั่ง แยกเป็นหมวดจะแก้ง่าย',
      r'''class Fun(commands.Cog):
    @commands.command()
    async def roll(self, ctx):
        await ctx.send(random.randint(1, 6))''',
      [(r'self', r'ตัว Cog เอง')],
    ),
    GuideSection(
      r'ติดตั้ง Cog',
      r'เพิ่มใน setup_hook ซึ่งทำครั้งเดียวก่อนบอทออนไลน์',
      r'''async def setup_hook():
    await bot.add_cog(Fun())

bot.setup_hook = setup_hook''',
      [(r'setup_hook', r'เตรียมของก่อนเริ่ม')],
    ),
  ],
  'py-data': [
    GuideSection(
      r'dict เก็บข้อมูลเป็นคู่',
      r'dict จับคู่ "คีย์" กับ "ค่า" ใช้เก็บคะแนนของสมาชิกแต่ละคนได้',
      r'''scores = {}
scores["123"] = scores.get("123", 0) + 1
print(scores)''',
      [
        (r'{}', r'dict ว่าง'),
        (r'scores.get("123", 0)', r'อ่านค่า ถ้ายังไม่มีให้ใช้ 0'),
        (r'+ 1', r'เพิ่มคะแนนทีละหนึ่ง'),
      ],
    ),
    GuideSection(
      r'บันทึกลงไฟล์ JSON',
      r'ข้อมูลใน dict หายเมื่อปิดบอท ถ้าอยากให้อยู่ต่อต้องเขียนลงไฟล์ คีย์ต้องเป็นข้อความ จึงใช้ str(member.id)',
      r'''import json

with open("scores.json", "w") as f:
    json.dump(scores, f)

with open("scores.json") as f:
    scores = json.load(f)''',
      [
        (r'"w"', r'เปิดไฟล์เพื่อเขียน'),
        (r'json.dump', r'เขียน dict ลงไฟล์'),
        (r'json.load', r'อ่านไฟล์กลับมาเป็น dict'),
      ],
    ),
  ],
  'py-project-welcome': [
    GuideSection(
      r'เตรียมสิทธิ์ให้เห็นสมาชิกใหม่',
      r'ต้องเปิด Server Members Intent ทั้งใน Developer Portal (หน้า Bot) และในโค้ด',
      r'''intents = discord.Intents.default()
intents.members = True
bot = commands.Bot(command_prefix="!", intents=intents)''',
      [
        (r'intents.members = True', r'ขอรับข้อมูลสมาชิก'),
        (r'Intents.default()', r'ชุดสิทธิ์พื้นฐาน'),
      ],
    ),
    GuideSection(
      r'ทักสมาชิกใหม่',
      r'on_member_join ทำงานทุกครั้งที่มีคนเข้าเซิร์ฟเวอร์ ส่งข้อความไปที่ห้องระบบ (ถ้าเซิร์ฟเวอร์ไม่ได้ตั้งห้องไว้ ค่าจะเป็น None ควรเช็กก่อนส่ง)',
      r'''@bot.event
async def on_member_join(member):
    channel = member.guild.system_channel
    if channel:
        await channel.send(f"ยินดีต้อนรับ {member.mention}")''',
      [
        (r'member.guild', r'เซิร์ฟเวอร์ที่สมาชิกเข้ามา'),
        (r'system_channel', r'ห้องระบบ'),
        (r'member.mention', r'แท็กชื่อสมาชิก'),
      ],
    ),
  ],
  'py-project-levels': [
    GuideSection(
      r'ให้ XP ทุกข้อความ',
      r'ใช้ on_message เพิ่ม XP ให้ผู้ส่ง อย่านับข้อความของบอท และอย่าลืมส่งต่อให้คำสั่งทำงาน',
      r'''xp = {}

@bot.event
async def on_message(message):
    if message.author.bot:
        return
    xp[message.author.id] = xp.get(message.author.id, 0) + 5
    await bot.process_commands(message)''',
      [
        (r'message.author.bot', r'เป็นจริงถ้าผู้ส่งเป็นบอท'),
        (r'return', r'จบฟังก์ชันทันที'),
        (r'process_commands', r'ให้คำสั่ง ! ทำงานต่อ'),
      ],
    ),
    GuideSection(
      r'คำนวณเลเวล',
      r'หาเลเวลจาก XP ด้วยการหารเอาจำนวนเต็ม',
      r'''@bot.command()
async def level(ctx):
    points = xp.get(ctx.author.id, 0)
    await ctx.send(f"เลเวล {points // 100 + 1} ({points} XP)")''',
      [(r'//', r'หารแล้วตัดทศนิยม'), (r'+ 1', r'เริ่มนับจากเลเวล 1')],
    ),
  ],
  'py-project-game': [
    GuideSection(
      r'เกมทายเลข',
      r'สุ่มเลขลับไว้ครั้งเดียว แล้วให้ผู้เล่นทายด้วยคำสั่ง ถ้าทายถูกให้สุ่มเลขใหม่เพื่อเริ่มรอบถัดไป',
      r'''import random

secret = random.randint(1, 10)

@bot.command()
async def guess(ctx, number: int):
    global secret
    if number == secret:
        await ctx.send("ถูกต้อง!")
        secret = random.randint(1, 10)
    else:
        await ctx.send("ผิด ลองใหม่")''',
      [
        (r'random.randint(1, 10)', r'สุ่มจำนวนเต็ม 1 ถึง 10'),
        (r'number: int', r'แปลงที่ผู้เล่นพิมพ์เป็นตัวเลข'),
        (r'global secret', r'บอกว่าจะแก้ตัวแปรนอกฟังก์ชัน'),
      ],
    ),
  ],
  'py-sqlite': [
    GuideSection(
      r'ทำไมต้องใช้ฐานข้อมูล',
      r'ไฟล์ JSON ต้องอ่านและเขียนใหม่ทั้งไฟล์ทุกครั้ง ถ้าบอทปิดกลางคันไฟล์อาจเสีย SQLite เป็นฐานข้อมูลในไฟล์เดียว มากับ Python ไม่ต้องติดตั้ง',
      r'''import sqlite3

db = sqlite3.connect("bot.db")''',
      [
        (r'sqlite3', r'โมดูลมาตรฐานของ Python'),
        (r'connect', r'เปิดไฟล์ ถ้าไม่มีจะสร้างให้'),
      ],
    ),
    GuideSection(
      r'ตาราง แถว คอลัมน์',
      r'ตารางเหมือนสเปรดชีต: คอลัมน์คือชนิดข้อมูล แถวคือหนึ่งคน PRIMARY KEY คือคอลัมน์ที่ห้ามซ้ำ ใช้รหัสสมาชิกได้พอดี',
      r'''db.execute("""
CREATE TABLE IF NOT EXISTS scores (
    user_id INTEGER PRIMARY KEY,
    xp      INTEGER NOT NULL
)""")
db.commit()''',
      [
        (r'IF NOT EXISTS', r'ไม่สร้างซ้ำถ้ามีแล้ว'),
        (r'PRIMARY KEY', r'ห้ามซ้ำ และค้นหาเร็ว'),
        (r'commit', r'บันทึกการเปลี่ยนแปลงลงไฟล์'),
      ],
    ),
  ],
  'py-sqlite-safe': [
    GuideSection(
      r'ใช้ ? เสมอ',
      r'ห้ามต่อข้อความจากผู้ใช้เข้าไปในคำสั่ง SQL ให้ใส่ ? แล้วส่งค่าเป็น tuple แยกต่างหาก',
      r'''row = db.execute(
    "SELECT xp FROM scores WHERE user_id = ?",
    (uid,),
).fetchone()
xp = row[0] if row else 0''',
      [
        (r'?', r'ช่องรอใส่ค่าอย่างปลอดภัย'),
        (r'(uid,)', r'tuple สมาชิกตัวเดียว'),
        (r'fetchone', r'หนึ่งแถว หรือ None'),
      ],
    ),
    GuideSection(
      r'เพิ่มหรือแก้ในคำสั่งเดียว',
      r'ON CONFLICT ทำงานเมื่อ user_id ซ้ำ จึงไม่ต้องเช็กก่อนว่ามีแถวอยู่ไหม',
      r'''db.execute(
    "INSERT INTO scores VALUES (?, 5) "
    "ON CONFLICT(user_id) DO UPDATE SET xp = xp + 5",
    (uid,),
)
db.commit()''',
      [(r'ON CONFLICT', r'เมื่อคีย์ซ้ำ'), (r'DO UPDATE', r'แก้แถวเดิมแทน')],
    ),
    GuideSection(
      r'จัดอันดับ',
      r'ให้ฐานข้อมูลเรียงให้ ไม่ต้องดึงทุกแถวมาเรียงเอง',
      r'''top = db.execute(
    "SELECT user_id, xp FROM scores ORDER BY xp DESC LIMIT 5"
).fetchall()''',
      [
        (r'ORDER BY xp DESC', r'เรียงจากมากไปน้อย'),
        (r'LIMIT 5', r'เอาแค่ 5 อันดับ'),
      ],
    ),
  ],
  'py-async': [
    GuideSection(
      r'บอททำหลายอย่างสลับกัน',
      r'บอทมีตัวทำงานเดียวที่สลับระหว่างงาน await คือจุดที่ยอมให้งานอื่นแทรกเข้ามาได้ ถ้าใช้คำสั่งที่หยุดจริง เช่น time.sleep ทุกคนต้องรอ',
      r'''import asyncio

@bot.command()
async def remind(ctx):
    await ctx.send("จะเตือนใน 10 วินาที")
    await asyncio.sleep(10)
    await ctx.send("ครบเวลาแล้ว")''',
      [
        (r'async def', r'ฟังก์ชันที่รอได้'),
        (r'await', r'รอผล โดยให้งานอื่นทำต่อ'),
        (r'asyncio.sleep', r'พักแบบไม่ทำให้บอทค้าง'),
      ],
    ),
    GuideSection(
      r'งานนานกับ slash command',
      r'ต้องตอบ interaction ภายในประมาณ 3 วินาที ถ้าไม่ทันให้ defer ก่อน แล้วส่งผลภายหลังด้วย followup',
      r'''@bot.tree.command()
async def report(interaction):
    await interaction.response.defer()
    await asyncio.sleep(10)
    await interaction.followup.send("รายงานเสร็จแล้ว")''',
      [
        (r'defer', r'ขอเวลา Discord จะขึ้นว่ากำลังคิด'),
        (r'followup.send', r'ส่งคำตอบหลัง defer'),
      ],
    ),
  ],
  'py-slash-pro': [
    GuideSection(
      r'ให้ Discord ตรวจค่าให้',
      r'ใส่ชนิดข้อมูลให้พารามิเตอร์ Discord จะแสดงช่องกรอกที่ตรงชนิดและกันค่าผิดตั้งแต่ต้น',
      r'''from discord import app_commands

@bot.tree.command(description="เพิ่มคะแนน")
async def add(interaction, amount: app_commands.Range[int, 1, 100]):
    await interaction.response.send_message(f"+{amount}")''',
      [
        (r'description', r'คำอธิบายที่ขึ้นใน Discord'),
        (r'Range[int, 1, 100]', r'จำนวนเต็ม 1 ถึง 100 เท่านั้น'),
      ],
    ),
    GuideSection(
      r'ตัวเลือกและสิทธิ์',
      r'choices ให้เลือกจากรายการ ส่วน default_permissions ซ่อนคำสั่งจากคนที่ไม่มีสิทธิ์ หลังแก้คำสั่งต้อง sync',
      r'''@bot.tree.command()
@app_commands.choices(color=[
    app_commands.Choice(name="แดง", value="red"),
    app_commands.Choice(name="เขียว", value="green"),
])
@app_commands.default_permissions(administrator=True)
async def paint(interaction, color: app_commands.Choice[str]):
    await interaction.response.send_message(color.name, ephemeral=True)''',
      [
        (r'Choice', r'ชื่อที่แสดง กับค่าที่โค้ดได้รับ'),
        (r'default_permissions', r'ใครเห็นคำสั่งนี้'),
        (r'ephemeral=True', r'เห็นเฉพาะคนที่สั่ง'),
      ],
    ),
  ],
  'py-forms': [
    GuideSection(
      r'เมนูเลือก',
      r'Select ให้ผู้ใช้เลือกจากรายการ ใส่ไว้ใน View',
      r'''class Color(discord.ui.View):
    @discord.ui.select(options=[
        discord.SelectOption(label="แดง"),
        discord.SelectOption(label="ฟ้า"),
    ])
    async def pick(self, interaction, select):
        await interaction.response.send_message(select.values[0])''',
      [(r'options', r'ตัวเลือก'), (r'select.values', r'สิ่งที่เลือก')],
    ),
    GuideSection(
      r'ฟอร์ม',
      r'Modal เปิดได้จาก interaction เท่านั้น',
      r'''class Report(discord.ui.Modal, title="แจ้งปัญหา"):
    detail = discord.ui.TextInput(label="รายละเอียด")

    async def on_submit(self, interaction):
        await interaction.response.send_message("รับแล้ว", ephemeral=True)''',
      [(r'TextInput', r'ช่องกรอก'), (r'on_submit', r'เมื่อกดส่ง')],
    ),
  ],
  'js-basics': [
    GuideSection(
      'แสดงข้อความ',
      'console.log() แสดงข้อความในคอนโซล',
      r'console.log("Hello Discord");',
      [('console.log', 'คำสั่งแสดงผล'), (';', 'จบคำสั่ง')],
    ),
    GuideSection(
      'ตัวแปร const และ let',
      'const ใช้กับค่าที่ไม่เปลี่ยน let ใช้กับค่าที่เปลี่ยนได้',
      r'''const name = "Bot";
let xp = 0;
xp += 10;
console.log(`${name} XP: ${xp}`);''',
      [
        ('const', 'ค่าคงที่ กำหนดใหม่ไม่ได้'),
        ('let', 'ตัวแปรที่เปลี่ยนค่าได้'),
        ('+=', 'บวกเพิ่มเข้าไปในค่าเดิม'),
        (r'`${...}`', 'แทรกค่าตัวแปรลงในข้อความ'),
      ],
    ),
  ],
  'js-functions': [
    GuideSection(
      'เงื่อนไข if',
      'JavaScript ใช้ { } ครอบคำสั่งที่อยู่ในเงื่อนไข',
      r'''if (msg === "!ping") {
  console.log("pong");
}''',
      [
        ('( )', 'ใส่เงื่อนไข'),
        ('===', 'เท่ากันทั้งค่าและชนิดข้อมูล'),
        ('{ }', 'ขอบเขตของคำสั่งที่จะทำ'),
      ],
    ),
    GuideSection(
      'ฟังก์ชันสองแบบ',
      'เขียนด้วยคำว่า function หรือแบบลูกศร (arrow function) ก็ได้',
      r'''function reply(msg) {
  return "got " + msg;
}

const greet = (name) => `Hi ${name}`;''',
      [
        ('function', 'สร้างฟังก์ชันแบบมีชื่อ'),
        ('return', 'ส่งผลลัพธ์กลับ'),
        ('=>', 'ฟังก์ชันแบบสั้น บรรทัดเดียวคืนค่าให้เอง'),
      ],
    ),
  ],
  'js-first-bot': [
    GuideSection(
      'เตรียมบอท',
      'ติดตั้ง Node.js แล้วรัน npm install discord.js\n\nสร้าง Bot ที่ Discord Developer Portal และเก็บ Token ไว้ใน environment variable ห้ามใส่ในโค้ด',
    ),
    GuideSection(
      'บอทที่เล็กที่สุด',
      'สร้าง client ผูกเหตุการณ์ แล้วจึง login',
      r'''const { Client, Events, GatewayIntentBits } = require("discord.js");

const client = new Client({ intents: [GatewayIntentBits.Guilds] });

client.once(Events.ClientReady, (c) => {
  console.log(`Ready as ${c.user.tag}`);
});

client.login(process.env.DISCORD_TOKEN);''',
      [
        ('require', 'นำไลบรารีเข้ามาใช้'),
        ('intents', 'ข้อมูลที่บอทขอรับ'),
        ('once', 'ทำครั้งเดียวเมื่อเกิดเหตุการณ์'),
        ('ClientReady', 'เหตุการณ์ตอนบอทพร้อมใช้งาน'),
        ('login', 'เชื่อมต่อ Discord ด้วย Token'),
      ],
    ),
  ],
  'js-slash': [
    GuideSection(
      'Slash Command',
      'คำสั่งที่ขึ้นต้นด้วย / ต้องลงทะเบียนชื่อคำสั่งกับ Discord ก่อน (ผ่าน REST API ของ discord.js) แล้วบอทจึงรับและตอบได้ บทนี้สอนส่วนการรับและตอบ',
      r'''client.on(Events.InteractionCreate, async (interaction) => {
  if (!interaction.isChatInputCommand()) return;
  if (interaction.commandName === "ping") {
    await interaction.reply("Pong!");
  }
});''',
      [
        ('InteractionCreate', 'เหตุการณ์เมื่อมีคนใช้คำสั่งหรือกดปุ่ม'),
        ('isChatInputCommand', 'กรองเฉพาะ slash command'),
        ('commandName', 'ชื่อคำสั่งที่ถูกเรียก'),
        ('reply', 'ตอบกลับผู้เรียก'),
      ],
    ),
  ],
  'js-commands': [
    GuideSection(
      r'อ่านข้อความ',
      r'ต้องเปิด GatewayIntentBits.MessageContent ทั้งในโค้ดและใน Developer Portal',
      r'''client.on(Events.MessageCreate, async (message) => {
  if (message.author.bot) return;
  if (message.content === "!ping") await message.reply("pong");
});''',
      [
        (r'message.content', r'ข้อความที่พิมพ์'),
        (r'author.bot', r'คนส่งเป็นบอทไหม'),
      ],
    ),
  ],
  'js-events': [
    GuideSection(
      r'รอเหตุการณ์',
      r'ใช้ client.on เพื่อบอกว่าเมื่อเกิดอะไรให้ทำอะไร',
      r'''client.once(Events.ClientReady, (c) => console.log(c.user.tag));

client.on(Events.GuildMemberAdd, async (member) => {
  await member.guild.systemChannel?.send(`ยินดีต้อนรับ ${member}`);
});''',
      [
        (r'once', r'ทำครั้งเดียว'),
        (r'on', r'ทำทุกครั้ง'),
        (r'?.', r'ถ้าไม่มีค่าก็ข้าม'),
      ],
    ),
  ],
  'js-embed': [
    GuideSection(
      r'การ์ดข้อความ',
      r'Embed มีหัวข้อ คำอธิบาย สี และช่องข้อมูล',
      r'''const embed = new EmbedBuilder()
  .setTitle("razybot")
  .setColor(0x8b5cf6)
  .addFields({ name: "สมาชิก", value: "10" });
await channel.send({ embeds: [embed] });''',
      [
        (r'setColor', r'สีแถบข้าง'),
        (r'addFields', r'ช่องข้อมูล'),
        (r'embeds', r'ส่งได้หลายอัน'),
      ],
    ),
  ],
  'js-buttons': [
    GuideSection(
      r'สร้างปุ่ม',
      r'สร้างปุ่ม ใส่ในแถว แล้วส่งไปกับข้อความ',
      r'''const button = new ButtonBuilder()
  .setCustomId("hi").setLabel("กดฉัน").setStyle(ButtonStyle.Primary);
const row = new ActionRowBuilder().addComponents(button);
await channel.send({ content: "ลองกด", components: [row] });''',
      [(r'setCustomId', r'รหัสของปุ่ม'), (r'components', r'แถวที่จะแนบ')],
    ),
    GuideSection(
      r'ตอบเมื่อกด',
      r'การกดปุ่มมาเป็น interaction ใช้ MessageFlags.Ephemeral ถ้าให้เห็นคนเดียว',
      r'''client.on(Events.InteractionCreate, async (interaction) => {
  if (!interaction.isButton()) return;
  await interaction.reply({ content: "กดแล้ว", flags: MessageFlags.Ephemeral });
});''',
      [(r'isButton', r'เป็นการกดปุ่มไหม')],
    ),
  ],
  'js-forms': [
    GuideSection(
      r'เมนูเลือก',
      r'สร้างเมนู ใส่ในแถว แล้วส่งไปกับข้อความ เมื่อเลือกจะมา interaction',
      r'''const menu = new StringSelectMenuBuilder()
  .setCustomId("color")
  .setPlaceholder("เลือกสี")
  .addOptions({ label: "แดง", value: "red" }, { label: "ฟ้า", value: "blue" });
const row = new ActionRowBuilder().addComponents(menu);
await channel.send({ content: "เลือกเลย", components: [row] });

// เมื่อมีคนเลือก
if (interaction.isStringSelectMenu()) {
  await interaction.reply(interaction.values[0]);
}''',
      [
        (r'addOptions', r'ตัวเลือกในเมนู'),
        (r'values[0]', r'ค่าที่ผู้ใช้เลือก'),
      ],
    ),
    GuideSection(
      r'ฟอร์ม',
      r'Modal เปิดได้จาก interaction เท่านั้น ช่องกรอกต้องอยู่ในแถวของตัวเอง',
      r'''const modal = new ModalBuilder().setCustomId("report").setTitle("แจ้งปัญหา");
const input = new TextInputBuilder()
  .setCustomId("detail").setLabel("รายละเอียด").setStyle(TextInputStyle.Paragraph);
modal.addComponents(new ActionRowBuilder().addComponents(input));
await interaction.showModal(modal);

// เมื่อกดส่ง
if (interaction.isModalSubmit()) {
  const text = interaction.fields.getTextInputValue("detail");
  await interaction.reply({ content: "รับแล้ว", flags: MessageFlags.Ephemeral });
}''',
      [
        (r'showModal', r'เปิดฟอร์ม'),
        (r'isModalSubmit', r'เป็นการกดส่งฟอร์มไหม'),
        (r'getTextInputValue', r'อ่านค่าที่กรอก'),
      ],
    ),
  ],
  'js-data': [
    GuideSection(
      r'object เก็บข้อมูลเป็นคู่',
      r'object จับคู่ "คีย์" กับ "ค่า" ใช้เก็บคะแนนของสมาชิกแต่ละคนได้',
      r'''const scores = {};
scores["123"] = (scores["123"] ?? 0) + 1;
console.log(scores);''',
      [(r'{}', r'object ว่าง'), (r'??', r'ถ้าไม่มีค่า ให้ใช้ค่าทางขวา')],
    ),
    GuideSection(
      r'บันทึกลงไฟล์ JSON',
      r'ข้อมูลหายเมื่อปิดบอท ถ้าอยากให้อยู่ต่อต้องเขียนลงไฟล์',
      r'''const fs = require("node:fs");

fs.writeFileSync("scores.json", JSON.stringify(scores));

const data = JSON.parse(fs.readFileSync("scores.json", "utf8"));''',
      [
        (r'JSON.stringify', r'แปลง object เป็นข้อความ'),
        (r'JSON.parse', r'แปลงข้อความกลับเป็น object'),
        (r'writeFileSync', r'เขียนไฟล์'),
      ],
    ),
  ],
  'js-project-welcome': [
    GuideSection(
      r'เตรียมสิทธิ์ให้เห็นสมาชิกใหม่',
      r'ต้องเปิด Server Members Intent ทั้งใน Developer Portal (หน้า Bot) และในโค้ด',
      r'''const client = new Client({
  intents: [GatewayIntentBits.Guilds, GatewayIntentBits.GuildMembers],
});''',
      [(r'GuildMembers', r'ขอรับข้อมูลสมาชิก')],
    ),
    GuideSection(
      r'ทักสมาชิกใหม่',
      r'GuildMemberAdd ทำงานทุกครั้งที่มีคนเข้าเซิร์ฟเวอร์ ส่งข้อความไปที่ห้องระบบ (ถ้าไม่ได้ตั้งไว้จะเป็น null ควรเช็กก่อน)',
      r'''client.on(Events.GuildMemberAdd, async (member) => {
  const channel = member.guild.systemChannel;
  if (channel) await channel.send(`ยินดีต้อนรับ ${member}`);
});''',
      [
        (r'member.guild', r'เซิร์ฟเวอร์ที่สมาชิกเข้ามา'),
        (r'systemChannel', r'ห้องระบบ'),
        (r'${member}', r'แท็กชื่อสมาชิก'),
      ],
    ),
  ],
  'js-project-levels': [
    GuideSection(
      r'ให้ XP ทุกข้อความ',
      r'ต้องเปิด Message Content Intent ทั้งในโค้ดและใน Developer Portal แล้วใช้ MessageCreate เพิ่ม XP ให้ผู้ส่ง อย่านับข้อความของบอท',
      r'''const xp = {};

client.on(Events.MessageCreate, (message) => {
  if (message.author.bot) return;
  const id = message.author.id;
  xp[id] = (xp[id] ?? 0) + 5;
});''',
      [
        (r'message.author.bot', r'เป็นจริงถ้าผู้ส่งเป็นบอท'),
        (r'?? 0', r'ถ้ายังไม่มี XP เริ่มที่ 0'),
      ],
    ),
    GuideSection(
      r'คำนวณเลเวล',
      r'หาเลเวลจาก XP ด้วยการหารแล้วตัดทศนิยม',
      r'''const points = xp[message.author.id] ?? 0;
const level = Math.floor(points / 100) + 1;''',
      [(r'Math.floor', r'ตัดทศนิยมทิ้ง'), (r'+ 1', r'เริ่มนับจากเลเวล 1')],
    ),
  ],
  'js-project-game': [
    GuideSection(
      r'เกมทายเลข',
      r'สุ่มเลขลับไว้ครั้งเดียวนอกฟังก์ชัน แล้วให้ผู้เล่นทายด้วย /guess ถ้าทายถูกให้สุ่มเลขใหม่',
      r'''let secret = Math.floor(Math.random() * 10) + 1;

// ในตัวรับ slash command ชื่อ guess
const n = interaction.options.getInteger("number");
if (n === secret) {
  await interaction.reply("ถูกต้อง!");
  secret = Math.floor(Math.random() * 10) + 1;
} else {
  await interaction.reply("ผิด ลองใหม่");
}''',
      [
        (r'Math.random()', r'ได้เลขทศนิยม 0 ถึงน้อยกว่า 1'),
        (r'getInteger', r'อ่านตัวเลขที่ผู้เล่นพิมพ์'),
        (r'let secret', r'ใช้ let เพราะค่าเปลี่ยนได้'),
      ],
    ),
  ],
  'js-roles': [
    GuideSection(
      r'จัดการยศ',
      r'หา role จาก cache แล้วเพิ่มหรือถอด',
      r'''const role = guild.roles.cache.find((r) => r.name === "นักเรียน");
await member.roles.add(role);
await member.roles.remove(role);''',
      [(r'cache', r'ข้อมูลที่บอทจำไว้'), (r'roles.add', r'ให้ยศ')],
    ),
  ],
  'js-tasks': [
    GuideSection(
      r'ตั้งเวลา',
      r'JavaScript ใช้ setInterval เริ่มหลังบอทออนไลน์',
      r'''client.once(Events.ClientReady, () => {
  const timer = setInterval(() => console.log("ครบ 10 นาที"), 600000);
});''',
      [(r'setInterval', r'ทำซ้ำ'), (r'600000', r'10 นาที หน่วยมิลลิวินาที')],
    ),
  ],
  'js-errors': [
    GuideSection(
      r'try และ catch',
      r'คำสั่งที่ติดต่อ Discord อาจพังเพราะไม่มีสิทธิ์',
      r'''try {
  await message.delete();
} catch (error) {
  console.error(error);
}''',
      [(r'try', r'ลองทำ'), (r'catch', r'ทำเมื่อพัง')],
    ),
  ],
  'js-sqlite': [
    GuideSection(
      r'เปิดฐานข้อมูล',
      r'SQLite เก็บข้อมูลในไฟล์เดียว บอทปิดแล้วเปิดใหม่ข้อมูลยังอยู่ ติดตั้งด้วย npm install better-sqlite3',
      r'''const Database = require("better-sqlite3");

const db = new Database("bot.db");''',
      [(r'require', r'นำเข้าไลบรารี'), (r'Database', r'เปิดหรือสร้างไฟล์')],
    ),
    GuideSection(
      r'สร้างตาราง',
      r'คอลัมน์คือชนิดข้อมูล แถวคือหนึ่งคน รหัสสมาชิกเก็บเป็น TEXT เพราะยาวเกินความแม่นยำของ Number',
      r'''db.exec(`
CREATE TABLE IF NOT EXISTS scores (
  user_id TEXT PRIMARY KEY,
  xp      INTEGER NOT NULL
)`);''',
      [(r'IF NOT EXISTS', r'ไม่สร้างซ้ำ'), (r'PRIMARY KEY', r'ห้ามซ้ำ')],
    ),
  ],
  'js-sqlite-safe': [
    GuideSection(
      r'prepare และ ?',
      r'ห้ามต่อข้อความจากผู้ใช้เข้าไปใน SQL ให้เตรียมคำสั่งด้วย prepare แล้วส่งค่าแยก',
      r'''const row = db.prepare("SELECT xp FROM scores WHERE user_id = ?").get(id);
const xp = row ? row.xp : 0;''',
      [(r'?', r'ช่องรอใส่ค่า'), (r'get', r'หนึ่งแถว หรือ undefined')],
    ),
    GuideSection(
      r'upsert และจัดอันดับ',
      r'run ใช้แก้ข้อมูล all ใช้อ่านหลายแถว',
      r'''db.prepare(`
INSERT INTO scores VALUES (?, 5)
ON CONFLICT(user_id) DO UPDATE SET xp = xp + 5`).run(id);

const top = db.prepare("SELECT * FROM scores ORDER BY xp DESC LIMIT 5").all();''',
      [(r'ON CONFLICT', r'เมื่อคีย์ซ้ำ'), (r'all', r'ได้เป็นอาร์เรย์')],
    ),
  ],
  'js-async': [
    GuideSection(
      r'บอททำหลายอย่างสลับกัน',
      r'await คือจุดที่ยอมให้งานอื่นแทรกเข้ามา งานคำนวณยาวที่ไม่มี await จะทำให้บอททั้งตัวค้าง',
      r'''const { setTimeout: sleep } = require("node:timers/promises");

async function remind(channel) {
  await channel.send("จะเตือนใน 10 วินาที");
  await sleep(10000);
  await channel.send("ครบเวลาแล้ว");
}''',
      [(r'async', r'ฟังก์ชันที่รอได้'), (r'await sleep', r'พักโดยไม่ค้าง')],
    ),
    GuideSection(
      r'งานนานกับ slash command',
      r'ตอบ interaction ภายในประมาณ 3 วินาที ถ้าไม่ทันให้ deferReply ก่อน แล้ว editReply ภายหลัง',
      r'''async function execute(interaction) {
  await interaction.deferReply();
  await sleep(10000);
  await interaction.editReply("รายงานเสร็จแล้ว");
}''',
      [(r'deferReply', r'ขอเวลา'), (r'editReply', r'ใส่คำตอบจริง')],
    ),
  ],
  'js-slash-pro': [
    GuideSection(
      r'ตัวเลือกที่ Discord ตรวจให้',
      r'กำหนดชนิดและช่วงของค่า Discord จะกันค่าผิดตั้งแต่ตอนพิมพ์',
      r'''const { SlashCommandBuilder } = require("discord.js");

const command = new SlashCommandBuilder()
  .setName("add")
  .setDescription("เพิ่มคะแนน")
  .addIntegerOption((o) => o.setName("amount").setDescription("จำนวน")
    .setMinValue(1).setMaxValue(100).setRequired(true));''',
      [(r'addIntegerOption', r'ช่องจำนวนเต็ม'), (r'setRequired', r'ต้องกรอก')],
    ),
    GuideSection(
      r'อ่านค่า สิทธิ์ และตอบแบบส่วนตัว',
      r'setDefaultMemberPermissions ซ่อนคำสั่งจากคนที่ไม่มีสิทธิ์ หลังแก้คำสั่งต้อง deploy ใหม่',
      r'''const { PermissionFlagsBits, MessageFlags } = require("discord.js");

command.setDefaultMemberPermissions(PermissionFlagsBits.Administrator);

async function execute(interaction) {
  const amount = interaction.options.getInteger("amount");
  await interaction.reply({ content: `+${amount}`, flags: MessageFlags.Ephemeral });
}''',
      [(r'getInteger', r'อ่านค่าที่กรอก'), (r'Ephemeral', r'เห็นคนเดียว')],
    ),
  ],
  'py-mod': [
    GuideSection(
      r'ตรวจสิทธิ์เสมอ',
      r'คำสั่งดูแลเซิร์ฟเวอร์ต้องจำกัดคนใช้ และบอทต้องมีสิทธิ์นั้นด้วย',
      r'''@bot.command()
@commands.has_permissions(kick_members=True)
async def kick(ctx, member: discord.Member):
    await member.kick()
    await ctx.send("เตะแล้ว")''',
      [
        (r'has_permissions', r'สิทธิ์ของคนสั่ง'),
        (r'discord.Member', r'แปลง @ชื่อ เป็นสมาชิกให้'),
      ],
    ),
    GuideSection(
      r'ปิดปากและลบข้อความ',
      r'timeout ใช้ timedelta ส่วน purge ลบทีละหลายข้อความ',
      r'''import datetime

@bot.command()
@commands.has_permissions(moderate_members=True)
async def mute(ctx, member: discord.Member):
    await member.timeout(datetime.timedelta(minutes=10))

@bot.command()
@commands.has_permissions(manage_messages=True)
async def clear(ctx):
    await ctx.channel.purge(limit=10)''',
      [(r'timeout', r'ปิดปากชั่วคราว'), (r'purge', r'ลบหลายข้อความ')],
    ),
  ],
  'py-economy': [
    GuideSection(
      r'เหรียญใน dict',
      r'เริ่มจาก dict ก่อน แล้วค่อยย้ายไปฐานข้อมูลเมื่อต้องการให้ข้อมูลอยู่ถาวร',
      r'''coins = {}

@bot.command()
@commands.cooldown(1, 86400, commands.BucketType.user)
async def daily(ctx):
    uid = ctx.author.id
    coins[uid] = coins.get(uid, 0) + 50
    await ctx.send(f"มี {coins[uid]} เหรียญ")''',
      [
        (r'cooldown', r'ใช้ได้วันละครั้ง'),
        (r'get(uid, 0)', r'ไม่มีก็เริ่มที่ 0'),
      ],
    ),
    GuideSection(
      r'บอกคนใช้ว่าต้องรอ',
      r'เมื่อติดคูลดาวน์ จะเกิด error ให้จับแล้วตอบอย่างสุภาพ',
      r'''@daily.error
async def daily_error(ctx, error):
    if isinstance(error, commands.CommandOnCooldown):
        await ctx.send(f"รออีก {int(error.retry_after)} วินาที")''',
      [(r'retry_after', r'เวลาที่เหลือ')],
    ),
  ],
  'js-mod': [
    GuideSection(
      r'ตรวจสิทธิ์เสมอ',
      r'ตรวจสิทธิ์ของคนสั่งก่อนทุกครั้ง และบอทต้องมีสิทธิ์นั้นด้วย',
      r'''const { PermissionFlagsBits } = require("discord.js");

async function execute(interaction) {
  if (!interaction.memberPermissions.has(PermissionFlagsBits.KickMembers)) {
    return interaction.reply("ไม่มีสิทธิ์");
  }
  const member = interaction.options.getMember("target");
  await member.kick();
  await interaction.reply("เตะแล้ว");
}''',
      [
        (r'memberPermissions', r'สิทธิ์ของคนสั่ง'),
        (r'getMember', r'สมาชิกที่เลือก'),
      ],
    ),
    GuideSection(
      r'ปิดปากและลบข้อความ',
      r'timeout รับมิลลิวินาที bulkDelete ลบทีละหลายข้อความ',
      r'''async function tidy(member, channel) {
  await member.timeout(10 * 60 * 1000);
  await channel.bulkDelete(10);
}''',
      [(r'timeout', r'ปิดปากชั่วคราว'), (r'bulkDelete', r'ลบหลายข้อความ')],
    ),
  ],
  'js-economy': [
    GuideSection(
      r'จำเวลาและเหรียญ',
      r'ใช้ Map จับคู่รหัสสมาชิกกับค่า',
      r'''const coins = new Map();
const last = new Map();

async function daily(interaction) {
  const id = interaction.user.id;
  const now = Date.now();
  if (now - (last.get(id) ?? 0) < 86400000) {
    return interaction.reply("รอพรุ่งนี้");
  }
  last.set(id, now);
  coins.set(id, (coins.get(id) ?? 0) + 50);
  await interaction.reply(`มี ${coins.get(id)} เหรียญ`);
}''',
      [(r'Map', r'ตารางคีย์กับค่า'), (r'??', r'ใช้ค่าหลังถ้าไม่มี')],
    ),
  ],
};
