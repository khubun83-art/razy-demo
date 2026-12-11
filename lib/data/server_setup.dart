import 'dart:convert';

/// What the learner switched on for `/setup`.
class ServerSetup {
  const ServerSetup({
    this.commandRoom = 'bot-commands',
    this.roleRoom = 'รับยศ',
    this.buttons = true,
    this.roles = const ['สมาชิก'],
    this.questions = const [],
    this.clear = true,
    this.ticket = false,
  });

  /// Empty means no room, and commands work everywhere.
  final String commandRoom;

  /// Empty means no role room.
  final String roleRoom;

  /// Buttons, otherwise emoji reactions.
  final bool buttons;
  final List<String> roles;

  /// Asked by `/register`; at most five.
  final List<String> questions;
  final bool clear;
  final bool ticket;

  String encode() => jsonEncode({
    'commandRoom': commandRoom,
    'roleRoom': roleRoom,
    'buttons': buttons,
    'roles': roles,
    'questions': questions,
    'clear': clear,
    'ticket': ticket,
  });

  /// Reads [encode] back; anything unreadable gives the defaults.
  static ServerSetup decode(String text) {
    try {
      final map = jsonDecode(text) as Map;
      List<String> list(Object? raw, int most) => [
        if (raw is List)
          for (final item in raw.take(most))
            if (item is String && item.trim().isNotEmpty) item.trim(),
      ];
      return ServerSetup(
        commandRoom: map['commandRoom'] as String? ?? '',
        roleRoom: map['roleRoom'] as String? ?? '',
        buttons: map['buttons'] != false,
        roles: list(map['roles'], 10),
        questions: [
          for (final q in list(map['questions'], 5))
            q.length > 45 ? q.substring(0, 45) : q,
        ],
        clear: map['clear'] != false,
        ticket: map['ticket'] == true,
      );
    } catch (_) {
      return const ServerSetup();
    }
  }

  /// Lines for `/help`.
  List<String> get help => [
    '/setup — สร้างห้องและแผงรับยศ (แอดมิน)',
    if (clear) '/clear — ลบข้อความล่าสุด (แอดมิน)',
    if (questions.isNotEmpty) '/register — กรอกข้อมูลแล้วรับยศ',
    if (ticket) '/ticket — เปิดห้องส่วนตัวคุยกับผู้ดูแล',
  ];

  /// Command names `/setup` brings with it.
  static const commands = {'setup', 'clear', 'register', 'ticket'};

  /// Discord channel names: lower case, dashes for spaces.
  static String _room(String text) => text
      .trim()
      .replaceFirst(RegExp('^#'), '')
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), '-');

  /// Keeps buttons working after the bot restarts.
  List<String> get onReady => [
    if (buttons) 'client.add_view(RolePanel())',
    if (ticket) 'client.add_view(CloseTicket())',
  ];

  /// discord.py code; needs `client` and `tree` above it.
  List<String> python() {
    String q(String s) => jsonEncode(s);
    final cmd = _room(commandRoom), panel = _room(roleRoom);
    final lines = <String>[
      '',
      '',
      'COMMAND_ROOM = ${q(cmd)}',
      'ROLE_ROOM = ${q(panel)}',
      'ROLES = ${jsonEncode(roles)}',
      'EMOJIS = ["1️⃣", "2️⃣", "3️⃣", "4️⃣", "5️⃣", "6️⃣", "7️⃣", "8️⃣", "9️⃣", "🔟"]',
      'PANEL = "**รับยศ**"',
      '',
      '',
      'async def toggle_role(guild, member, name):',
      '    role = discord.utils.get(guild.roles, name=name)',
      '    if not role:',
      '        return f"ไม่พบยศ {name} ให้แอดมินพิมพ์ /setup อีกครั้ง"',
      '    try:',
      '        if role in member.roles:',
      '            await member.remove_roles(role)',
      '            return f"ถอดยศ {name} แล้ว"',
      '        await member.add_roles(role)',
      '        return f"ได้ยศ {name} แล้ว"',
      '    except discord.Forbidden:',
      '        return "บอทไม่มีสิทธิ์ ให้ลากยศของบอทขึ้นเหนือยศนี้"',
    ];
    if (buttons) {
      lines.addAll([
        '',
        '',
        'class RolePanel(discord.ui.View):',
        '    def __init__(self):',
        '        super().__init__(timeout=None)',
        '        for index, name in enumerate(ROLES):',
        '            button = discord.ui.Button(label=name[:80], style=discord.ButtonStyle.primary, custom_id=f"razy-role-{index}")',
        '            button.callback = self.press(name)',
        '            self.add_item(button)',
        '',
        '    def press(self, name):',
        '        async def run(interaction):',
        '            await interaction.response.defer(ephemeral=True)',
        '            await interaction.followup.send(await toggle_role(interaction.guild, interaction.user, name), ephemeral=True)',
        '        return run',
      ]);
    } else {
      lines.addAll([
        '',
        '',
        'async def by_emoji(payload, give):',
        '    if payload.user_id == client.user.id or not payload.guild_id:',
        '        return',
        '    guild = client.get_guild(payload.guild_id)',
        '    channel = guild.get_channel(payload.channel_id) if guild else None',
        '    if not channel or channel.name != ROLE_ROOM or str(payload.emoji) not in EMOJIS[:len(ROLES)]:',
        '        return',
        '    message = await channel.fetch_message(payload.message_id)',
        '    if message.author.id != client.user.id or not message.content.startswith(PANEL):',
        '        return',
        '    role = discord.utils.get(guild.roles, name=ROLES[EMOJIS.index(str(payload.emoji))])',
        '    if not role:',
        '        return',
        '    try:',
        '        member = await guild.fetch_member(payload.user_id)',
        '        await (member.add_roles(role) if give else member.remove_roles(role))',
        '    except discord.HTTPException:',
        '        pass',
        '',
        '',
        '@client.event',
        'async def on_raw_reaction_add(payload):',
        '    await by_emoji(payload, True)',
        '',
        '',
        '@client.event',
        'async def on_raw_reaction_remove(payload):',
        '    await by_emoji(payload, False)',
      ]);
    }
    lines.addAll([
      '',
      '',
      'async def room(guild, name, **kwargs):',
      '    found = discord.utils.get(guild.text_channels, name=name)',
      '    return found or await guild.create_text_channel(name, **kwargs)',
      '',
      '',
      '@tree.command(name="setup", description="สร้างห้องและแผงรับยศ")',
      '@discord.app_commands.default_permissions(administrator=True)',
      '@discord.app_commands.guild_only()',
      'async def setup_server(interaction: discord.Interaction):',
      '    if not interaction.user.guild_permissions.administrator:',
      '        await interaction.response.send_message("เฉพาะแอดมิน", ephemeral=True)',
      '        return',
      '    await interaction.response.defer(ephemeral=True)',
      '    guild = interaction.guild',
      '    try:',
      '        for name in ROLES:',
      '            if not discord.utils.get(guild.roles, name=name):',
      '                await guild.create_role(name=name)',
      if (cmd.isNotEmpty) '        await room(guild, COMMAND_ROOM)',
      if (panel.isNotEmpty && roles.isNotEmpty) ...[
        '        locked = {',
        '            guild.default_role: discord.PermissionOverwrite(send_messages=False),',
        '            guild.me: discord.PermissionOverwrite(send_messages=True, view_channel=True),',
        '        }',
        '        channel = await room(guild, ROLE_ROOM, overwrites=locked)',
        '        # Only the old panels this bot posted are removed.',
        '        await channel.purge(limit=50, check=lambda m: m.author.id == client.user.id and m.content.startswith(PANEL))',
        if (buttons)
          '        await channel.send(PANEL + "\\nกดปุ่มเพื่อรับหรือถอดยศ", view=RolePanel())'
        else ...[
          '        text = "\\n".join(f"{EMOJIS[i]} {name}" for i, name in enumerate(ROLES))',
          '        message = await channel.send(PANEL + "\\nกดอีโมจิเพื่อรับยศ\\n" + text, allowed_mentions=discord.AllowedMentions.none())',
          '        for i in range(len(ROLES)):',
          '            await message.add_reaction(EMOJIS[i])',
        ],
      ],
      '    except discord.Forbidden:',
      '        await interaction.followup.send("บอทไม่มีสิทธิ์พอ ต้องมี Manage Channels และ Manage Roles", ephemeral=True)',
      '        return',
      '    await interaction.followup.send("ตั้งค่าเรียบร้อย", ephemeral=True)',
    ]);
    if (clear) {
      lines.addAll([
        '',
        '',
        '@tree.command(name="clear", description="ลบข้อความล่าสุดในห้องนี้")',
        '@discord.app_commands.default_permissions(manage_messages=True)',
        '@discord.app_commands.guild_only()',
        'async def clear_messages(interaction: discord.Interaction, amount: discord.app_commands.Range[int, 1, 100] = 10):',
        '    if not interaction.user.guild_permissions.manage_messages:',
        '        await interaction.response.send_message("ไม่มีสิทธิ์ลบข้อความ", ephemeral=True)',
        '        return',
        '    await interaction.response.defer(ephemeral=True)',
        '    try:',
        '        deleted = await interaction.channel.purge(limit=amount)',
        '        await interaction.followup.send(f"ลบ {len(deleted)} ข้อความแล้ว", ephemeral=True)',
        '    except discord.Forbidden:',
        '        await interaction.followup.send("บอทต้องมี Manage Messages", ephemeral=True)',
      ]);
    }
    if (questions.isNotEmpty) {
      lines.addAll([
        '',
        '',
        'class Register(discord.ui.Modal, title="ลงทะเบียน"):',
        for (final (i, text) in questions.indexed)
          '    a$i = discord.ui.TextInput(label=${q(text)}, max_length=100)',
        '',
        '    async def on_submit(self, interaction: discord.Interaction):',
        '        await interaction.response.defer(ephemeral=True)',
        '        answers = ${[for (final (i, text) in questions.indexed) '${q('$text: ')} + self.a$i.value'].join(' + "\\n" + ')}',
        '        results = []',
        '        for name in ROLES:',
        '            role = discord.utils.get(interaction.guild.roles, name=name)',
        '            if role and role not in interaction.user.roles:',
        '                results.append(await toggle_role(interaction.guild, interaction.user, name))',
        '        staff = discord.utils.get(interaction.guild.text_channels, name="razy-staff")',
        '        if staff:',
        '            await staff.send(f"{interaction.user.mention}\\n{answers}", allowed_mentions=discord.AllowedMentions.none())',
        '        await interaction.followup.send("\\n".join([answers] + results), ephemeral=True)',
        '',
        '',
        '@tree.command(name="register", description="กรอกข้อมูลแล้วรับยศ")',
        '@discord.app_commands.guild_only()',
        'async def register(interaction: discord.Interaction):',
        '    await interaction.response.send_modal(Register())',
      ]);
    }
    if (ticket) {
      lines.addAll([
        '',
        '',
        'class CloseTicket(discord.ui.View):',
        '    def __init__(self):',
        '        super().__init__(timeout=None)',
        '',
        '    @discord.ui.button(label="ปิดห้องนี้", style=discord.ButtonStyle.danger, custom_id="razy-close")',
        '    async def close(self, interaction, button):',
        '        if interaction.channel.name.startswith("ticket-"):',
        '            await interaction.response.send_message("กำลังปิดห้อง")',
        '            await interaction.channel.delete()',
        '',
        '',
        '@tree.command(name="ticket", description="เปิดห้องส่วนตัวคุยกับผู้ดูแล")',
        '@discord.app_commands.guild_only()',
        'async def ticket(interaction: discord.Interaction):',
        '    await interaction.response.defer(ephemeral=True)',
        '    guild = interaction.guild',
        '    name = f"ticket-{interaction.user.id}"',
        '    private = {',
        '        guild.default_role: discord.PermissionOverwrite(view_channel=False),',
        '        interaction.user: discord.PermissionOverwrite(view_channel=True, send_messages=True),',
        '        guild.me: discord.PermissionOverwrite(view_channel=True, send_messages=True),',
        '    }',
        '    try:',
        '        found = discord.utils.get(guild.text_channels, name=name)',
        '        channel = found or await guild.create_text_channel(name, overwrites=private)',
        '        if not found:',
        '            await channel.send("เล่าปัญหาได้เลย เห็นเฉพาะคุณและแอดมิน", view=CloseTicket())',
        '        await interaction.followup.send(f"ห้องของคุณ: {channel.mention}", ephemeral=True)',
        '    except discord.Forbidden:',
        '        await interaction.followup.send("บอทต้องมี Manage Channels", ephemeral=True)',
      ]);
    }
    if (cmd.isNotEmpty) {
      lines.addAll([
        '',
        '',
        '# /setup and /clear work anywhere; the rest only in the command room.',
        'async def only_in_room(interaction):',
        '    name = interaction.data.get("name")',
        '    if name in ("setup", "clear") or not interaction.guild or interaction.channel.name == COMMAND_ROOM:',
        '        return True',
        '    if not discord.utils.get(interaction.guild.text_channels, name=COMMAND_ROOM):',
        '        return True',
        '    await interaction.response.send_message(f"ใช้คำสั่งนี้ในห้อง #{COMMAND_ROOM}", ephemeral=True)',
        '    return False',
        '',
        '',
        'tree.interaction_check = only_in_room',
      ]);
    }
    return lines;
  }
}
