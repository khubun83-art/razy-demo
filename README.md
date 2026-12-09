<div align="center">

<img src="image/Friendly%20blue-purple%20robot%20on%20transparency.png" width="150" alt="หุ่นยนต์ razybot">

# razybot

**เรียนสร้าง Discord Bot ทีละขั้น สนุกเหมือนเล่นเกม**
ต่อบล็อก → ได้โค้ด → รันบอทในมือถือ

### [⬇️ ดาวน์โหลด APK สำหรับ Android](https://github.com/khubun83-art/razy-demo/releases)

เวอร์ชันทดลอง (demo) • Flutter • discord.py • discord.js

</div>

| บทเรียนแบบเส้นทาง | เลือกวิธีสร้างบอท | ต่อบล็อก | เขียนและรันโค้ด |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="200"> | <img src="docs/screenshots/create.png" width="200"> | <img src="docs/screenshots/blocks.png" width="200"> | <img src="docs/screenshots/editor.png" width="200"> |

## ทำอะไรได้บ้าง

- 📚 **บทเรียน:** Python (`discord.py`) 17 บท และบท 0 พื้นฐาน, JavaScript (`discord.js`) 11 บท มีแบบฝึกหัด
- 🧩 **ต่อบล็อก:** ลากมาต่อ มีบล็อก ถ้า…ไม่งั้น แล้วได้โค้ด Python หรือ JavaScript พร้อมคัดลอก
- ▶️ **รันบอทในมือถือ:** เขียน `discord.py` แล้วกดรัน ทำงานเบื้องหลังได้ ไม่ต้องใช้คอมพิวเตอร์
- 🏆 **สะสมแต้ม:** XP, เลเวล, เรียนต่อเนื่อง, หัวใจ, รางวัล และอันดับผู้เรียน
- 👤 **โปรไฟล์:** เลือกรูปสัตว์ หรือรูปจากเครื่อง (เลือกส่วนที่จะตัดได้) ปิดการแสดงชื่อในอันดับได้ และให้คะแนนความพึงพอใจ
- 📊 **ผู้ดูแล:** ดูสถิติผู้เรียนและผลแบบสอบถาม
- 🔐 **บัญชี:** สมัครด้วยอีเมลหรือใช้ Google ความคืบหน้าบันทึกไว้กับบัญชี

## ลองใช้ใน 4 ขั้น

1. เปิดหน้า [Releases](https://github.com/khubun83-art/razy-demo/releases) แล้วดาวน์โหลดไฟล์ `.apk` ตัวบนสุด (ประมาณ 100 MB)
2. เปิดไฟล์บนมือถือ Android และอนุญาตให้ติดตั้งจากแหล่งนี้
3. สมัครสมาชิก แล้วทำแบบวัดระดับ
4. เริ่มเรียน หรือไปที่แท็บ **สร้างบอท**

## รันบอทของคุณเอง

1. สร้างแอปที่ [Discord Developer Portal](https://discord.com/developers/applications) → **Bot** → คัดลอก Token
2. เปิด **Message Content Intent** (และ **Server Members Intent** ถ้าใช้เหตุการณ์สมาชิกใหม่)
3. เชิญบอทเข้าเซิร์ฟเวอร์ของคุณ
4. ในแอป: **สร้างบอท → เขียนโค้ด** ใส่ Token แล้วกด **รันบอท**

> ⚠️ **Token คือรหัสผ่านของบอท** อย่าส่งให้ใครหรือแคปหน้าจอแชร์ แอปไม่บันทึก Token ลงเครื่อง

## แรงบันดาลใจ

รูปแบบการเรียนสั้น ๆ XP streak และฟีดแบ็กทันที ได้แนวคิดมาจากแอปเรียนภาษาอย่าง Duolingo (ไม่เกี่ยวข้องกันและไม่ได้ใช้ของของเขา) อ่านรายละเอียดว่ายืมแนวคิดด้านไหนใน [docs/INSPIRATION.md](docs/INSPIRATION.md)

## สถานะปัจจุบัน

นี่เป็นโครงงานนักเรียนที่ยังพัฒนาอยู่ จึงอาจเจอข้อผิดพลาด ตอนนี้รองรับเฉพาะ Android และบล็อกที่ต่อไว้ยังไม่ถูกบันทึกเมื่อปิดแอป ชื่อที่แสดงและ XP ของคุณจะปรากฏในอันดับผู้เรียนให้ผู้ใช้คนอื่นที่เข้าสู่ระบบเห็น

เจอปัญหาหรือมีไอเดีย [เปิด Issue ได้เลย](https://github.com/khubun83-art/razy-demo/issues) 🙌

## สำหรับนักพัฒนา

ต้องมี Flutter, Android SDK และ Python 3.11 (ใช้ตอน build)

1. สร้างโปรเจกต์ Firebase ของคุณ เปิด Authentication (Email, Google) และ Firestore
2. ใส่ `google-services.json` ไว้ที่ `android/app/`
3. นำกฎใน [`firestore.rules`](firestore.rules) ไปใช้

```sh
flutter pub get
flutter test
flutter run
```
