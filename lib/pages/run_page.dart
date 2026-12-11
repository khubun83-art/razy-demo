import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/en_ui.dart';
import '../data/error_help.dart';
import '../data/slash_snippets.dart';
import '../state/bot_token.dart';
import '../state/token_vault.dart';
import '../widgets/smooth_page_route.dart';
import '../widgets/token_dialogs.dart';
import 'dev_portal_page.dart';
import 'token_page.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';

const botTemplate = r'''import os
import discord
from discord.ext import commands

intents = discord.Intents.default()
intents.message_content = True
bot = commands.Bot(command_prefix="!", intents=intents)


@bot.event
async def on_ready():
    print(f"บอทออนไลน์แล้ว: {bot.user}")


@bot.command()
async def ping(ctx):
    await ctx.send("pong")


bot.run(os.environ["DISCORD_TOKEN"])
''';

/// Ready-made discord.py pieces, inserted above `bot.run`.
const botSnippets = {
  'คำสั่ง': r'''@bot.command()
async def hello(ctx):
    await ctx.send(f"สวัสดี {ctx.author.mention}")
''',
  'ตอบข้อความ': r'''@bot.listen()
async def on_message(message):
    if not message.author.bot and "สวัสดี" in message.content:
        await message.reply("ว่าไง!")
''',
  'Slash': r'''@bot.tree.command(description="ทักทาย")
async def hi(interaction: discord.Interaction):
    await interaction.response.send_message("hi!")


@bot.command()
async def sync(ctx):
    # พิมพ์ !sync หนึ่งครั้ง เพื่อให้ Discord เห็นคำสั่ง /
    await bot.tree.sync()
    await ctx.send("sync แล้ว")
''',
  'Embed': r'''@bot.command()
async def info(ctx):
    embed = discord.Embed(title="razybot", description="บอทของฉัน")
    embed.add_field(name="เซิร์ฟเวอร์", value=ctx.guild.name)
    await ctx.send(embed=embed)
''',
  'ปุ่มกด': r'''class MyView(discord.ui.View):
    @discord.ui.button(label="กดฉัน", style=discord.ButtonStyle.primary)
    async def press(self, interaction, button):
        await interaction.response.send_message("กดแล้ว!", ephemeral=True)


@bot.command()
async def button(ctx):
    await ctx.send("ลองกดดู", view=MyView())
''',
};

/// Puts [snippet] before the `bot.run` line, or at the end without one.
String insertSnippet(String code, String snippet) {
  final at = code.indexOf('bot.run(');
  if (at < 0) return '$code\n\n$snippet';
  return '${code.substring(0, at)}$snippet\n\n${code.substring(at)}';
}

/// Edit Python and run it with the interpreter built into the app.
class RunPage extends StatefulWidget {
  const RunPage({super.key, this.code = botTemplate});

  final String code;

  @override
  State<RunPage> createState() => _RunPageState();
}

class _RunPageState extends State<RunPage> {
  static const _python = MethodChannel('razybot/python');

  late final _code = TextEditingController(text: widget.code);
  final _line = TextEditingController();
  Timer? _poll;
  bool _running = false;
  String _output = '';

  @override
  void initState() {
    super.initState();
    // A bot started earlier keeps running while other pages are open.
    _call('state', quiet: true);
    _loadSaved();
  }

  List<String> _saved = const [];

  /// Counts up so the token box shows a newly unlocked token.
  int _filled = 0;

  Future<void> _loadSaved() async {
    final names = await tokenVault.names();
    if (mounted) setState(() => _saved = names);
  }

  /// Unlocks a saved token into the box, until the app closes.
  Future<void> _fill(String name) async {
    final password = await unlockTokens(context);
    if (password == null || !mounted) return;
    final token = await tokenVault.read(name, password);
    if (!mounted) return;
    setState(() {
      if (token == null) {
        _output = trData(context, 'รหัสผ่านไม่ถูกต้อง');
      } else {
        botToken = token;
        _filled++;
        _output = 'ใส่ Token "$name" แล้ว กดรันบอทได้';
      }
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    _code.dispose();
    _line.dispose();
    super.dispose();
  }

  Future<void> _call(
    String method, {
    Map<String, String>? arguments,
    bool quiet = false,
  }) async {
    try {
      final state = await _python.invokeMapMethod<String, Object>(
        method,
        arguments,
      );
      if (!mounted || state == null) return;
      setState(() {
        _running = state['running'] == true;
        _output = state['output'] as String? ?? '';
      });
      if (_running) {
        _poll ??= Timer.periodic(
          const Duration(milliseconds: 500),
          (_) => _call('state'),
        );
      } else {
        _poll?.cancel();
        _poll = null;
      }
    } catch (error) {
      _poll?.cancel();
      _poll = null;
      if (!mounted || quiet) return;
      setState(() {
        _running = false;
        _output = 'รัน Python ไม่ได้ (ใช้ได้บน Android เท่านั้น)\n$error';
      });
    }
  }

  Future<void> _run() async {
    FocusScope.of(context).unfocus();
    var token = botToken.trim();
    if (token.isEmpty && _code.text.contains('DISCORD_TOKEN')) {
      final names = await tokenVault.names();
      if (names.isEmpty) {
        if (mounted) {
          setState(
            () => _output = trData(
              context,
              'ใส่ Token ของบอทในช่องด้านบนก่อนรัน',
            ),
          );
        }
        return;
      }
      if (!mounted) return;
      final name = await pickToken(context, names);
      if (name == null || !mounted) return;
      // Asked every time: a saved token is never kept unlocked.
      final password = await unlockTokens(context);
      if (password == null || !mounted) return;
      setState(() => _output = trData(context, 'กำลังปลดล็อก...'));
      final saved = await tokenVault.read(name, password);
      if (!mounted) return;
      if (saved == null) {
        setState(() => _output = trData(context, 'รหัสผ่านไม่ถูกต้อง'));
        return;
      }
      token = saved;
    }
    setState(() => _output = trData(context, 'กำลังรัน...'));
    await _call('run', arguments: {'code': _code.text, 'token': token});
  }

  /// Swaps the typed `/word` for [snippet]. Code has to sit above `bot.run`
  /// and start at the left edge, otherwise it goes to the usual place.
  void _useSlash(SlashSnippet snippet) {
    final text = _code.text;
    final at = slashAt(text, _code.selection.baseOffset);
    if (at == null) return;
    final before = text.substring(0, at.start);
    final after = text.substring(at.end);
    final here = text[at.start] == '/' && !before.contains('bot.run(');
    if (here) {
      _code.value = TextEditingValue(
        text: '$before${snippet.code}$after',
        selection: TextSelection.collapsed(
          offset: before.length + snippet.code.length,
        ),
      );
    } else {
      _code.text = insertSnippet('$before$after', snippet.code);
    }
  }

  /// Floats at the top of the page while a `/word` is being typed.
  Widget _slashMenu() => ValueListenableBuilder<TextEditingValue>(
    valueListenable: _code,
    builder: (context, value, _) {
      final at = slashAt(value.text, value.selection.baseOffset);
      final found = [
        if (at != null)
          for (final s in slashSnippets)
            if (s.name.startsWith(at.query)) s,
      ];
      if (found.isEmpty) return const SizedBox.shrink();
      return Container(
        constraints: const BoxConstraints(maxHeight: 220),
        margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
        decoration: cardDecoration(context),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          // Tapping an item must not close the keyboard.
          child: TextFieldTapRegion(
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              children: [
                for (final s in found)
                  ListTile(
                    dense: true,
                    title: Text('/${s.name}'),
                    subtitle: Text(trData(context, s.hint)),
                    onTap: () => _useSlash(s),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );

  void _send() {
    final line = _line.text;
    _line.clear();
    _call('send', arguments: {'line': line});
  }

  Widget _panel(Widget child) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.codeBackground,
      borderRadius: BorderRadius.circular(14),
    ),
    child: child,
  );

  static const _mono = TextStyle(
    color: AppColors.codeText,
    fontFamily: codeFont,
    fontFamilyFallback: codeFontFallback,
    fontSize: 13,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(trData(context, 'เขียนบอท discord.py'))),
    body: SafeArea(
      child: Column(
        children: [
          _slashMenu(),
          Expanded(child: _page()),
        ],
      ),
    ),
  );

  Widget _page() => ListView(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    children: [
      if (_saved.isNotEmpty) ...[
        Text(trData(context, 'Token ที่บันทึกไว้ (แตะเพื่อใส่)')),
        Wrap(
          spacing: 8,
          children: [
            for (final name in _saved)
              ActionChip(
                avatar: const Icon(Icons.key_rounded, size: 18),
                label: Text(name),
                onPressed: () => _fill(name),
              ),
          ],
        ),
        const SizedBox(height: 8),
      ],
      TextFormField(
        key: ValueKey(_filled == 0 ? 'bot-token' : 'bot-token-$_filled'),
        initialValue: botToken,
        onChanged: (value) => botToken = value,
        obscureText: true,
        autocorrect: false,
        enableSuggestions: false,
        decoration: InputDecoration(
          labelText: trData(context, 'Token ของบอท'),
          helperText: trData(
            context,
            'เว้นว่างไว้ถ้าให้แอปจำแล้ว (จะถามรหัสผ่าน)',
          ),
          prefixIcon: Icon(Icons.key_rounded),
        ),
      ),
      Wrap(
        spacing: 8,
        children: [
          TextButton.icon(
            onPressed: () async {
              await Navigator.of(context)
                  .push(SmoothPageRoute(const TokenPage()));
              await _loadSaved();
              if (mounted) setState(() => _filled++);
            },
            icon: const Icon(Icons.lock_rounded),
            label: Text(trData(context, 'Token ที่บันทึกไว้')),
          ),
          TextButton.icon(
            onPressed: () =>
                Navigator.of(context)
                    .push(SmoothPageRoute(const DevPortalPage())),
            icon: const Icon(Icons.help_rounded),
            label: Text(trData(context, 'หา Token ยังไง')),
          ),
        ],
      ),
      const SizedBox(height: 10),
      Text(trData(context, 'แทรกโค้ด (หรือพิมพ์ / ที่ต้นบรรทัด)')),
      Wrap(
        spacing: 8,
        children: [
          for (final entry in botSnippets.entries)
            ActionChip(
              avatar: const Icon(Icons.add_rounded, size: 18),
              label: Text(entry.key),
              onPressed: () =>
                  _code.text = insertSnippet(_code.text, entry.value),
            ),
        ],
      ),
      const SizedBox(height: 8),
      _panel(
        TextField(
          key: const ValueKey('code-editor'),
          controller: _code,
          style: _mono,
          minLines: 10,
          maxLines: 20,
          autocorrect: false,
          enableSuggestions: false,
          // Curly quotes and long dashes would break the code.
          smartQuotesType: SmartQuotesType.disabled,
          smartDashesType: SmartDashesType.disabled,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration.collapsed(
            hintText: trData(context, 'โค้ด'),
          ),
        ),
      ),
      const SizedBox(height: 12),
      PrimaryButton(label: trData(context, 'รันบอท'), onPressed: _run),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: _running ? () => _call('stop') : null,
        icon: const Icon(Icons.stop_rounded),
        label: Text(trData(context, 'หยุด')),
      ),
      const SizedBox(height: 12),
      Text(trData(context, 'คอนโซลของบอท')),
      const SizedBox(height: 6),
      _panel(SelectableText(_output.isEmpty ? '—' : _output, style: _mono)),
      for (final tip in explainErrors(_output))
        Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.yellow.withValues(alpha: .15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.yellow),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.lightbulb_rounded, color: AppColors.yellow),
              const SizedBox(width: 8),
              Expanded(child: Text(tip)),
            ],
          ),
        ),
      if (_running && _code.text.contains('input(')) ...[
        const SizedBox(height: 8),
        TextField(
          controller: _line,
          onSubmitted: (_) => _send(),
          autocorrect: false,
          decoration: InputDecoration(
            hintText: trData(context, 'พิมพ์ตอบ input()'),
            suffixIcon: IconButton(
              onPressed: _send,
              icon: const Icon(Icons.send_rounded),
            ),
          ),
        ),
      ],
    ],
  );
}
