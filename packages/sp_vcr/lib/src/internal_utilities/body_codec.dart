import 'dart:convert';
import 'dart:typed_data';

enum BodyEncoding { text, base64 }

typedef EncodedBody = ({String body, BodyEncoding bodyEncoding});

EncodedBody encodeBody(final Uint8List bytes) {
  try {
    final bool hasByteOrderMark =
        bytes.length >= 3 &&
        bytes[0] == 0xef &&
        bytes[1] == 0xbb &&
        bytes[2] == 0xbf;
    final String body = utf8.decode(bytes);
    return (
      body: hasByteOrderMark ? '\uFEFF$body' : body,
      bodyEncoding: BodyEncoding.text,
    );
  } on FormatException {
    return (body: base64Encode(bytes), bodyEncoding: BodyEncoding.base64);
  }
}

Uint8List decodeBody(final String? body, final BodyEncoding bodyEncoding) {
  final String value = body ?? '';
  return switch (bodyEncoding) {
    BodyEncoding.text => Uint8List.fromList(utf8.encode(value)),
    BodyEncoding.base64 => Uint8List.fromList(base64Decode(value)),
  };
}
