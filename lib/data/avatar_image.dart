import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'avatars.dart';

const _maxPickBytes = 8 * 1024 * 1024;
const _minSide = 64;
const _outSide = 192;
const _maxOutBytes = 300 * 1024;

/// Why a picked picture was refused. [message] is shown to the learner.
class AvatarImageException implements Exception {
  const AvatarImageException(this.message);

  final String message;
}

/// Checks a picked file, then crops it to a small square PNG for the profile.
Future<Uint8List> prepareAvatar(Uint8List raw) async {
  if (raw.length > _maxPickBytes) {
    throw const AvatarImageException('รูปใหญ่เกิน 8 MB เลือกรูปที่เล็กกว่านี้');
  }
  final ui.Image image;
  try {
    // A huge photo is shrunk while it is read, to spare memory.
    final codec = await ui.instantiateImageCodec(
      raw,
      targetWidth: 512,
      allowUpscaling: false,
    );
    image = (await codec.getNextFrame()).image;
  } catch (_) {
    throw const AvatarImageException('ไฟล์นี้ไม่ใช่ไฟล์รูปภาพที่แอปอ่านได้');
  }
  if (image.width < _minSide || image.height < _minSide) {
    throw const AvatarImageException(
      'รูปเล็กเกิน ต้องกว้างและสูงอย่างน้อย 64 พิกเซล',
    );
  }
  final side = math.min(image.width, image.height).toDouble();
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawImageRect(
    image,
    ui.Rect.fromLTWH(
      (image.width - side) / 2,
      (image.height - side) / 2,
      side,
      side,
    ),
    ui.Rect.fromLTWH(0, 0, _outSide.toDouble(), _outSide.toDouble()),
    ui.Paint()..filterQuality = ui.FilterQuality.high,
  );
  final square = await recorder.endRecording().toImage(_outSide, _outSide);
  final data = await square.toByteData(format: ui.ImageByteFormat.png);
  final bytes = data!.buffer.asUint8List();
  if (bytes.length > _maxOutBytes) {
    throw const AvatarImageException('รูปนี้ละเอียดเกินไป ลองเลือกรูปอื่น');
  }
  return bytes;
}

/// What other learners may see: only the built-in pictures. A photo from the
/// device or Google stays on the owner's own screen.
String? rankAvatar(String? id) => avatarEmoji(id) == null ? null : id;
