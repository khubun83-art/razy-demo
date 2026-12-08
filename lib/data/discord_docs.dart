import 'package:flutter/material.dart';

import 'guides.dart';

/// One category of the discord.py reading library.
class DocCategory {
  const DocCategory(this.title, this.subtitle, this.icon, this.sections);

  final String title;
  final String subtitle;
  final IconData icon;
  final List<GuideSection> sections;
}

/// Thai summaries written for discord.py 2.7.
const discordDocs = <DocCategory>[
  DocCategory(
    'ติดตั้งและเริ่มต้น',
    'pip, Token, รันบอท',
    Icons.download_rounded,
    [
      GuideSection(
        'ติดตั้ง',
        'ต้องมี Python 3.8 ขึ้นไป (3.7 ลงไปใช้ไม่ได้) เลือกคำสั่งตามระบบของคุณ',
        '''# Windows
py -3 -m pip install -U discord.py

# macOS / Linux
python3 -m pip install -U discord.py''',
        [('-U', 'อัปเดตเป็นรุ่นล่าสุดถ้าเคยติดตั้งแล้ว')],
      ),
      GuideSection(
        'Virtual Environment (แนะนำ)',
        'แยกไลบรารีของแต่ละโปรเจกต์ไม่ให้ปนกัน ทำในโฟลเดอร์ของบอท ตัวอย่างบน Windows Command Prompt',
        r'''py -3 -m venv bot-env
bot-env\Scripts\activate.bat
pip install -U discord.py''',
        [
          ('venv bot-env', 'สร้างสภาพแวดล้อมชื่อ bot-env'),
          (
            'activate',
            'เปิดใช้ บน macOS / Linux ใช้ source bot-env/bin/activate',
          ),
          ('pip', 'หลัง activate ให้ใช้ pip ตรงๆ เพราะ py -3 จะไม่ใช้ venv'),
        ],
      ),
      GuideSection(
        'ใช้ระบบเสียง (ไม่บังคับ)',
        'ติดตั้งเพิ่มเมื่อบอทต้องเข้าห้องเสียง บน Linux ต้องติดตั้งแพ็กเกจ libffi-dev, libnacl-dev และ python3-dev ก่อน',
        'pip install -U "discord.py[voice]"',
      ),
      GuideSection(
        'อ้างอิง',
        'หน้าติดตั้งของเอกสารทางการ กดค้างเพื่อคัดลอกลิงก์',
        'https://discordpy.readthedocs.io/en/stable/intro.html',
      ),
      GuideSection('บอทพื้นฐาน', 'โครงที่เล็กที่สุด Token อ่านจาก environment variable ชื่อ DISCORD_TOKEN', r'''import os
import discord

intents = discord.Intents.default()
client = discord.Client(intents=intents)

@client.event
async def on_ready():
    print(f"Logged in as {client.user}")

client.run(os.environ["DISCORD_TOKEN"])'''),
      GuideSection(
        'เอกสารทางการ',
        'ฉบับเต็มเป็นภาษาอังกฤษ กดค้างเพื่อคัดลอกลิงก์',
        'https://discordpy.readthedocs.io/en/stable/',
      ),
    ],
  ),
  DocCategory('Intents', 'สิทธิ์รับข้อมูล', Icons.tune_rounded, [
    GuideSection(
      'เปิด Intents',
      'บอกว่าบอทต้องการรับข้อมูลอะไร สามตัวในรายการนี้เป็นแบบพิเศษ ต้องเปิดใน Developer Portal ด้วย',
      '''intents = discord.Intents.default()
intents.message_content = True
intents.members = True''',
      [
        ('message_content', 'อ่านเนื้อหาข้อความ'),
        ('members', 'สมาชิกเข้า ออก และรายชื่อ'),
        ('presences', 'สถานะออนไลน์'),
      ],
    ),
  ]),
  DocCategory('Events', 'เหตุการณ์ต่างๆ', Icons.notifications_rounded, [
    GuideSection('วิธีรับ Event', 'เขียนฟังก์ชัน async ชื่อตรงกับเหตุการณ์ แล้วใส่ @client.event (หรือ @bot.event)', r'''@client.event
async def on_message_delete(message):
    print(f"ถูกลบ: {message.content}")'''),
    GuideSection('Event ที่ใช้บ่อย', 'ชื่อและเวลาที่ถูกเรียก', null, [
      ('on_ready()', 'บอทพร้อมใช้งาน อาจถูกเรียกมากกว่าครั้งเดียว'),
      ('on_message(message)', 'มีข้อความใหม่'),
      ('on_message_edit(before, after)', 'ข้อความถูกแก้'),
      ('on_message_delete(message)', 'ข้อความถูกลบ'),
      ('on_member_join(member)', 'สมาชิกเข้า'),
      ('on_member_remove(member)', 'สมาชิกออก'),
      ('on_reaction_add(reaction, user)', 'มีคนกดอีโมจิ'),
    ]),
  ]),
  DocCategory('ข้อความ', 'ส่ง ตอบ แก้ ลบ', Icons.chat_rounded, [
    GuideSection(
      'ทำงานกับข้อความ',
      'ใช้ใน on_message หรือฟังก์ชันที่มี object message',
      '''sent = await message.channel.send("สวัสดี")
await sent.edit(content="สวัสดีครับ")
await message.reply("ได้รับแล้ว")
await message.add_reaction("👍")
await sent.delete()''',
      [
        ('channel.send', 'ส่งข้อความในห้อง และคืน object ข้อความ'),
        ('edit', 'แก้ข้อความของบอท'),
        ('reply', 'ตอบกลับโดยอ้างข้อความเดิม'),
        ('add_reaction', 'กดอีโมจิ'),
        ('delete', 'ลบข้อความ (ลบของคนอื่นต้องมีสิทธิ์ Manage Messages)'),
      ],
    ),
  ]),
  DocCategory('คำสั่ง Prefix', 'commands.Bot', Icons.terminal_rounded, [
    GuideSection(
      'สร้างคำสั่ง',
      'ต้องเปิด message_content',
      r'''from discord.ext import commands

bot = commands.Bot(command_prefix="!", intents=intents)

@bot.command(name="hi")
async def say_hi(ctx, member: discord.Member):
    await ctx.send(f"หวัดดี {member.mention}")''',
      [
        ('name="hi"', 'ตั้งชื่อคำสั่งต่างจากชื่อฟังก์ชัน'),
        ('ctx', 'ข้อมูลการเรียกคำสั่ง'),
        ('discord.Member', 'แปลงข้อความที่แท็กเป็นสมาชิกให้'),
      ],
    ),
    GuideSection(
      'จำกัดคนใช้',
      'ใส่ decorator ตรวจสิทธิ์ก่อนรันคำสั่ง',
      '''@bot.command()
@commands.has_permissions(manage_messages=True)
async def clear(ctx, amount: int):
    await ctx.channel.purge(limit=amount + 1)''',
      [
        ('has_permissions', 'ผู้ใช้ต้องมีสิทธิ์นี้'),
        ('purge', 'ลบหลายข้อความ บอทต้องมีสิทธิ์ Manage Messages'),
      ],
    ),
  ]),
  DocCategory('Slash Command', 'app_commands', Icons.bolt_rounded, [
    GuideSection(
      'คำสั่ง / พร้อมตัวเลือก',
      'ใช้กับ commands.Bot ซึ่งมี bot.tree ให้แล้ว',
      r'''@bot.tree.command(description="บวกเลข")
async def add(interaction: discord.Interaction, a: int, b: int):
    await interaction.response.send_message(f"{a + b}", ephemeral=True)

@bot.event
async def setup_hook():
    await bot.tree.sync()''',
      [
        ('bot.tree.command', 'ลงทะเบียน slash command'),
        ('a: int', 'กลายเป็นช่องกรอกตัวเลข'),
        ('ephemeral=True', 'เห็นเฉพาะคนเรียก'),
        ('tree.sync', 'ส่งรายการคำสั่งขึ้น Discord'),
      ],
    ),
  ]),
  DocCategory('Embed', 'ข้อความแบบการ์ด', Icons.dashboard_rounded, [
    GuideSection(
      'สร้าง Embed',
      'ใช้ในคำสั่งที่มี ctx',
      '''card = discord.Embed(
    title="กติกา",
    description="อ่านก่อนใช้งาน",
    color=discord.Color.blue(),
)
card.add_field(name="ข้อ 1", value="สุภาพ", inline=False)
card.set_footer(text="razybot")
await ctx.send(embed=card)''',
      [
        ('title / description', 'หัวข้อและเนื้อหา'),
        ('color', 'สีแถบด้านข้าง'),
        ('add_field', 'ช่องข้อมูล inline=False คือขึ้นบรรทัดใหม่'),
      ],
    ),
  ]),
  DocCategory('ปุ่มกด', 'discord.ui.View', Icons.smart_button_rounded, [
    GuideSection(
      'ส่งข้อความพร้อมปุ่ม',
      'สร้างคลาสสืบทอด View แล้วใส่ฟังก์ชันของแต่ละปุ่ม',
      '''class Hello(discord.ui.View):
    @discord.ui.button(label="กดฉัน", style=discord.ButtonStyle.primary)
    async def press(self, interaction, button):
        await interaction.response.send_message("กดแล้ว!")

@bot.command()
async def button(ctx):
    await ctx.send("ลองกดดู", view=Hello())''',
      [
        ('discord.ui.View', 'กล่องที่เก็บปุ่ม ปกติหมดอายุใน 180 วินาที'),
        ('discord.ui.button', 'ทำให้ฟังก์ชันเป็นปุ่ม'),
        ('view=', 'แนบปุ่มไปกับข้อความ'),
      ],
    ),
  ]),
  DocCategory('เซิร์ฟเวอร์และยศ', 'guild, member, role', Icons.groups_rounded, [
    GuideSection(
      'แจกยศ',
      'บอทต้องมีสิทธิ์ Manage Roles และยศของบอทต้องอยู่สูงกว่ายศที่แจก',
      r'''@bot.command()
async def member(ctx):
    role = discord.utils.get(ctx.guild.roles, name="Member")
    if role is None:
        await ctx.send("ไม่พบยศ Member")
        return
    await ctx.author.add_roles(role)
    await ctx.send(f"ให้ยศ {role.name} แล้ว")''',
      [
        ('ctx.guild', 'เซิร์ฟเวอร์ที่เรียกคำสั่ง'),
        ('discord.utils.get', 'ค้นหาจากชื่อ'),
        ('add_roles', 'เพิ่มยศให้สมาชิก'),
      ],
    ),
  ]),
  DocCategory('งานตามเวลา', 'ext.tasks', Icons.schedule_rounded, [
    GuideSection(
      'ทำซ้ำทุกช่วงเวลา',
      'เช่น แจ้งเตือนทุก 60 นาที เปลี่ยนเลข CHANNEL_ID เป็นรหัสห้องของคุณ',
      '''from discord.ext import tasks

CHANNEL_ID = 123456789012345678

@tasks.loop(minutes=60)
async def remind():
    channel = bot.get_channel(CHANNEL_ID)
    if channel:
        await channel.send("ดื่มน้ำด้วยนะ")

@bot.event
async def on_ready():
    if not remind.is_running():
        remind.start()''',
      [
        ('tasks.loop', 'กำหนดรอบเวลา'),
        ('start', 'เริ่มทำงาน'),
        ('is_running', 'กันการเริ่มซ้ำเมื่อ on_ready ถูกเรียกอีก'),
      ],
    ),
  ]),
  DocCategory('จัดการ Error', 'บอทไม่ตอบทำไง', Icons.bug_report_rounded, [
    GuideSection(
      'ดักข้อผิดพลาดของคำสั่ง',
      'ใช้ตอบผู้ใช้เมื่อพิมพ์ผิดหรือไม่มีสิทธิ์',
      r'''@bot.event
async def on_command_error(ctx, error):
    if isinstance(error, commands.MissingRequiredArgument):
        await ctx.send("พิมพ์ข้อมูลไม่ครบ")
    elif isinstance(error, commands.MissingPermissions):
        await ctx.send("คุณไม่มีสิทธิ์")
    else:
        print(f"Error: {error}")''',
    ),
    GuideSection('ปัญหาที่พบบ่อย', 'เช็กตามนี้ก่อน', null, [
      ('บอทไม่ตอบคำสั่ง', 'เปิด message_content ทั้งในโค้ดและ Portal'),
      ('LoginFailure', 'Token ผิดหรือถูก reset แล้ว'),
      ('PrivilegedIntentsRequired', 'ยังไม่ได้เปิด intent ใน Portal'),
      ('Forbidden', 'บอทไม่มีสิทธิ์ในห้องหรือเซิร์ฟเวอร์'),
      (
        'ไม่เห็น slash command',
        'ยังไม่ได้ sync หรือเชิญบอทโดยไม่มี applications.commands',
      ),
    ]),
  ]),
];
