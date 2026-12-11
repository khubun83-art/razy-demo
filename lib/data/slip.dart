import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:image/image.dart' as img;
import 'package:zxing2/qrcode.dart';

/// The text of the QR code on a bank slip, or null.
String? readSlipQr(Uint8List bytes) {
  try {
    final picture = img.decodeImage(bytes);
    if (picture == null) return null;
    final pixels = picture
        .convert(numChannels: 4)
        .getBytes(order: img.ChannelOrder.abgr)
        .buffer
        .asInt32List();
    final source = RGBLuminanceSource(picture.width, picture.height, pixels);
    return QRCodeReader().decode(BinaryBitmap(HybridBinarizer(source))).text;
  } catch (_) {
    // No readable code.
    return null;
  }
}

/// The checksum at the end of a Thai QR payload (CRC-16/CCITT-FALSE).
String crc16(String text) {
  var crc = 0xFFFF;
  for (final unit in text.codeUnits) {
    crc ^= unit << 8;
    for (var i = 0; i < 8; i++) {
      crc = (crc & 0x8000) != 0 ? (crc << 1) ^ 0x1021 : crc << 1;
      crc &= 0xFFFF;
    }
  }
  return crc.toRadixString(16).padLeft(4, '0').toUpperCase();
}

/// The verification code Thai banks print on transfer slips.
bool isBankSlip(String qr) {
  if (!qr.startsWith('00') || qr.length < 30) return false;
  final body = qr.substring(0, qr.length - 4);
  return body.contains('000001') &&
      body.endsWith('5102TH9104') &&
      crc16(body) == qr.substring(qr.length - 4).toUpperCase();
}

/// Why this picture cannot be a slip, or null when it may be one. It cannot
/// tell a forged slip: the admin still checks the money arrived.
String? slipProblem(Uint8List bytes, String method) {
  final qr = readSlipQr(bytes);
  if (qr == null) return 'ไม่พบ QR ในรูป แนบสลิปตัวจริงที่เห็น QR ชัด';
  // A "pay me" code is not a slip.
  if (qr.startsWith('000201')) return 'นี่คือ QR รับเงิน ไม่ใช่สลิป';
  // TrueMoney slips use their own codes, so only banks are checked closely.
  if (method == 'promptpay' && !isBankSlip(qr)) {
    return 'QR ในรูปไม่ใช่ของสลิปโอนเงินธนาคาร';
  }
  return null;
}

/// Names one slip, so it counts only once: by its transaction code when it
/// has one, otherwise by the picture itself.
Future<({String ref, bool hasQr})> slipReference(Uint8List bytes) async {
  final qr = readSlipQr(bytes);
  final hash = await Sha256().hash(qr == null ? bytes : utf8.encode(qr));
  return (
    ref: hash.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
    hasQr: qr != null,
  );
}

/// When a slip sent at [time] is looked at.
String reviewRound(DateTime time) => time.hour >= 7 && time.hour < 12
    ? 'ตรวจในรอบ 12:00 วันนี้'
    : time.hour >= 12 && time.hour < 19
    ? 'ตรวจในรอบ 19:00 วันนี้'
    : time.hour < 7
    ? 'ตรวจในรอบ 12:00 วันนี้'
    : 'ตรวจในรอบ 12:00 พรุ่งนี้';
