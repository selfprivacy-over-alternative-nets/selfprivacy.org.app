/// Declares the elements to censor for one provider.
///
/// All key lists use [CensorElement]'s default case-insensitive matching.
/// [jsonBodyKeys] censor JSON object keys and exact `KEY=value` assignments
/// inside JSON string values. [urlPathPatterns] match complete URL paths.
class CensorPolicy {
  /// Creates a policy from additive censor rule lists.
  const CensorPolicy({
    this.headerKeys = const <String>[],
    this.jsonBodyKeys = const <String>[],
    this.queryKeys = const <String>[],
    this.formBodyKeys = const <String>[],
    this.urlPathPatterns = const <UrlPathPattern>[],
  });

  /// Header names to censor.
  final List<String> headerKeys;

  /// JSON keys and JSON-string assignment names to censor.
  final List<String> jsonBodyKeys;

  /// Query parameter names to censor.
  final List<String> queryKeys;

  /// Form field names to censor.
  final List<String> formBodyKeys;

  /// Full URL path patterns that replace placeholder segments.
  final List<UrlPathPattern> urlPathPatterns;
}

/// Declares one full URL path pattern for [Censors].
class UrlPathPattern {
  /// Creates a pattern with literal segments and `{name}` placeholders.
  const UrlPathPattern(this.pattern);

  /// The absolute path pattern to match.
  final String pattern;
}
