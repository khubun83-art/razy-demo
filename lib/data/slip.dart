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
