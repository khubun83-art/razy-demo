import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Picks a picture and keeps a copy the bot can upload. Null when cancelled
/// or when it cannot be read.
Future<String?> pickBotPicture() async {
  try {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked == null) return null;
    final folder = await getApplicationSupportDirectory();
    final path =
        '${folder.path}/picture_${DateTime.now().millisecondsSinceEpoch}.png';
    await File(picked.path).copy(path);
    return path;
  } catch (_) {
    return null;
  }
}
