// Adapted from dartvcr (GPL-3.0); see NOTICE.

/// An exception throw when an error occurs in the VCR.
class VCRException implements Exception {
  /// Creates a new [VCRException] with the given [message].
  VCRException(this.message);

  /// The message of the exception.
  final String message;

  /// Return a string representation of this exception.
  @override
  String toString() => message;
}
