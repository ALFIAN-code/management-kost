import 'dart:typed_data';
import 'pick_image_file_stub.dart'
    if (dart.library.js_interop) 'pick_image_file_web.dart';

class PickedImageFile {
  const PickedImageFile({
    required this.bytes,
    required this.filename,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String filename;
  final String mimeType;
}

Future<PickedImageFile?> pickImageFile() => pickImageFileImpl();
