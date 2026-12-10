// Adapted from dartvcr (GPL-3.0); see NOTICE.

import 'package:dio/dio.dart' as dio;
import 'package:http/http.dart' as http;
import 'package:sp_vcr/src/defaults.dart';

/// Returns true if the given [content] is a JSON map.
///
/// ```dart
/// isJsonMap({}); // true
/// isJsonMap([]); // false
/// isJsonMap(''); // false
/// ```
bool isJsonMap(final Object? content) => content is Map<String, dynamic>;

/// Returns true if the given [content] is a JSON list.
///
/// ```dart
/// isJsonList([]); // true
/// isJsonList({}); // false
/// isJsonList(''); // false
/// ```
bool isJsonList(final Object? content) => content is List<dynamic>;

/// Returns true if the given [response] came from a recording.
bool responseCameFromRecording(final http.Response response) =>
    response.headers.containsKey(viaRecordingHeaderKey);

/// Returns true if the given Dio [response] came from a recording.
bool dioResponseCameFromRecording(final dio.Response response) =>
    response.headers.map.keys.any(
      (final String key) =>
          key.toLowerCase() == viaRecordingHeaderKey.toLowerCase(),
    );
