import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';

const ticketImageLimit = 5;
const ticketImageMaxBytes = 5 * 1024 * 1024;

Future<String> encodeTicketImages(List<XFile> images) async {
  final encoded = <String>[];
  for (final image in images) {
    final bytes = await image.readAsBytes();
    if (bytes.isEmpty || bytes.length > ticketImageMaxBytes) {
      throw FormatException(
        '${image.name} must be a readable image up to 5 MB.',
      );
    }
    final type = lookupMimeType(image.name, headerBytes: bytes);
    if (type == null || !type.startsWith('image/')) {
      throw FormatException('${image.name} is not a supported image.');
    }
    encoded.add('data:$type;base64,${base64Encode(bytes)}');
  }
  return jsonEncode(encoded);
}
