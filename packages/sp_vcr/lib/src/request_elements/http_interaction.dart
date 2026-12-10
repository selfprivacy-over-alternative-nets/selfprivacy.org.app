// Adapted from dartvcr (GPL-3.0); see NOTICE.

import 'dart:typed_data';

import 'package:dio/dio.dart' show RequestOptions, ResponseBody;
import 'package:http/http.dart' as http;
import 'package:json_annotation/json_annotation.dart';
import 'package:sp_vcr/src/censors.dart';
import 'package:sp_vcr/src/internal_utilities/body_codec.dart';
import 'package:sp_vcr/src/internal_utilities/content_type.dart';
import 'package:sp_vcr/src/internal_utilities/header_codec.dart';
import 'package:sp_vcr/src/request_elements/http_element.dart';
import 'package:sp_vcr/src/request_elements/request.dart';
import 'package:sp_vcr/src/request_elements/response.dart';
import 'package:sp_vcr/src/request_elements/status.dart';

part 'http_interaction.g.dart';

/// A class that represents a single HTTP interaction.
@JsonSerializable(explicitToJson: true)
class HttpInteraction extends HttpElement {
  /// Creates a new [HttpInteraction] with the given [duration], [recordedAt], [request], and [response].
  HttpInteraction(this.duration, this.recordedAt, this.request, this.response);

  /// Creates a new [HttpInteraction] from a JSON map.
  factory HttpInteraction.fromJson(final Map<String, dynamic> input) =>
      _$HttpInteractionFromJson(input);

  /// Creates a new [HttpInteraction] from a [http.Response] and [Censors] rules.
  factory HttpInteraction.fromHttpResponse(
    final http.Response response,
    final Censors censors,
  ) {
    final Request request = Request.fromHttpRequest(response.request!, censors);
    final EncodedBody encodedResponseBody = encodeBody(response.bodyBytes);
    String responseBody = encodedResponseBody.body;
    if (encodedResponseBody.bodyEncoding == BodyEncoding.text) {
      final ContentType responseBodyContentType =
          fromString(response.headers['content-type']) ??
          determineContentType(responseBody) ??
          ContentType.text;
      responseBody = censors.applyBodyParameterCensors(
        responseBody,
        responseBodyContentType,
      );
    }

    Map<String, String> responseHeaders = censors.applyHeaderCensors(
      response.headers,
    );
    responseHeaders = normalizeContentLength(
      responseHeaders,
      decodeBody(responseBody, encodedResponseBody.bodyEncoding).length,
    );
    final status = Status(response.statusCode, response.reasonPhrase);
    final recordedResponse = Response(
      responseBody,
      responseHeaders,
      status,
      bodyEncoding: encodedResponseBody.bodyEncoding,
    );

    return HttpInteraction(0, DateTime.now(), request, recordedResponse);
  }

  /// Creates an interaction from Dio request and response data.
  factory HttpInteraction.fromInteraction({
    required final RequestOptions requestOptions,
    required final Uint8List? requestBodyBytes,
    required final ResponseBody response,
    required final Uint8List responseBodyBytes,
    required final Censors censors,
  }) => HttpInteraction(
    0,
    DateTime.now(),
    Request.fromRequestOptions(requestOptions, requestBodyBytes, censors),
    Response.fromResponseBody(response, responseBodyBytes, censors),
  );

  /// The duration of the request in milliseconds.
  @JsonKey(name: 'duration')
  int duration;

  /// The time at which the request was recorded.
  @JsonKey(name: 'recorded_at')
  final DateTime recordedAt;

  /// The [Request] that was made.
  @JsonKey(name: 'request')
  final Request request;

  /// The [Response] that was received.
  @JsonKey(name: 'response')
  final Response response;

  /// Converts this [HttpInteraction] to a JSON map.
  @override
  Map<String, dynamic> toJson() => _$HttpInteractionToJson(this);

  /// Creates a new [http.StreamedResponse] from this [HttpInteraction].
  http.StreamedResponse toStreamedResponse(final Censors censors) {
    final Uint8List body = decodeBody(response.body, response.bodyEncoding);
    Map<String, String> headers = censors.applyHeaderCensors(response.headers);
    headers = normalizeContentLength(headers, body.length);
    return http.StreamedResponse(
      http.ByteStream.fromBytes(body),
      response.status.code ?? 200,
      reasonPhrase: response.status.message,
      contentLength: body.length,
      request: http.Request(request.method, request.uri),
      headers: headers,
    );
  }

  /// Creates a Dio response body from this interaction.
  ResponseBody toResponseBody(final Censors censors) =>
      Response.toResponseBody(response, censors);
}
