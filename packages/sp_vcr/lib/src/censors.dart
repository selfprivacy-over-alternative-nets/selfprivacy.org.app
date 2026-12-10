// Adapted from dartvcr (GPL-3.0); see NOTICE.

import 'dart:convert';

import 'package:sp_vcr/src/censor_element.dart';
import 'package:sp_vcr/src/censor_policy.dart';
import 'package:sp_vcr/src/defaults.dart';
import 'package:sp_vcr/src/internal_utilities/content_type.dart';
import 'package:sp_vcr/src/utilities.dart';
import 'package:sp_vcr/src/vcr_exception.dart';

/// A class representing a set of rules to censor elements from requests and responses.
class Censors {
  /// Creates a set of censor rules that replace matching values with
  /// [censorString].
  Censors({final String censorString = '******'})
    : _censorString = censorString,
      _bodyElementsToCensor = [],
      _formBodyElementsToCensor = [],
      _headerElementsToCensor = [],
      _queryElementsToCensor = [],
      _urlPathPatterns = [];

  final String _censorString;
  final List<CensorElement> _bodyElementsToCensor;
  final List<CensorElement> _formBodyElementsToCensor;
  final List<CensorElement> _headerElementsToCensor;
  final List<CensorElement> _queryElementsToCensor;
  final List<_ParsedUrlPathPattern> _urlPathPatterns;
  static final RegExp _invalidPercentEscape = RegExp('%(?![0-9A-Fa-f]{2})');
  static final RegExp _placeholderPattern = RegExp(
    r'^\{[A-Za-z_][A-Za-z0-9_]*\}$',
  );
  static final RegExp _brace = RegExp('[{}]');
  static final RegExp _whitespace = RegExp(r'\s');

  /// Adds all rules in [policy] and returns this instance.
  ///
  /// Registration is additive and preserves the policy order. This method
  /// throws [VCRException] if a URL path pattern is invalid.
  Censors withPolicy(final CensorPolicy policy) {
    censorUrlPathPatterns(policy.urlPathPatterns);
    return this
      ..censorHeaderElementsByKeys(policy.headerKeys)
      ..censorBodyElementsByKeys(policy.jsonBodyKeys)
      ..censorQueryElementsByKeys(policy.queryKeys)
      ..censorFormBodyElementsByKeys(policy.formBodyKeys);
  }

  /// Adds [elements] that censor matching JSON body keys.
  Censors censorBodyElements(final List<CensorElement> elements) {
    _bodyElementsToCensor.addAll(elements);
    return this;
  }

  /// Adds JSON body key rules for [keys] and returns this instance.
  ///
  /// Matching ignores case unless [caseSensitive] is true.
  Censors censorBodyElementsByKeys(
    final List<String> keys, {
    final bool caseSensitive = false,
  }) {
    _bodyElementsToCensor.addAll(
      keys.map((final key) => CensorElement(key, caseSensitive: caseSensitive)),
    );
    return this;
  }

  /// Adds [elements] that censor matching form body fields.
  Censors censorFormBodyElements(final List<CensorElement> elements) {
    _formBodyElementsToCensor.addAll(elements);
    return this;
  }

  /// Adds form body key rules for [keys] and returns this instance.
  ///
  /// Matching ignores case unless [caseSensitive] is true.
  Censors censorFormBodyElementsByKeys(
    final List<String> keys, {
    final bool caseSensitive = false,
  }) {
    _formBodyElementsToCensor.addAll(
      keys.map((final key) => CensorElement(key, caseSensitive: caseSensitive)),
    );
    return this;
  }

  /// Adds [elements] that censor matching request headers.
  Censors censorHeaderElements(final List<CensorElement> elements) {
    _headerElementsToCensor.addAll(elements);
    return this;
  }

  /// Adds header key rules for [keys] and returns this instance.
  ///
  /// Matching ignores case unless [caseSensitive] is true.
  Censors censorHeaderElementsByKeys(
    final List<String> keys, {
    final bool caseSensitive = false,
  }) {
    _headerElementsToCensor.addAll(
      keys.map((final key) => CensorElement(key, caseSensitive: caseSensitive)),
    );
    return this;
  }

  /// Adds [elements] that censor matching query parameters.
  Censors censorQueryElements(final List<CensorElement> elements) {
    _queryElementsToCensor.addAll(elements);
    return this;
  }

  /// Adds query key rules for [keys] and returns this instance.
  ///
  /// Matching ignores case unless [caseSensitive] is true.
  Censors censorQueryElementsByKeys(
    final List<String> keys, {
    final bool caseSensitive = false,
  }) {
    _queryElementsToCensor.addAll(
      keys.map((final key) => CensorElement(key, caseSensitive: caseSensitive)),
    );
    return this;
  }

  /// Adds full-path [patterns] that replace placeholder segments.
  ///
  /// This method validates every pattern before it changes this instance. It
  /// throws [VCRException] if a pattern is not an absolute path, contains URI
  /// components other than a path, has invalid percent escapes, or has invalid
  /// placeholders.
  Censors censorUrlPathPatterns(final List<UrlPathPattern> patterns) {
    final List<_ParsedUrlPathPattern> parsedPatterns = patterns
        .map((final pattern) => _parseUrlPathPattern(pattern.pattern))
        .toList();
    _urlPathPatterns.addAll(parsedPatterns);
    return this;
  }

  /// Censors matching URL path segments and returns a URL string.
  ///
  /// A URL without a full path match is returned unchanged. Literal segments
  /// are case-sensitive. Placeholder segments require a non-empty value.
  String applyUrlPathCensors(final String url) {
    if (_urlPathPatterns.isEmpty) {
      return url;
    }

    final Uri uri = Uri.parse(url);
    final List<String> requestSegments;
    try {
      requestSegments = uri.pathSegments;
    } on FormatException {
      return url;
    }

    for (final _ParsedUrlPathPattern pattern in _urlPathPatterns) {
      if (pattern.segments.length != requestSegments.length) {
        continue;
      }

      final List<String> censoredSegments = List<String>.from(requestSegments);
      bool matches = true;
      for (int index = 0; index < pattern.segments.length; index++) {
        final _UrlPathSegment patternSegment = pattern.segments[index];
        final String requestSegment = requestSegments[index];
        if (patternSegment.placeholder != null) {
          if (requestSegment.isEmpty) {
            matches = false;
            break;
          }
          censoredSegments[index] = patternSegment.placeholder!;
        } else if (patternSegment.literal != requestSegment) {
          matches = false;
          break;
        }
      }

      if (matches) {
        return uri.replace(pathSegments: censoredSegments).toString();
      }
    }

    return url;
  }

  /// Applies body rules that match [contentType] to [body].
  ///
  /// JSON and form bodies can change. Text, HTML, and XML bodies are returned
  /// unchanged. This method throws [VCRException] when a form key cannot be
  /// decoded or a censored assignment has an unterminated quoted value.
  String applyBodyParameterCensors(
    final String body,
    final ContentType contentType,
  ) {
    if (body.isEmpty) {
      return body;
    }

    final List<CensorElement> elementsToCensor = switch (contentType) {
      ContentType.json => _bodyElementsToCensor,
      ContentType.form => _formBodyElementsToCensor,
      ContentType.html ||
      ContentType.text ||
      ContentType.xml => const <CensorElement>[],
    };
    if (elementsToCensor.isEmpty) {
      return body;
    }

    try {
      return switch (contentType) {
        ContentType.json => censorJsonData(
          body,
          _censorString,
          _bodyElementsToCensor,
        ),
        ContentType.form => _censorFormBody(body, _formBodyElementsToCensor),
        ContentType.html || ContentType.text || ContentType.xml => body,
      };
    } on VCRException {
      rethrow;
    } catch (_) {
      throw VCRException('Body is not valid serializable type');
    }
  }

  Map<String, String> _removeNullValuesFromMap(final Map<String, String?> map) {
    final Map<String, String> result = {};
    map.forEach((final String key, final String? value) {
      if (value != null) {
        result[key] = value;
      }
    });
    return result;
  }

  String _censorFormBody(
    final String body,
    final List<CensorElement> elementsToCensor,
  ) {
    final String encodedCensorString = Uri(
      queryParameters: <String, String>{'': _censorString},
    ).query.substring(1);
    return body
        .split('&')
        .map((final String field) {
          final int separatorIndex = field.indexOf('=');
          if (separatorIndex == -1) {
            return field;
          }

          final String rawKey = field.substring(0, separatorIndex);
          final String key = Uri.decodeQueryComponent(rawKey);
          if (!elementShouldBeCensored(key, elementsToCensor)) {
            return field;
          }

          return '$rawKey=$encodedCensorString';
        })
        .join('&');
  }

  /// Applies the header censors to [headers].
  Map<String, String> applyHeaderCensors(final Map<String, String?>? headers) {
    if (headers == null || headers.isEmpty) {
      return {};
    }

    if (_headerElementsToCensor.isEmpty) {
      return _removeNullValuesFromMap(headers);
    }

    final Map<String, String> newHeaders = <String, String>{};
    headers.forEach((final String key, final String? value) {
      if (value == null) {
        return;
      }
      if (elementShouldBeCensored(key, _headerElementsToCensor)) {
        newHeaders[key] = _censorString;
      } else {
        newHeaders[key] = value;
      }
    });

    return newHeaders;
  }

  /// Applies query parameter censors to [url].
  String applyQueryCensors(final String url) {
    if (_queryElementsToCensor.isEmpty) {
      return url;
    }

    final Uri uri = Uri.parse(url);
    final Map<String, dynamic> newQueryParameters = <String, dynamic>{};
    uri.queryParameters.forEach((final String key, final String value) {
      if (elementShouldBeCensored(key, _queryElementsToCensor)) {
        newQueryParameters[key] = _censorString;
      } else {
        newQueryParameters[key] = value;
      }
    });

    return Uri(
      scheme: uri.scheme,
      userInfo: uri.userInfo,
      host: uri.host,
      port: uri.port,
      path: uri.path,
      queryParameters: newQueryParameters,
    ).toString();
  }

  /// Censors [elementsToCensor] in JSON [body] with [censorString].
  static String censorJsonData(
    final String body,
    final String censorString,
    final List<CensorElement> elementsToCensor,
  ) {
    try {
      final dynamic jsonData = jsonDecode(body);
      if (isJsonMap(jsonData)) {
        return jsonEncode(censorMap(jsonData, censorString, elementsToCensor));
      }
      if (isJsonList(jsonData)) {
        return jsonEncode(censorList(jsonData, censorString, elementsToCensor));
      }
      return body;
    } on VCRException {
      rethrow;
    } catch (_) {
      return body;
    }
  }

  /// Censors [elementsToCensor] in [map] with [censorString].
  static Map<String, dynamic> censorMap(
    final Map<String, dynamic> map,
    final String censorString,
    final List<CensorElement> elementsToCensor,
  ) {
    if (elementsToCensor.isEmpty) {
      return map;
    }

    final Map<String, dynamic> censoredMap = <String, dynamic>{};
    map.forEach((final String key, final value) {
      if (elementShouldBeCensored(key, elementsToCensor)) {
        if (value == null) {
          censoredMap[key] = null;
        } else if (isJsonMap(value)) {
          censoredMap[key] = <String, dynamic>{};
        } else if (isJsonList(value)) {
          censoredMap[key] = <dynamic>[];
        } else {
          censoredMap[key] = censorString;
        }
      } else if (value == null) {
        censoredMap[key] = null;
      } else if (isJsonMap(value)) {
        censoredMap[key] = censorMap(value, censorString, elementsToCensor);
      } else if (isJsonList(value)) {
        censoredMap[key] = censorList(value, censorString, elementsToCensor);
      } else if (value is String) {
        censoredMap[key] = _censorAssignments(
          value,
          censorString,
          elementsToCensor,
        );
      } else {
        censoredMap[key] = value;
      }
    });

    return censoredMap;
  }

  /// Censors [elementsToCensor] in [list] with [censorString].
  static List<dynamic> censorList(
    final List<dynamic> list,
    final String censorString,
    final List<CensorElement> elementsToCensor,
  ) {
    if (elementsToCensor.isEmpty) {
      return list;
    }

    return list.map((final element) {
      if (isJsonMap(element)) {
        return censorMap(element, censorString, elementsToCensor);
      }
      if (isJsonList(element)) {
        return censorList(element, censorString, elementsToCensor);
      }
      if (element is String) {
        return _censorAssignments(element, censorString, elementsToCensor);
      }
      return element;
    }).toList();
  }

  static String _censorAssignments(
    final String value,
    final String censorString,
    final List<CensorElement> elementsToCensor,
  ) {
    final StringBuffer result = StringBuffer();
    int copiedUntil = 0;
    int index = 0;

    while (index < value.length) {
      if (!_isIdentifierStart(value.codeUnitAt(index)) ||
          (index > 0 && _isIdentifierPart(value.codeUnitAt(index - 1)))) {
        index++;
        continue;
      }

      int identifierEnd = index + 1;
      while (identifierEnd < value.length &&
          _isIdentifierPart(value.codeUnitAt(identifierEnd))) {
        identifierEnd++;
      }
      if (identifierEnd == value.length ||
          value.codeUnitAt(identifierEnd) != 61) {
        index = identifierEnd;
        continue;
      }

      final String key = value.substring(index, identifierEnd);
      if (!elementShouldBeCensored(key, elementsToCensor)) {
        index = identifierEnd + 1;
        continue;
      }

      final int valueStart = identifierEnd + 1;
      int valueEnd = valueStart;
      String? quote;
      if (valueStart < value.length &&
          (value.codeUnitAt(valueStart) == 34 ||
              value.codeUnitAt(valueStart) == 39)) {
        quote = String.fromCharCode(value.codeUnitAt(valueStart));
        valueEnd = _findClosingQuote(value, valueStart, quote);
        if (valueEnd == -1) {
          throw VCRException(
            'Body contains an unterminated quoted assignment for censored key "$key".',
          );
        }
        result
          ..write(value.substring(copiedUntil, valueStart + 1))
          ..write(censorString);
        copiedUntil = valueEnd;
        index = valueEnd + 1;
      } else {
        while (valueEnd < value.length &&
            !_whitespace.hasMatch(value[valueEnd])) {
          valueEnd++;
        }
        result
          ..write(value.substring(copiedUntil, valueStart))
          ..write(censorString);
        copiedUntil = valueEnd;
        index = valueEnd;
      }
    }

    result.write(value.substring(copiedUntil));
    return result.toString();
  }

  static int _findClosingQuote(
    final String value,
    final int openingQuoteIndex,
    final String quote,
  ) {
    for (int index = openingQuoteIndex + 1; index < value.length; index++) {
      if (value[index] != quote) {
        continue;
      }

      int precedingBackslashCount = 0;
      for (
        int backslashIndex = index - 1;
        backslashIndex >= 0 && value[backslashIndex] == r'\';
        backslashIndex--
      ) {
        precedingBackslashCount++;
      }
      if (precedingBackslashCount.isEven) {
        return index;
      }
    }
    return -1;
  }

  static bool _isIdentifierStart(final int codeUnit) =>
      codeUnit == 95 ||
      (codeUnit >= 65 && codeUnit <= 90) ||
      (codeUnit >= 97 && codeUnit <= 122);

  static bool _isIdentifierPart(final int codeUnit) =>
      _isIdentifierStart(codeUnit) || (codeUnit >= 48 && codeUnit <= 57);

  static _ParsedUrlPathPattern _parseUrlPathPattern(final String pattern) {
    if (!pattern.startsWith('/') || _invalidPercentEscape.hasMatch(pattern)) {
      throw _invalidUrlPathPattern(pattern);
    }

    final Uri uri;
    try {
      uri = Uri.parse(pattern);
    } on FormatException {
      throw _invalidUrlPathPattern(pattern);
    }
    if (uri.hasScheme || uri.hasAuthority || uri.hasQuery || uri.hasFragment) {
      throw _invalidUrlPathPattern(pattern);
    }

    try {
      final List<_UrlPathSegment> segments = _splitAbsolutePath(pattern).map((
        final String rawSegment,
      ) {
        if (_placeholderPattern.hasMatch(rawSegment)) {
          return _UrlPathSegment(placeholder: rawSegment);
        }
        if (_brace.hasMatch(rawSegment)) {
          throw _invalidUrlPathPattern(pattern);
        }
        return _UrlPathSegment(literal: Uri.decodeComponent(rawSegment));
      }).toList();
      return _ParsedUrlPathPattern(segments);
    } on FormatException {
      throw _invalidUrlPathPattern(pattern);
    }
  }

  static List<String> _splitAbsolutePath(final String path) {
    final String withoutLeadingSlash = path.substring(1);
    if (withoutLeadingSlash.isEmpty) {
      return <String>[];
    }
    return withoutLeadingSlash.split('/');
  }

  static VCRException _invalidUrlPathPattern(final String pattern) =>
      VCRException('Invalid URL path censor pattern "$pattern".');

  /// Returns whether [foundKey] matches [elementsToCensor].
  static bool elementShouldBeCensored(
    final String foundKey,
    final List<CensorElement> elementsToCensor,
  ) =>
      elementsToCensor.isNotEmpty &&
      elementsToCensor.any(
        (final CensorElement element) => element.matches(foundKey),
      );

  /// Returns a new [Censors] with no rules.
  static Censors get defaultCensors => Censors();

  /// Returns a new [Censors] with common credential query and header rules.
  static Censors get defaultCredentialCensors => Censors()
      .censorQueryElementsByKeys(credentialParametersToHide)
      .censorHeaderElementsByKeys(credentialHeadersToHide);
}

class _ParsedUrlPathPattern {
  const _ParsedUrlPathPattern(this.segments);

  final List<_UrlPathSegment> segments;
}

class _UrlPathSegment {
  const _UrlPathSegment({this.literal, this.placeholder});

  final String? literal;
  final String? placeholder;
}
