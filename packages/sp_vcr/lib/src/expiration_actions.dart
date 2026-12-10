// Adapted from dartvcr (GPL-3.0); see NOTICE.

import 'package:sp_vcr/src/mode.dart';
import 'package:sp_vcr/src/vcr_exception.dart';

/// The various actions that can be taken when an interaction expires.
enum ExpirationAction {
  /// warn: The VCR will log a warning to the console.
  warn,

  /// throwException: The VCR will throw an exception.
  throwException,

  /// recordAgain: The VCR will silently re-record the interaction.
  recordAgain,
}

/// An extension on [ExpirationAction] that provides additional functionality.
extension ExpirationActionExtension on ExpirationAction {
  /// Check if the given [action] and [mode] are compatible.
  void checkCompatibleSettings(final ExpirationAction action, final Mode mode) {
    if (action == ExpirationAction.recordAgain && mode == Mode.replay) {
      throw VCRException(
        'Cannot use the recordAgain expiration action in combination with replay mode.',
      );
    }
  }
}
