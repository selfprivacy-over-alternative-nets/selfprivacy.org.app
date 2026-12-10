// This fork: on Linux a window that never reported a lifecycle state is a visible one (see AppLifecycle).
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:selfprivacy/logic/connection/lifecycle/app_lifecycle.dart';

class _Binding extends Mock implements WidgetsBinding {}

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  AppLifecycle unreported() {
    final binding = _Binding();
    final lifecycle = AppLifecycle(binding: binding);
    when(() => binding.removeObserver(lifecycle)).thenReturn(true);
    addTearDown(lifecycle.dispose);
    return lifecycle;
  }

  test('on Linux an unreported state counts as visible', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    expect(unreported().isForeground, isTrue);
  });

  for (final platform in TargetPlatform.values.where(
    (final p) => p != TargetPlatform.linux,
  )) {
    test('on $platform an unreported state still counts as background', () {
      debugDefaultTargetPlatformOverride = platform;
      expect(unreported().isForeground, isFalse);
    });
  }

  test('on Linux a real report still pauses and resumes', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    final lifecycle = unreported();
    final changes = <bool>[];
    final subscription = lifecycle.foregroundChanges.listen(changes.add);
    addTearDown(subscription.cancel);
    lifecycle.didChangeAppLifecycleState(AppLifecycleState.inactive);
    expect(changes, isEmpty);
    lifecycle.didChangeAppLifecycleState(AppLifecycleState.hidden);
    expect(lifecycle.isForeground, isFalse);
    lifecycle.didChangeAppLifecycleState(AppLifecycleState.resumed);
    expect(changes, [false, true]);
  });
}
