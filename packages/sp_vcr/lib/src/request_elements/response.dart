// Adapted from dartvcr (GPL-3.0); see NOTICE.

import 'dart:typed_data';

import 'package:dio/dio.dart' show ResponseBody;
import 'package:http/http.dart' as http;
import 'package:json_annotation/json_annotation.dart';
import 'package:sp_vcr/src/censors.dart';
import 'package:sp_vcr/src/internal_utilities/body_codec.dart';
import 'package:sp_vcr/src/internal_utilities/content_type.dart';
import 'package:sp_vcr/src/internal_utilities/header_codec.dart';
import 'package:sp_vcr/src/request_elements/http_element.dart';
import 'package:sp_vcr/src/request_elements/status.dart';

part 'response.g.dart';

/// A class that represents an HTTP response.
@JsonSerializable(explicitToJson: true)
class Response extends HttpElement {
  /// Creates a new [Response] with the given [body], [headers], and [status].
  Response(
    this.body,
    this.headers,
    this.status, {
    this.bodyEncoding = BodyEncoding.text,
  }) : super();

  /// Creates a new [Response] from a JSON map.
  factory Response.fromJson(final Map<String, dynamic> input) =>
      _$ResponseFromJson(input);

  /// The body of the response.
  @JsonKey(name: 'body')
  final String? body;

  @JsonKey(name: 'bodyEncoding', defaultValue: BodyEncoding.text)
  final BodyEncoding bodyEncoding;

  /// The headers of the response.
  @JsonKey(name: 'headers')
  final Map<String, String> headers;

  /// The HTTP status of the response.
  @JsonKey(name: 'status')
  final Status status;

  /// Converts this [Response] to a JSON map.
  @override
  Map<String, dynamic> toJson() => _$ResponseToJson(this);

  /// Creates a new [http.StreamedResponse] from a [http.Response] and [Censors] rules.
  static Future<http.StreamedResponse> toStream(
    final http.Response response,
    final Censors censors,
  ) async {
    Map<String, String> headers = censors.applyHeaderCensors(response.headers);
    headers = normalizeContentLength(headers, response.bodyBytes.length);

    return http.StreamedResponse(
      Stream.fromIterable([response.bodyBytes]),
      response.statusCode,
      request: response.request,
      headers: headers,
      isRedirect: response.isRedirect,
      persistentConnection: response.persistentConnection,
      reasonPhrase: response.reasonPhrase,
    );
  }

  /// Creates a new [http.Response] from a [http.StreamedResponse] and [Censors] rules.
  static Future<http.Response> fromStream(
    final http.StreamedResponse response,
    final Censors censors,
  ) async {
    final body = await response.stream.toBytes();
    Map<String, String> headers = censors.applyHeaderCensors(response.headers);
    headers = normalizeContentLength(headers, body.length);
    return http.Response.bytes(
      body,
      response.statusCode,
      request: response.request,
      headers: headers,
      isRedirect: response.isRedirect,
      persistentConnection: response.persistentConnection,
      reasonPhrase: response.reasonPhrase,
    );
  }

  /// Creates a cassette response from a Dio [response] and its drained [bodyBytes].
  static Response fromResponseBody(
    final ResponseBody response,
    final Uint8List bodyBytes,
    final Censors censors,
  ) {
    final EncodedBody encodedBody = encodeBody(bodyBytes);
    Map<String, String> headers = encodeDioResponseHeaders(response.headers);
    String body = encodedBody.body;
    if (encodedBody.bodyEncoding == BodyEncoding.text) {
      final ContentType contentType =
          fromString(_headerValue(headers, 'content-type')) ??
          determineContentType(body) ??
          ContentType.text;
      body = censors.applyBodyParameterCensors(body, contentType);
    }

    headers = censors.applyHeaderCensors(headers);
    headers = normalizeContentLength(
      headers,
      decodeBody(body, encodedBody.bodyEncoding).length,
    );

    return Response(
      body,
      headers,
      Status(response.statusCode, response.statusMessage),
      bodyEncoding: encodedBody.bodyEncoding,
    );
  }

  /// Creates a Dio response body from a cassette [response].
  static ResponseBody toResponseBody(
    final Response response,
    final Censors censors,
  ) {
    final Uint8List body = decodeBody(response.body, response.bodyEncoding);
    Map<String, String> headers = censors.applyHeaderCensors(response.headers);
    headers = normalizeContentLength(headers, body.length);

    return ResponseBody.fromBytes(
      body,
      response.status.code ?? 200,
      headers: decodeDioResponseHeaders(headers),
      statusMessage: response.status.message,
    );
  }
}

String? _headerValue(
  final Map<String, String> headers,
  final String expectedKey,
) {
  for (final MapEntry<String, String> entry in headers.entries) {
    if (entry.key.toLowerCase() == expectedKey) {
      return entry.value;
    }
  }
  return null;
}
