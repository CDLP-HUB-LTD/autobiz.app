import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';

import 'arena_response.dart';

class ArenaRequest {
  const ArenaRequest(
    this.command, {
    this.process = arena,
    this.domain,
    this.fields = const {},
    this.attachments = const [],
  });

  final String command;
  final String process;
  final String? domain;
  final ArenaData fields;
  final List<XFile> attachments;

  Future<Object> toBody() async {
    final body = <String, dynamic>{
      ...fields,
      'process': process,
      'cmd': command,
      'domain': ?domain,
    };
    if (attachments.isEmpty) return body;

    final form = FormData.fromMap(body);
    for (final attachment in attachments) {
      form.files.add(
        MapEntry(
          'attachments[]',
          MultipartFile.fromBytes(
            await attachment.readAsBytes(),
            filename: attachment.name,
            contentType: DioMediaType.parse(
              lookupMimeType(attachment.name) ?? 'application/octet-stream',
            ),
          ),
        ),
      );
    }
    return form;
  }
}
