import 'dart:convert';

/// One role people can take, with what they must fill in first.
class RoleRule {
  const RoleRule(this.name, {this.questions = const [], this.keys = const []});

  final String name;

  /// Shown in a form before the role is given.
  final List<String> questions;

  /// SHA-256 of the secret codes that unlock the role; empty means none.
  final List<String> keys;

  /// Discord forms take five boxes; the code box is one of them.
  RoleRule get limited => RoleRule(
    name,
    questions: [
      for (final q in questions.take(keys.isEmpty ? 5 : 4))
        q.length > 45 ? q.substring(0, 45) : q,
    ],
    keys: keys,
  );
}

/// What the learner switched on for `/setup`.
class ServerSetup {
  const ServerSetup({
    this.commandRoom = 'bot-commands',
    this.roleRoom = 'รับยศ',
    this.buttons = true,
    this.roles = const [RoleRule('สมาชิก')],
    this.clear = true,
    this.clearPinned = false,
    this.clearBots = true,
    this.clearPeople = true,
    this.ticket = false,
    this.spamLimit = 0,
    this.badWords = const [],
    this.blockLinks = false,
    this.timeout = false,
    this.welcomeRoom = '',
    this.quietGeneral = false,
    this.bans = false,
    this.commandOnly = false,
    this.readOnlyRooms = const [],
    this.faq = const {},
    this.register = false,
    this.registerRole = 'สมาชิก',
    this.registerQuestions = const [],
  });

  /// `/register` asks the questions, then gives the role.
  final bool register;
  final String registerRole;
  final List<String> registerQuestions;

  /// The roles, with the one `/register` gives added or given its questions.
  List<RoleRule> get allRoles {
    final name = registerRole.trim();
    if (!register || name.isEmpty) return roles;
    final old = roles.where((r) => r.name == name).firstOrNull;
    final rule = RoleRule(
      name,
      questions: registerQuestions.isEmpty
          ? old?.questions ?? const []
          : registerQuestions,
      keys: old?.keys ?? const [],
    ).limited;
    return [
      for (final r in roles) r.name == name ? rule : r,
      if (old == null) rule,
    ];
  }

  /// Chat typed in the command room is removed; slash commands still work.
  final bool commandOnly;

  /// Rooms `/setup` creates where only the staff can write.
  final List<String> readOnlyRooms;

  /// Common problems and their answers, for `/faq`.
  final Map<String, String> faq;

  /// Empty means no room, and commands work everywhere.
  final String commandRoom;

  /// Empty means no role room.
  final String roleRoom;

  /// Buttons, otherwise emoji reactions.
  final bool buttons;
  final List<RoleRule> roles;

  /// Which messages `/clear` removes.
  final bool clear;
  final bool clearPinned;
  final bool clearBots;
  final bool clearPeople;
  final bool ticket;

  /// Messages allowed in eight seconds; 0 turns the check off.
  final int spamLimit;
  final List<String> badWords;
  final bool blockLinks;

  /// Also mute for five minutes when a message is removed.
  final bool timeout;

  /// Where new members are greeted; empty means no greeting.
  final String welcomeRoom;

  /// Turns off Discord's own "someone joined" lines.
  final bool quietGeneral;

  /// `/ban`, `/kick` and `/mute` for those allowed to.
  final bool bans;

  /// Whether the bot has to read messages.
  bool get moderates =>
      spamLimit > 0 ||
      badWords.isNotEmpty ||
      blockLinks ||
      (commandOnly && commandRoom.isNotEmpty);

  String encode() => jsonEncode({
    'commandRoom': commandRoom,
    'roleRoom': roleRoom,
    'buttons': buttons,
    'roles': [
      for (final r in roles)
        {'name': r.name, 'questions': r.questions, 'keys': r.keys},
    ],
    'clear': clear,
    'clearPinned': clearPinned,
    'clearBots': clearBots,
    'clearPeople': clearPeople,
    'ticket': ticket,
    'spamLimit': spamLimit,
    'badWords': badWords,
    'blockLinks': blockLinks,
    'timeout': timeout,
    'welcomeRoom': welcomeRoom,
    'quietGeneral': quietGeneral,
    'bans': bans,
    'commandOnly': commandOnly,
    'readOnlyRooms': readOnlyRooms,
    'faq': faq,
    'register': register,
    'registerRole': registerRole,
    'registerQuestions': registerQuestions,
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
      final seen = <String>{};
      return ServerSetup(
        commandRoom: map['commandRoom'] as String? ?? '',
        roleRoom: map['roleRoom'] as String? ?? '',
        buttons: map['buttons'] != false,
        roles: [
          for (final r in (map['roles'] as List? ?? const []).take(10))
            if (r is Map &&
                (r['name'] as String? ?? '').trim().isNotEmpty &&
                seen.add((r['name'] as String).trim()))
              RoleRule(
                (r['name'] as String).trim(),
                questions: list(r['questions'], 5),
                keys: list(r['keys'], 100),
              ).limited,
        ],
        clear: map['clear'] != false,
        clearPinned: map['clearPinned'] == true,
        clearBots: map['clearBots'] != false,
        clearPeople: map['clearPeople'] != false,
        ticket: map['ticket'] == true,
        spamLimit: ((map['spamLimit'] as num?)?.toInt() ?? 0).clamp(0, 30),
        badWords: list(map['badWords'], 100),
        blockLinks: map['blockLinks'] == true,
        timeout: map['timeout'] == true,
        welcomeRoom: map['welcomeRoom'] as String? ?? '',
        quietGeneral: map['quietGeneral'] == true,
        bans: map['bans'] == true,
        commandOnly: map['commandOnly'] == true,
        readOnlyRooms: list(map['readOnlyRooms'], 10),
        register: map['register'] == true,
        registerRole: map['registerRole'] as String? ?? '',
        registerQuestions: list(map['registerQuestions'], 5),
        faq: {
          // Discord allows 25 choices of up to 100 characters.
          for (final e in ((map['faq'] as Map?) ?? const {}).entries.take(25))
            if (e.key is String && e.value is String)
              (e.key as String).length > 100
                  ? (e.key as String).substring(0, 100)
                  : e.key as String: (e.value as String).length > 2000
                  ? (e.value as String).substring(0, 2000)
                  : e.value as String,
        },
      );
    } catch (_) {
      return const ServerSetup();
    }
  }

  /// What the pretend chat says about these settings.
  List<String> get summary => [
    '/help — ดูคำสั่งทั้งหมด',
    '/info — ข้อมูลเซิร์ฟเวอร์',
    '/setup — สร้างห้องและแผงรับยศ (แอดมิน)',
    if (clear) '/clear — ลบข้อความล่าสุด (แอดมิน)',
    if (allRoles.isNotEmpty) '/getrole — รับยศ',
    if (register && registerRole.trim().isNotEmpty) '/register — สมัครสมาชิก',
    if (bans) '/ban /kick /mute — ลงโทษสมาชิก (ผู้มีสิทธิ์)',
    if (ticket) '/ticket — เปิดห้องส่วนตัวคุยกับผู้ดูแล',
    if (faq.isNotEmpty) '/faq — คำตอบของปัญหาที่เจอบ่อย',
  ];

  /// Command names `/setup` brings with it.
  static const commands = {
    'help',
    'info',
    'setup',
    'clear',
    'getrole',
    'ticket',
    'ban',
    'kick',
    'mute',
    'faq',
  };

  /// Discord channel names: lower case, dashes for spaces.
  static String _room(String text) => text
      .trim()
      .replaceFirst(RegExp('^#'), '')
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), '-');

  List<String> get imports => [
    if (allRoles.any((r) => r.keys.isNotEmpty)) 'hashlib',
    if (moderates) 'time',
    if (moderates || bans) 'datetime',
  ];

  /// Keeps buttons working after the bot restarts.
  List<String> get onReady => [
    if (buttons && allRoles.isNotEmpty) 'client.add_view(RolePanel())',
    if (ticket) 'client.add_view(CloseTicket())',
  ];

  /// Greets a newcomer; the join event calls it.
  List<String> get welcome => [
    '',
    '',
    'async def welcome(member):',
    '    channel = discord.utils.get(member.guild.text_channels, name=${jsonEncode(_room(welcomeRoom))})',
    '    if channel:',
    '        await channel.send(f"ยินดีต้อนรับ {member.mention} 👋", allowed_mentions=discord.AllowedMentions(users=True))',
  ];

  /// discord.py code; needs `client` and `tree` above it.
  List<String> python() {
    String q(String s) => jsonEncode(s);
    String py(bool b) => b ? 'True' : 'False';
    final cmd = _room(commandRoom), panel = _room(roleRoom);
    final lines = <String>['', '', 'COMMAND_ROOM = ${q(cmd)}'];
    // From here on, the registration role counts too.
    final roles = allRoles;
    if (roles.isNotEmpty) {
      lines.addAll([
        'ROLE_ROOM = ${q(panel)}',
        'RULES = ${jsonEncode({
          for (final r in roles) r.name: {'ask': r.questions, 'keys': r.keys},
        })}',
        'ROLES = list(RULES)',
        '# Emoji cannot open a form, so only plain roles get one.',
        'PLAIN = [n for n in ROLES if not RULES[n]["ask"] and not RULES[n]["keys"]][:10]',
        'EMOJIS = ["1️⃣", "2️⃣", "3️⃣", "4️⃣", "5️⃣", "6️⃣", "7️⃣", "8️⃣", "9️⃣", "🔟"]',
        'PANEL = "**รับยศ**"',
        '',
        '',
        'async def change_role(guild, member, name, remove):',
        '    role = discord.utils.get(guild.roles, name=name)',
        '    if not role:',
        '        return f"ไม่พบยศ {name} ให้แอดมินพิมพ์ /setup อีกครั้ง"',
        '    try:',
        '        if remove:',
        '            await member.remove_roles(role)',
        '            return f"ถอดยศ {name} แล้ว"',
        '        await member.add_roles(role)',
        '        return f"ได้ยศ {name} แล้ว"',
        '    except discord.Forbidden:',
        '        return "บอทไม่มีสิทธิ์ ให้ลากยศของบอทขึ้นเหนือยศนี้"',
        '',
        '',
        'class RoleForm(discord.ui.Modal):',
        '    def __init__(self, name):',
        '        super().__init__(title=name[:45])',
        '        self.role_name = name',
        '        self.boxes = []',
        '        for text in RULES[name]["ask"]:',
        '            box = discord.ui.TextInput(label=text, max_length=100)',
        '            self.add_item(box)',
        '            self.boxes.append((text, box))',
        '        self.code = None',
        '        if RULES[name]["keys"]:',
        '            self.code = discord.ui.TextInput(label="รหัสของยศนี้", max_length=64)',
        '            self.add_item(self.code)',
        '',
        '    async def on_submit(self, interaction: discord.Interaction):',
        '        await interaction.response.defer(ephemeral=True)',
        if (roles.any((r) => r.keys.isNotEmpty)) ...[
          '        if self.code and hashlib.sha256(self.code.value.strip().encode()).hexdigest() not in RULES[self.role_name]["keys"]:',
          '            await interaction.followup.send("รหัสไม่ถูกต้อง", ephemeral=True)',
          '            return',
        ],
        r'        answers = "\n".join(f"{text}: {box.value}" for text, box in self.boxes)',
        '        result = await change_role(interaction.guild, interaction.user, self.role_name, False)',
        '        staff = discord.utils.get(interaction.guild.text_channels, name="razy-staff")',
        '        if staff and answers:',
        r'            await staff.send(f"{interaction.user.mention} ขอยศ {self.role_name}\n{answers}", allowed_mentions=discord.AllowedMentions.none())',
        r'        await interaction.followup.send("\n".join(x for x in (answers, result) if x), ephemeral=True)',
        '',
        '',
        'async def pick_role(interaction, name):',
        '    rule = RULES[name]',
        '    has = discord.utils.get(interaction.user.roles, name=name) is not None',
        '    if not has and (rule["ask"] or rule["keys"]):',
        '        await interaction.response.send_modal(RoleForm(name))',
        '        return',
        '    await interaction.response.defer(ephemeral=True)',
        '    await interaction.followup.send(await change_role(interaction.guild, interaction.user, name, has), ephemeral=True)',
        '',
        '',
        '@tree.command(name="getrole", description="รับหรือถอดยศ")',
        '@discord.app_commands.choices(role=[discord.app_commands.Choice(name=n, value=n) for n in ROLES])',
        '@discord.app_commands.guild_only()',
        'async def get_role(interaction: discord.Interaction, role: discord.app_commands.Choice[str]):',
        '    await pick_role(interaction, role.value)',
        if (register && registerRole.trim().isNotEmpty) ...[
          '',
          '',
          'REGISTER_ROLE = ${q(registerRole.trim())}',
          '',
          '',
          '@tree.command(name="register", description="สมัครสมาชิก")',
          '@discord.app_commands.guild_only()',
          'async def register_command(interaction: discord.Interaction):',
          '    rule = RULES[REGISTER_ROLE]',
          '    if rule["ask"] or rule["keys"]:',
          '        await interaction.response.send_modal(RoleForm(REGISTER_ROLE))',
          '        return',
          '    await interaction.response.defer(ephemeral=True)',
          '    await interaction.followup.send(await change_role(interaction.guild, interaction.user, REGISTER_ROLE, False), ephemeral=True)',
        ],
      ]);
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
          '            await pick_role(interaction, name)',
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
          '    if not channel or channel.name != ROLE_ROOM or str(payload.emoji) not in EMOJIS[:len(PLAIN)]:',
          '        return',
          '    message = await channel.fetch_message(payload.message_id)',
          '    if message.author.id != client.user.id or not message.content.startswith(PANEL):',
          '        return',
          '    member = await guild.fetch_member(payload.user_id)',
          '    await change_role(guild, member, PLAIN[EMOJIS.index(str(payload.emoji))], not give)',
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
    }
    lines.addAll([
      '',
      '',
      'async def room(guild, name, **kwargs):',
      '    found = discord.utils.get(guild.text_channels, name=name)',
      '    return found or await guild.create_text_channel(name, **kwargs)',
      '',
      '',
      'async def read_only(guild, name):',
      '    channel = await room(guild, name)',
      '    # Also locks a room that was there before.',
      '    await channel.set_permissions(guild.me, send_messages=True, view_channel=True)',
      '    await channel.set_permissions(guild.default_role, send_messages=False)',
      '    return channel',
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
      if (roles.isNotEmpty) ...[
        '        for name in ROLES:',
        '            if not discord.utils.get(guild.roles, name=name):',
        '                await guild.create_role(name=name)',
      ],
      if (cmd.isNotEmpty) '        await room(guild, COMMAND_ROOM)',
      if (welcomeRoom.isNotEmpty)
        '        await room(guild, ${q(_room(welcomeRoom))})',
      if (quietGeneral) ...[
        '        flags = guild.system_channel_flags',
        '        flags.join_notifications = False',
        '        await guild.edit(system_channel_flags=flags)',
      ],
      if (panel.isNotEmpty && roles.isNotEmpty) ...[
        '        channel = await read_only(guild, ROLE_ROOM)',
        '        # Only the old panels this bot posted are removed.',
        '        await channel.purge(limit=50, check=lambda m: m.author.id == client.user.id and m.content.startswith(PANEL))',
        if (buttons)
          r'        await channel.send(PANEL + "\nกดปุ่มเพื่อรับหรือถอดยศ", view=RolePanel())'
        else ...[
          r'        text = "\n".join(f"{EMOJIS[i]} {name}" for i, name in enumerate(PLAIN))',
          '        if len(PLAIN) < len(ROLES):',
          r'            text += "\nยศอื่นพิมพ์ /getrole"',
          r'        message = await channel.send(PANEL + "\nกดอีโมจิเพื่อรับยศ\n" + text, allowed_mentions=discord.AllowedMentions.none())',
          '        for i in range(len(PLAIN)):',
          '            await message.add_reaction(EMOJIS[i])',
        ],
      ],
      for (final name in readOnlyRooms)
        '        await read_only(guild, ${q(_room(name))})',
      '        pass',
      '    except discord.Forbidden:',
      '        await interaction.followup.send("บอทไม่มีสิทธิ์พอ ต้องมี Manage Channels, Manage Roles และ Manage Server", ephemeral=True)',
      '        return',
      '    await interaction.followup.send("ตั้งค่าเรียบร้อย", ephemeral=True)',
      '',
      '',
      '@tree.command(name="help", description="ดูคำสั่งทั้งหมด")',
      'async def help_command(interaction: discord.Interaction):',
      r'    text = "\n".join(f"/{c.name} — {c.description}" for c in tree.get_commands())',
      '    await interaction.response.send_message(text, ephemeral=True)',
      '',
      '',
      '@tree.command(name="info", description="ข้อมูลเซิร์ฟเวอร์")',
      '@discord.app_commands.guild_only()',
      'async def info(interaction: discord.Interaction):',
      '    guild = interaction.guild',
      '    embed = discord.Embed(title=guild.name)',
      '    embed.add_field(name="สมาชิก", value=str(guild.member_count))',
      '    embed.add_field(name="ห้องข้อความ", value=str(len(guild.text_channels)))',
      '    embed.add_field(name="ยศ", value=str(len(guild.roles)))',
      '    await interaction.response.send_message(embed=embed, ephemeral=True)',
    ]);
    if (clear) {
      lines.addAll([
        '',
        '',
        'def should_clear(message):',
        '    if message.pinned and not ${py(clearPinned)}:',
        '        return False',
        '    return ${py(clearBots)} if message.author.bot else ${py(clearPeople)}',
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
        '        deleted = await interaction.channel.purge(limit=amount, check=should_clear)',
        '        await interaction.followup.send(f"ลบ {len(deleted)} ข้อความแล้ว", ephemeral=True)',
        '    except discord.Forbidden:',
        '        await interaction.followup.send("บอทต้องมี Manage Messages", ephemeral=True)',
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
    if (faq.isNotEmpty) {
      lines.addAll([
        '',
        '',
        'FAQ = ${jsonEncode(faq)}',
        '',
        '',
        '@tree.command(name="faq", description="คำตอบของปัญหาที่เจอบ่อย")',
        '@discord.app_commands.choices(topic=[discord.app_commands.Choice(name=n, value=n) for n in FAQ])',
        'async def faq_command(interaction: discord.Interaction, topic: discord.app_commands.Choice[str]):',
        '    await interaction.response.send_message(FAQ[topic.value], ephemeral=True)',
      ]);
    }
    if (bans) {
      for (final (name, label, permission, action) in const [
        ('ban', 'แบน', 'ban_members', 'member.ban(reason=reason)'),
        ('kick', 'เตะ', 'kick_members', 'member.kick(reason=reason)'),
        (
          'mute',
          'ปิดปาก 10 นาที',
          'moderate_members',
          'member.timeout(datetime.timedelta(minutes=10), reason=reason)',
        ),
      ]) {
        lines.addAll([
          '',
          '',
          '@tree.command(name="$name", description="$label")',
          '@discord.app_commands.default_permissions($permission=True)',
          '@discord.app_commands.guild_only()',
          'async def ${name}_member(interaction: discord.Interaction, member: discord.Member, reason: str = "ไม่ได้ระบุ"):',
          '    if not interaction.user.guild_permissions.$permission:',
          '        await interaction.response.send_message("ไม่มีสิทธิ์", ephemeral=True)',
          '        return',
          '    if member.top_role >= interaction.user.top_role and interaction.user != interaction.guild.owner:',
          '        await interaction.response.send_message("ยศของเขาไม่ต่ำกว่าคุณ", ephemeral=True)',
          '        return',
          '    await interaction.response.defer(ephemeral=True)',
          '    try:',
          '        await $action',
          '        await interaction.followup.send(f"$label {member} แล้ว: {reason}", ephemeral=True)',
          '    except discord.Forbidden:',
          '        await interaction.followup.send("ยศบอทต้องอยู่สูงกว่าและมีสิทธิ์", ephemeral=True)',
        ]);
      }
    }
    if (moderates) {
      lines.addAll([
        '',
        '',
        'BAD_WORDS = ${jsonEncode([for (final w in badWords) w.toLowerCase()])}',
        'SPAM_LIMIT = $spamLimit',
        'recent = {}',
        '',
        '',
        'async def moderate(message):',
        '    """Removes a message that breaks the rules. True when it did."""',
        '    if not message.guild or message.author.guild_permissions.manage_messages:',
        '        return False',
        '    text = message.content.lower()',
        '    reason = None',
        if (commandOnly && cmd.isNotEmpty) ...[
          '    if message.channel.name == COMMAND_ROOM:',
          '        reason = "ห้องนี้ใช้คำสั่ง / เท่านั้น"',
          '    elif any(word in text for word in BAD_WORDS):',
        ] else
          '    if any(word in text for word in BAD_WORDS):',
        '        reason = "ใช้คำไม่สุภาพ"',
        if (blockLinks) ...[
          '    elif "http://" in text or "https://" in text or "discord.gg/" in text:',
          '        reason = "ห้ามส่งลิงก์"',
        ],
        '    elif SPAM_LIMIT:',
        '        now = time.monotonic()',
        '        times = [t for t in recent.get(message.author.id, []) if now - t < 8] + [now]',
        '        recent[message.author.id] = times',
        '        if len(times) > SPAM_LIMIT:',
        '            reason = "ส่งข้อความถี่เกินไป"',
        '    if not reason:',
        '        return False',
        '    try:',
        '        await message.delete()',
        '        await message.channel.send(f"{message.author.mention} {reason}", delete_after=8)',
        if (timeout)
          '        await message.author.timeout(datetime.timedelta(minutes=5))',
        '    except discord.HTTPException:',
        '        pass',
        '    return True',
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
