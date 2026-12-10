/// A piece of discord.py offered while the learner types `/` in the editor.
class SlashSnippet {
  const SlashSnippet(this.name, this.hint, this.code);

  final String name;
  final String hint;
  final String code;
}

const slashSnippets = <SlashSnippet>[
  SlashSnippet(
    'command',
    'คำสั่ง / ธรรมดา',
    r'''@bot.tree.command(description="ทักทาย")
async def hello(interaction: discord.Interaction):
    await interaction.response.send_message("สวัสดี")
''',
  ),
  SlashSnippet(
    'subcommand',
    'คำสั่งย่อย เช่น /shop buy',
    r'''from discord import app_commands

shop = app_commands.Group(name="shop", description="ร้านค้า")


@shop.command(description="ดูสินค้า")
async def view(interaction: discord.Interaction):
    await interaction.response.send_message("มีดาบกับโล่")


@shop.command(description="ซื้อสินค้า")
async def buy(interaction: discord.Interaction, item: str):
    await interaction.response.send_message(f"ซื้อ {item} แล้ว")


bot.tree.add_command(shop)
''',
  ),
  SlashSnippet('option', 'รับค่าจากผู้ใช้', r'''from discord import app_commands


@bot.tree.command(description="บวกเลข")
async def add(interaction: discord.Interaction, a: app_commands.Range[int, 1, 100], b: int):
    await interaction.response.send_message(str(a + b))
'''),
  SlashSnippet(
    'choices',
    'ให้เลือกจากรายการ',
    r'''from discord import app_commands


@bot.tree.command(description="เลือกสี")
@app_commands.choices(color=[
    app_commands.Choice(name="แดง", value="red"),
    app_commands.Choice(name="เขียว", value="green"),
])
async def paint(interaction: discord.Interaction, color: app_commands.Choice[str]):
    await interaction.response.send_message(color.name)
''',
  ),
  SlashSnippet('sync', 'พิมพ์ !sync ให้ Discord เห็นคำสั่ง', r'''@bot.command()
async def sync(ctx):
    await bot.tree.sync()
    await ctx.send("sync แล้ว")
'''),
];

/// The `/word` being typed on the cursor's line, or null.
({int start, int end, String query})? slashAt(String text, int cursor) {
  if (cursor < 0 || cursor > text.length) return null;
  final start = cursor == 0 ? 0 : text.lastIndexOf('\n', cursor - 1) + 1;
  if (cursor < text.length && text[cursor] != '\n') return null;
  final match = RegExp(r'^[ \t]*/(\w*)$')
      .firstMatch(text.substring(start, cursor));
  if (match == null) return null;
  return (start: start, end: cursor, query: match[1]!.toLowerCase());
}
