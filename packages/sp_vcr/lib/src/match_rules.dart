// Adapted from dartvcr (GPL-3.0); see NOTICE.

import 'dart:convert';

import 'package:sp_vcr/src/censor_element.dart';
import 'package:sp_vcr/src/censors.dart';
import 'package:sp_vcr/src/request_elements/request.dart';

/// A class representing a set of rules to determine if two requests match.
class MatchRules {
  /// Creates a new [MatchRules].
  ///
  /// ```dart
  /// MatchRules rules = MatchRules();
  /// ```
  MatchRules() : _rules = [];

  /// The list of rules that will be used to match requests.
  final List<MatchRule> _rules;

  /// A pre-configured set of rules that will match requests based on the full URL and method.
  static MatchRules get defaultMatchRules =>
      MatchRules().byMethod().byFullUrl(preserveQueryOrder: false);

  /// A pre-configured set of rules that will match requests based on the full URL, method, and body.
  static MatchRules get defaultStrictMatchRules =>
      MatchRules().byMethod().byFullUrl(preserveQueryOrder: true).byBody();

  /// Returns true if the given [received] request matches the given [recorded] request based on the configured rules.
  bool requestsMatch(final Request received, final Request recorded) {
    if (_rules.isEmpty) {
      return true;
    }

    for (final rule in _rules) {
      if (!rule(received, recorded)) {
        return false;
      }
    }
    return true;
  }

  /// Enforces that both requests have the base URL (host).
  ///
  /// ```dart
  /// MatchRules rules = MatchRules().byBaseUrl();
  /// ```
  MatchRules byBaseUrl() {
    _by(
      (final Request received, final Request recorded) =>
          received.uri.host == recorded.uri.host,
    );
    return this;
  }

  /// Enforces that both requests have the same full URL.
  ///
  /// If [preserveQueryOrder] is true, the order of the query parameters must match as well.
  /// If [preserveQueryOrder] is false, the order of the query parameters is ignored.
  ///
  /// ```dart
  /// MatchRules rules = MatchRules().byFullUrl();
  /// ```
  MatchRules byFullUrl({final bool preserveQueryOrder = false}) {
    _by((final Request received, final Request recorded) {
      if (preserveQueryOrder) {
        return received.uri.toString() == recorded.uri.toString();
      } else {
        if (received.uri.replace(query: '') !=
            recorded.uri.replace(query: '')) {
          return false;
        }
        final Map<String, String> receivedQuery = received.uri.queryParameters;
        final Map<String, String> recordedQuery = recorded.uri.queryParameters;
        if (receivedQuery.length != recordedQuery.length) {
          return false;
        }
        for (final String key in receivedQuery.keys) {
          if (!recordedQuery.containsKey(key)) {
            return false;
          }
          if (receivedQuery[key] != recordedQuery[key]) {
            return false;
          }
        }
        return true;
      }
    });
    return this;
  }

  /// Enforces that both requests have the same HTTP method.
  ///
  /// ```dart
  /// MatchRules rules = MatchRules().byMethod();
  MatchRules byMethod() {
    _by(
      (final Request received, final Request recorded) =>
          received.method == recorded.method,
    );
    return this;
  }

  /// Enforces that both requests have the same body.
  ///
  /// Ignore specific [ignoreElements] in the body when comparing.
  ///
  /// ```dart
  /// MatchRules rules = MatchRules().byBody();
  MatchRules byBody({final List<CensorElement> ignoreElements = const []}) {
    _by((final Request received, final Request recorded) {
      if (received.body == null && recorded.body == null) {
        // both have null bodies, so they match
        return true;
      } else if (received.body == null || recorded.body == null) {
        // one has a null body, so they don't match
        return false;
      } else {
        final String receivedBody = Censors.censorJsonData(
          received.body!,
          'FILTERED',
          ignoreElements,
        );
        final String recordedBody = Censors.censorJsonData(
          recorded.body!,
          'FILTERED',
          ignoreElements,
        );

        if (receivedBody == recordedBody) {
          return true;
        }
      }
      return false;
    });
    return this;
  }

  /// Enforces that both requests are the exact same (headers, body, etc.).
  ///
  /// ```dart
  /// MatchRules rules = MatchRules().byEverything();
  /// ```
  MatchRules byEverything() {
    _by((final Request received, final Request recorded) {
      final String receivedRequest = jsonEncode(received);
      final String recordedRequest = jsonEncode(recorded);
      return receivedRequest == recordedRequest;
    });
    return this;
  }

  /// Enforces that both requests have the same header with the given [headerKey].
  ///
  /// ```dart
  /// MatchRules rules = MatchRules().byHeader("Content-Type");
  /// ```
  MatchRules byHeader(final String headerKey) {
    _by((final Request received, final Request recorded) {
      if (received.headers.containsKey(headerKey) &&
          recorded.headers.containsKey(headerKey)) {
        return received.headers[headerKey] == recorded.headers[headerKey];
      } else {
        return false;
      }
    });
    return this;
  }

  /// Enforces that both requests have the same headers.
  ///
  /// If [exact] is true, then both requests must have the exact same headers.
  /// If [exact] is false, then as long as the evaluated request has all the headers of the matching request (and potentially more), the match is considered valid.
  ///
  /// ```dart
  /// MatchRules rules = MatchRules().byHeaders();
  /// ```
  MatchRules byHeaders({final bool exact = false}) {
    if (exact) {
      // first, we'll check that there are the same number of headers in both requests. If they're are, then the second check is guaranteed to compare all headers.
      _by(
        (final Request received, final Request recorded) =>
            received.headers.length == recorded.headers.length,
      );
    }

    // now we'll check that all headers in the evaluated request are present in the matching request.
    _by((final Request received, final Request recorded) {
      for (final String key in received.headers.keys) {
        if (!recorded.headers.containsKey(key) ||
            recorded.headers[key] != received.headers[key]) {
          return false;
        }
      }
      return true;
    });
    return this;
  }

  /// Enforces that both requests match the given [rule].
  void _by(final MatchRule rule) {
    _rules.add(rule);
  }
}

/// A function that determines if two requests match.
typedef MatchRule = bool Function(Request received, Request recorded);
