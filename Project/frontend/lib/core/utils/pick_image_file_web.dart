import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;
import 'pick_image_file.dart';

Future<PickedImageFile?> pickImageFileImpl() async {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'image/jpeg,image/png,image/webp';

  final completer = Completer<PickedImageFile?>();

  void handleChange(web.Event _) {
    final file = input.files?.item(0);
    if (file == null) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }
    final reader = web.FileReader();
    reader.onload = (web.Event _) {
      final result = reader.result;
      if (result != null && result.isA<JSArrayBuffer>()) {
        final buffer = (result as JSArrayBuffer).toDart;
        final bytes = Uint8List.view(buffer);
        if (!completer.isCompleted) {
          completer.complete(
            PickedImageFile(
              bytes: bytes,
              filename: file.name,
              mimeType: file.type.isEmpty ? 'image/jpeg' : file.type,
            ),
          );
        }
      } else if (!completer.isCompleted) {
        completer.complete(null);
      }
    }.toJS;
    reader.onerror = (web.Event _) {
      if (!completer.isCompleted) completer.complete(null);
    }.toJS;
    reader.readAsArrayBuffer(file);
  }

  input.onchange = handleChange.toJS;
  input.click();
  return completer.future;
}
