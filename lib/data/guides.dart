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
};
