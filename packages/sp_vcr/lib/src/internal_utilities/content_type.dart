// Adapted from dartvcr (GPL-3.0); see NOTICE.

/// The various content types available.
enum ContentType {
  /// JSON content type.
  json,

  /// XML content type.
  xml,

  /// Text content type.
  text,

  /// HTML content type.
  html,

  /// URL-encoded form content type.
  form,
}

/// Determines the content type from the given [content].
///
/// Returns the [ContentType] if the content type can be determined.
/// Returns null if the content type cannot be determined.
///
/// ```dart
/// determineContentType("{\"key\": \"value\"}"); // ContentType.json
/// determineContentType("<xml></xml>"); // ContentType.xml
/// determineContentType("<!DOCTYPE html><html></html>"); // ContentType.html
/// determineContentType("text"); // ContentType.text
/// determineContentType(""); // null
/// ```
ContentType? determineContentType(final String content) {
  if (content.isEmpty) {
    return null;
  }

  if (isJson(content)) {
    return ContentType.json;
  } else if (isXml(content)) {
    return ContentType.xml;
  } else if (isHtml(content)) {
    return ContentType.html;
  } else {
    return ContentType.text;
  }
}

/// Converts a declared content type to a [ContentType].
///
/// Parameters are ignored. This function returns null for absent, empty, and
/// unsupported declarations so callers can inspect the body.
ContentType? fromString(final String? contentType) {
  if (contentType == null) {
    return null;
  }

  final String normalizedContentType = contentType
      .split(';')
      .first
      .trim()
      .toLowerCase();

  switch (normalizedContentType) {
    case 'json':
    case 'application/json':
      return ContentType.json;
    case 'xml':
    case 'application/xml':
    case 'text/xml':
      return ContentType.xml;
    case 'text':
    case 'text/plain':
      return ContentType.text;
    case 'html':
    case 'text/html':
      return ContentType.html;
    case 'form':
    case 'application/x-www-form-urlencoded':
      return ContentType.form;
    default:
      return null;
  }
}

/// Checks if the given [content] is JSON.
///
/// Returns true if the content is JSON, false otherwise.
///
/// ```dart
/// isJson("{\"key\": \"value\"}"); // true
/// isJson("text"); // false
/// ```
bool isJson(final String content) =>
    content.startsWith('{') || content.startsWith('[');

/// Checks if the given [content] is XML.
///
/// Returns true if the content is XML, false otherwise.
///
/// ```dart
/// isXml("<xml></xml>"); // true
/// isXml("text"); // false
/// ```
bool isXml(final String content) =>
    content.startsWith('<') && content.endsWith('>');

/// Checks if the given [content] is HTML.
///
/// Returns true if the content is HTML, false otherwise.
///
/// ```dart
/// isHtml("<!DOCTYPE html><html></html>"); // true
/// isHtml("text"); // false
/// ```
bool isHtml(final String content) =>
    content.startsWith('<!DOCTYPE html>') && content.endsWith('</html>');
