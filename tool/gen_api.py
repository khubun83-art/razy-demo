"""Builds assets/discord_api.json from the installed discord.py.

    pip install discord.py
    python tool/gen_api.py
"""
import ast, inspect, json, pathlib, re
import discord
from discord import app_commands, ui
from discord.ext import commands, tasks

MODULES = [('discord', discord), ('discord.ext.commands', commands),
           ('discord.app_commands', app_commands), ('discord.ui', ui),
           ('discord.ext.tasks', tasks)]

def params(obj, drop_first):
    try:
        found = list(inspect.signature(obj).parameters.values())
    except (TypeError, ValueError):
        return '(...)'
    if drop_first and found and found[0].name in ('self', 'cls', 'mcs'):
        found = found[1:]
    out, star = [], False
    for p in found:
        if p.kind == p.VAR_POSITIONAL:
            out.append('*' + p.name); star = True; continue
        if p.kind == p.VAR_KEYWORD:
            out.append('**' + p.name); continue
        if p.kind == p.KEYWORD_ONLY and not star:
            out.append('*'); star = True
        if p.default is p.empty:
            out.append(p.name)
        else:
            d = p.default
            simple = d is None or isinstance(d, (bool, int, float, str))
            out.append(f'{p.name}={d!r}' if simple else f'{p.name}=...')
    return '(' + ', '.join(out) + ')'

def summary(obj):
    doc = inspect.getdoc(obj) or ''
    text = ' '.join(doc.split('\n\n')[0].split())
    text = re.sub(r':\w+(?::\w+)*:`~?\.?([^`<]+)(?: <[^>]+>)?`', r'\1', text)
    text = text.replace('|coro|', '').replace('``', '').replace('`', '')
    text = re.sub(r'\|\w+\|', '', text).strip()
    return text.split('. ')[0][:160]

def var(name):
    return re.sub(r'(?<!^)(?=[A-Z])', '_', name).lower()

def members(cls):
    out = []
    for name, raw in sorted(vars(cls).items()):
        if name.startswith('_'):
            continue
        if isinstance(raw, (classmethod, staticmethod)):
            fn = raw.__func__
            wait = 'await ' if inspect.iscoroutinefunction(fn) else ''
            out.append([f'{wait}{cls.__name__}.{name}{params(fn, isinstance(raw, classmethod))}', summary(fn)])
        elif inspect.isfunction(raw):
            wait = 'await ' if inspect.iscoroutinefunction(raw) else ''
            out.append([f'{wait}{var(cls.__name__)}.{name}{params(raw, True)}', summary(raw)])
        elif isinstance(raw, property) or type(raw).__name__ in ('member_descriptor', 'CachedSlotProperty', 'flag_value'):
            out.append([f'{var(cls.__name__)}.{name}', summary(raw) if isinstance(raw, property) else ''])
        elif hasattr(cls, '_enum_member_names_') or not callable(raw):
            if hasattr(cls, '_enum_member_names_'):
                out.append([f'{cls.__name__}.{name}', ''])
    for name in getattr(cls, '_enum_member_names_', []):
        entry = [f'{cls.__name__}.{name}', '']
        if entry not in out:
            out.append(entry)
    return out

def events():
    """Event names and arguments, read from the library's dispatch calls."""
    found = {}
    root = pathlib.Path(discord.__file__).parent
    for path in [root / 'state.py', root / 'client.py', root / 'shard.py', root / 'gateway.py',
                 root / 'ext/commands/bot.py', root / 'ext/commands/core.py']:
        for node in ast.walk(ast.parse(path.read_text(encoding='utf-8'))):
            if not (isinstance(node, ast.Call) and node.args and isinstance(node.args[0], ast.Constant)):
                continue
            fn = node.func
            called = getattr(fn, 'attr', getattr(fn, 'id', ''))
            name = node.args[0].value
            if called not in ('dispatch', '_dispatch') or not isinstance(name, str):
                continue
            args = [a.id if isinstance(a, ast.Name) else a.attr if isinstance(a, ast.Attribute) else 'value'
                    for a in node.args[1:]]
            found.setdefault(name, args)
    clean = {'found': 'message', 'older_message': 'before', 'updated_message': 'after'}
    return [[f'async def on_{n}({", ".join(clean.get(x, x) for x in a)}):', ''] for n, a in sorted(found.items())]

# (title, Thai introduction, test) - the first matching chapter takes a class.
CHAPTERS = [
    ('Client และการเชื่อมต่อ', 'จุดเริ่มต้นของบอท ล็อกอิน รัน และตั้งสถานะ', r'Client|Intents|Shard|Activity|Game|Streaming|Spotify|Status|AppInfo|Application|Gateway|MemberCacheFlags|AllowedMentions'),
    ('ข้อความ', 'ส่ง แก้ ลบ ตอบกลับ ไฟล์ รีแอ็กชัน และโพล', r'Message|Attachment|File|Reaction|Embed|Poll|Sticker|Emoji|Colour|Color'),
    ('ช่องและเธรด', 'ช่องข้อความ ห้องเสียง ฟอรัม และเธรด', r'Channel|Thread|Forum|Stage|Voice|Audio|Opus|PCM|FFmpeg|Soundboard|Connectable'),
    ('สมาชิก ยศ และสิทธิ์', 'ผู้ใช้ สมาชิก ยศ และการตรวจสิทธิ์', r'Member|User|Role|Permission|Ban|Presence|PrimaryGuild|Avatar|Asset'),
    ('เซิร์ฟเวอร์', 'จัดการเซิร์ฟเวอร์ คำเชิญ กิจกรรม AutoMod และ Audit Log', r'Guild|Invite|Event|AutoMod|Audit|Template|Widget|Integration|Webhook|Onboarding|Welcome|Subscription|SKU|Entitlement'),
    ('Interaction', 'ข้อมูลที่ได้เมื่อมีคนใช้คำสั่งหรือกดปุ่ม', r'Interaction|Component'),
]
OTHER = ('อื่นๆ', 'ชนิดข้อมูลและเครื่องมือเสริม')
EXT = {
    'discord.ext.commands': ('คำสั่ง Prefix (ext.commands)', 'คำสั่งแบบขึ้นต้นด้วยเครื่องหมาย เช่น !ping, Cog และ check'),
    'discord.app_commands': ('Slash Command (app_commands)', 'คำสั่งที่ขึ้นต้นด้วย / และตัวเลือกของคำสั่ง'),
    'discord.ui': ('ปุ่ม เมนู และฟอร์ม (ui)', 'View, Button, Select และ Modal'),
    'discord.ext.tasks': ('งานตามเวลา (ext.tasks)', 'สั่งให้บอททำงานซ้ำตามรอบ'),
}
ERRORS = ('Error และข้อยกเว้น', 'ชนิดของข้อผิดพลาดที่ใช้กับ except')

chapters = {t: {'title': t, 'intro': i, 'items': []} for t, i, _ in CHAPTERS}
for t, i in [*EXT.values(), ERRORS, OTHER]:
    chapters[t] = {'title': t, 'intro': i, 'items': []}

seen = set()
for module_name, module in MODULES:
    for name, obj in sorted(vars(module).items()):
        if name.startswith('_') or not (inspect.isclass(obj) or inspect.isfunction(obj)):
            continue
        if not obj.__module__.startswith('discord') or obj in seen:
            continue
        seen.add(obj)
        prefix = {'discord.ext.commands': 'commands.', 'discord.app_commands': 'app_commands.',
                  'discord.ui': 'discord.ui.', 'discord.ext.tasks': 'tasks.'}.get(module_name, 'discord.')
        entry = {'name': prefix + name, 'doc': summary(obj)}
        if inspect.isclass(obj):
            error = issubclass(obj, BaseException)
            entry['syntax'] = prefix + name + ('' if error or hasattr(obj, '_enum_member_names_') else params(obj, False))
            entry['members'] = [] if error else members(obj)
        else:
            error = False
            entry['syntax'] = ('await ' if inspect.iscoroutinefunction(obj) else '') + prefix + name + params(obj, False)
            entry['members'] = []
        if error:
            title = ERRORS[0]
        elif module_name in EXT:
            title = EXT[module_name][0]
        else:
            title = next((t for t, _, rx in CHAPTERS if re.search(rx, name, re.I)), OTHER[0])
        chapters[title]['items'].append(entry)

# Messageable carries send() for every channel and user.
send = discord.abc.Messageable
for title, cls in [('ข้อความ', send), ('ช่องและเธรด', discord.abc.GuildChannel)]:
    chapters[title]['items'].insert(0, {'name': 'discord.abc.' + cls.__name__, 'doc': summary(cls),
                                        'syntax': 'discord.abc.' + cls.__name__, 'members': members(cls)})
chapters = list(chapters.values())
chapters.insert(1, {'title': 'Events', 'intro': 'ฟังก์ชันที่ Discord เรียกเมื่อเกิดเหตุการณ์ ใส่ @client.event ไว้ข้างบน',
                    'items': [{'name': 'events', 'doc': '', 'syntax': '@client.event', 'members': events()}]})

out = pathlib.Path('assets/discord_api.json')
out.write_text(json.dumps({'version': discord.__version__, 'chapters': chapters}, ensure_ascii=False,
                          separators=(',', ':')), encoding='utf-8')
print(discord.__version__, out.stat().st_size // 1024, 'KB')
for c in chapters:
    print(len(c['items']), sum(len(i['members']) for i in c['items']), c['title'].encode('unicode_escape').decode()[:20])
ev = chapters[1]['items'][0]['members']
print(len(ev), [e[0] for e in ev if e[0].startswith(('async def on_message', 'async def on_member'))])
print([m[0] for m in chapters[2]['items'][0]['members']][:6])
