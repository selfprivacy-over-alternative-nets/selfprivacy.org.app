import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class AppLifecycle with WidgetsBindingObserver {
  AppLifecycle({final WidgetsBinding? binding})
    : _binding = binding ?? WidgetsBinding.instance {
    _isForeground = _isVisible(_binding.lifecycleState);
    _binding.addObserver(this);
  }

  final WidgetsBinding _binding;
  final _changes = StreamController<bool>.broadcast(sync: true);
  late bool _isForeground;
  bool _disposed = false;

  bool get isForeground => _isForeground;

  Stream<bool> get foregroundChanges => _changes.stream;

  static bool _isVisible(final AppLifecycleState? state) =>
      state == AppLifecycleState.resumed ||
      state == AppLifecycleState.inactive ||
      (state == null && _unknownMeansVisible);

  /// This fork: Flutter's Linux embedder reports a lifecycle state only when
  /// the window's state CHANGES, and the Linux runner shows its window before
  /// the Flutter view (which watches that state) exists. A window that is
  /// already mapped and focused by then never reports a state, so it stays
  /// null and the app sent nothing until the user happened to minimize or
  /// switch windows. On Linux an unreported state is a visible window; a real
  /// report (hidden when minimized) still pauses the app.
  static bool get _unknownMeansVisible =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.linux;

  @override
  void didChangeAppLifecycleState(final AppLifecycleState state) {
    if (_disposed) {
      return;
    }
    final foreground = _isVisible(state);
    if (foreground != _isForeground) {
      _isForeground = foreground;
      _changes.add(foreground);
    }
  }

  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _binding.removeObserver(this);
    unawaited(_changes.close());
  }
}
