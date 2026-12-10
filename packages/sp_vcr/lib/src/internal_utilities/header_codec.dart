import 'package:dio/dio.dart' show Headers;

Map<String, String> encodeDioRequestHeaders(
  final Map<String, dynamic> headers,
) {
  final Map<String, String> encodedHeaders = <String, String>{};

  for (final MapEntry<String, dynamic> entry in headers.entries) {
    final Object? value = entry.value;
    if (value == null) {
      continue;
    }
    if (value is List<Object?>) {
      if (value.isEmpty) {
        continue;
      }
      encodedHeaders[entry.key] = value.join(', ');
    } else {
      encodedHeaders[entry.key] = value.toString();
    }
  }

  return encodedHeaders;
}

Map<String, String> encodeDioResponseHeaders(
  final Map<String, List<String>> headers,
) => <String, String>{
  for (final MapEntry<String, List<String>> entry in headers.entries)
    if (entry.value.isNotEmpty) entry.key: entry.value.join(', '),
};

Map<String, List<String>> decodeDioResponseHeaders(
  final Map<String, String> headers,
) => headers.map(
  (final String key, final String value) =>
      MapEntry<String, List<String>>(key, <String>[value]),
);

Map<String, String> normalizeContentLength(
  final Map<String, String> headers,
  final int bodyLength,
) {
  final Map<String, String> normalizedHeaders = Map<String, String>.from(
    headers,
  );

  for (final String key in normalizedHeaders.keys) {
    if (key.toLowerCase() == Headers.contentLengthHeader) {
      normalizedHeaders[key] = bodyLength.toString();
      break;
    }
  }

  return normalizedHeaders;
}
