import 'blocks.dart';
import 'server_setup.dart';

/// The bot of the RazySupport server, ready to run.
const supportSetup = ServerSetup(
  commandRoom: 'bot-commands',
  commandOnly: true,
  roleRoom: 'สมัครสมาชิก',
  roles: [
    RoleRule('สมาชิก', questions: ['ชื่อเล่น', 'อยากทำบอทแบบไหน']),
  ],
  readOnlyRooms: ['ประกาศ', 'กติกา'],
  ticket: true,
  spamLimit: 5,
  blockLinks: true,
  timeout: true,
  bans: true,
  welcomeRoom: 'welcome',
  quietGeneral: true,
  faq: {
    'บอทไม่ออนไลน์': 'ตรวจว่าใส่ Token ถูก และยังกดรันอยู่ในแอป ถ้าปิดแอปหรือกดหยุด บอทจะออฟไลน์',
    'ไม่เห็นคำสั่ง /': 'รอ 1–2 นาทีแล้วปิดเปิด Discord ใหม่ และตอนเชิญบอทต้องเลือก applications.commands',
    'บอทไม่อ่านข้อความ':
        'เปิด Message Content Intent ใน Developer Portal หน้า Bot แล้วรันใหม่',
    'ให้ยศไม่ได้':
        'ลากยศของบอทให้อยู่สูงกว่ายศที่จะให้ และให้สิทธิ์ Manage Roles',
    'Token หลุด':
        'กด Reset Token ใน Developer Portal ทันที ห้ามส่ง Token ให้ใคร',
    'อื่น ๆ': 'พิมพ์ /ticket เพื่อคุยกับผู้ดูแลเป็นการส่วนตัว',
  },
);

List<TriggerBlock> supportBlocks() => [
  TriggerBlock(
    TriggerType.command,
    value: '/setup',
    actions: [ActionBlock(ActionType.serverSetup, supportSetup.encode())],
  ),
];
