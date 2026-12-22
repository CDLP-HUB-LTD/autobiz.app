import 'dart:convert';

import 'package:autobiz_app/core/config/base_response/base_response.dart';

class PublicWebsiteApiException implements Exception {
  const PublicWebsiteApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

BaseResponse<Object> decodePublicWebsiteResponse(Object? body) {
  final Object? decoded;
  try {
    decoded = body is String ? jsonDecode(body) : body;
  } on FormatException {
    if (body is String &&
        RegExp(
          r'^No\s+Action was provided$',
          caseSensitive: false,
        ).hasMatch(body.trim())) {
      throw const PublicWebsiteApiException(
        'This feature is currently unavailable on the server.',
      );
    }
    throw const PublicWebsiteApiException(
      'AutoBiz returned an unexpected response.',
    );
  }
  if (decoded is! Map<String, dynamic>) {
    throw const PublicWebsiteApiException(
      'AutoBiz returned an unexpected response.',
    );
  }
  final status = decoded['status'] ?? decoded['server_status'];
  if (status is! bool) {
    throw const PublicWebsiteApiException(
      'AutoBiz returned an incomplete response.',
    );
  }
  final message = decoded['server_message'];
  return BaseResponse(
    status: status,
    data: decoded['data'],
    serverMessage: message is String ? message.trim() : null,
  );
}

class WebsiteLocation {
  const WebsiteLocation({required this.id, required this.name});

  final String id;
  final String name;

  static List<WebsiteLocation> fromData(
    Object? data, {
    bool countries = false,
  }) {
    return [
      for (final entry in websiteRows(data).whereType<Map<String, dynamic>>())
        if (websiteText(entry[countries ? 'country_id' : 'id']) case final id?)
          if (websiteText(entry[countries ? 'country_name' : 'name'])
              case final name?)
            WebsiteLocation(id: id, name: name),
    ];
  }
}

class WebsitePageDescription {
  const WebsitePageDescription({required this.type, required this.description});

  final String type;
  final String? description;

  static WebsitePageDescription? fromData(Object? data) {
    if (data is! Map<String, dynamic>) return null;
    final type = websiteText(data['page_type']);
    if (type == null) return null;
    return WebsitePageDescription(
      type: type,
      description: websiteText(data['description']),
    );
  }
}

List<Object?> websiteRows(Object? data) => data is List ? data : const [];

String? websiteText(Object? value) {
  final text = switch (value) {
    String value => value.trim(),
    num value => value.toString(),
    _ => '',
  };
  return text.isEmpty ? null : text;
}
