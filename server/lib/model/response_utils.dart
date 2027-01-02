import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';

extension AddHeader on Map<String, /* String | List<String> */ Object> {
  Map<String, /* String | List<String> */ Object> addHeader(
    Map<String, /* String | List<String> */ Object> newHeader,
  ) {
    for (final entry in newHeader.entries) {
      final key = entry.key;
      if (containsKey(key)) {
        continue;
      }
      this[key] = entry.value;
    }
    return this;
  }
}

extension ResponseExtensions on Response {
  static Response notImplemented(
    Object? body, {
    Map<String, /* String | List<String> */ Object>? headers,
    Map<String, Object>? context,
  }) => Response(
    HttpStatus.notImplemented,
    body: json.encode(body),
    headers: headers,
    context: context,
  );
}
