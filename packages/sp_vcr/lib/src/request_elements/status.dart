// Adapted from dartvcr (GPL-3.0); see NOTICE.

import 'package:json_annotation/json_annotation.dart';

import 'package:sp_vcr/src/request_elements/http_element.dart';

part 'status.g.dart';

/// A class that represents an HTTP status.
@JsonSerializable(explicitToJson: true)
class Status extends HttpElement {
  /// Creates a new [Status] with the given [code] and [message].
  Status(this.code, this.message) : super();

  /// Creates a new [Status] from a JSON map.
  factory Status.fromJson(final Map<String, dynamic> input) =>
      _$StatusFromJson(input);

  /// The code of the status.
  @JsonKey(name: 'code')
  final int? code;

  /// The message of the status.
  @JsonKey(name: 'message')
  final String? message;

  /// Converts this [Status] to a JSON map.
  @override
  Map<String, dynamic> toJson() => _$StatusToJson(this);
}
