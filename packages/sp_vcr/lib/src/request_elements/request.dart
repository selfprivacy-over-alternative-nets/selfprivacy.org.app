// Adapted from dartvcr (GPL-3.0); see NOTICE.

import 'dart:typed_data';

import 'package:dio/dio.dart' show RequestOptions;
import 'package:http/http.dart' as http;
import 'package:json_annotation/json_annotation.dart';
import 'package:sp_vcr/src/censors.dart';
import 'package:sp_vcr/src/internal_utilities/body_codec.dart';
import 'package:sp_vcr/src/internal_utilities/content_type.dart';
import 'package:sp_vcr/src/internal_utilities/header_codec.dart';
import 'package:sp_vcr/src/request_elements/http_element.dart';

part 'request.g.dart';

/// A class that represents a single HTTP request.
@JsonSerializable(explicitToJson: true)
class Request extends HttpElement {
  /// Creates a new [Request] with the given [body], [headers], [method], and [uri].
  Request(
    this.body,
    this.headers,
    this.method,
    this.uri, {
    this.bodyEncoding = BodyEncoding.text,
  }) : super();

  /// Creates a new [Request] from a JSON map.
  factory Request.fromJson(final Map<String, dynamic> input) =>
      _$RequestFromJson(input);

  /// Creates a new [Request] from a [http.BaseRequest] and [Censors] rules.
  factory Request.fromHttpRequest(
    final http.BaseRequest request,
    final Censors censors,
  ) => Request._fromBytes(
    bodyBytes: request is http.Request ? request.bodyBytes : Uint8List(0),
    censors: censors,
    contentType: request.headers['content-type'],
    headers: request.headers,
    method: request.method,
    uri: request.url,
  );

  /// Creates a cassette request from Dio [options] and the drained [bodyBytes].
  factory Request.fromRequestOptions(
    final RequestOptions options,
    final Uint8List? bodyBytes,
    final Censors censors,
  ) => Request._fromBytes(
    bodyBytes: bodyBytes ?? Uint8List(0),
    censors: censors,
    contentType: options.contentType,
    headers: encodeDioRequestHeaders(options.headers),
    method: options.method.toUpperCase(),
    uri: options.uri,
  );

  factory Request._fromBytes({
    required final Uint8List bodyBytes,
    required final Censors censors,
    required final String? contentType,
    required final Map<String, String> headers,
    required final String method,
    required final Uri uri,
  }) {
    final EncodedBody encodedBody = encodeBody(bodyBytes);
    String body = encodedBody.body;
    if (encodedBody.bodyEncoding == BodyEncoding.text) {
      final ContentType detectedContentType =
          fromString(contentType) ??
          determineContentType(body) ??
          ContentType.text;
      body = censors.applyBodyParameterCensors(body, detectedContentType);
    }

    String censoredUri = censors.applyUrlPathCensors(uri.toString());
    censoredUri = censors.applyQueryCensors(censoredUri);

    Map<String, String> censoredHeaders = censors.applyHeaderCensors(headers);
    censoredHeaders = normalizeContentLength(
      censoredHeaders,
      decodeBody(body, encodedBody.bodyEncoding).length,
    );

    return Request(
      body,
      censoredHeaders,
      method,
      Uri.parse(censoredUri),
      bodyEncoding: encodedBody.bodyEncoding,
    );
  }

  /// The body of the request.
  @JsonKey(name: 'body')
  final String? body;

  @JsonKey(name: 'bodyEncoding', defaultValue: BodyEncoding.text)
  final BodyEncoding bodyEncoding;

  /// The headers of the request.
  @JsonKey(name: 'headers')
  final Map<String, String> headers;

  /// The HTTP method of the request.
  @JsonKey(name: 'method')
  final String method;

  /// The URI of the request.
  @JsonKey(name: 'uri')
  final Uri uri;

  /// Converts this [Request] to a JSON map.
  @override
  Map<String, dynamic> toJson() => _$RequestToJson(this);
}
