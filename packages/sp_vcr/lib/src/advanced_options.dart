// Adapted from dartvcr (GPL-3.0); see NOTICE.

import 'package:sp_vcr/src/censors.dart';
import 'package:sp_vcr/src/expiration_actions.dart';
import 'package:sp_vcr/src/match_rules.dart';
import 'package:sp_vcr/src/replay_strategy.dart';
import 'package:sp_vcr/src/time_frame.dart';

/// A collection of configuration options that can be used when recording and replaying requests.
class AdvancedOptions {
  /// Creates a new [AdvancedOptions].
  ///
  /// ```dart
  /// final options = AdvancedOptions(
  ///  censors: Censors.defaultCensors,
  ///  matchRules: MatchRules.defaultMatchRules,
  ///  manualDelay: 0,
  ///  simulateDelay: false,
  ///  validTimeFrame: TimeFrame.forever,
  ///  whenExpired: ExpirationAction.warn,
  /// );
  AdvancedOptions({
    final Censors? censors,
    final MatchRules? matchRules,
    final int? manualDelay,
    final bool? simulateDelay,
    final TimeFrame? validTimeFrame,
    final ExpirationAction? whenExpired,
    this.replayStrategy = ReplayStrategy.latest,
  }) : censors = censors ?? Censors.defaultCensors,
       matchRules = matchRules ?? MatchRules.defaultMatchRules,
       manualDelay = manualDelay ?? 0,
       simulateDelay = simulateDelay ?? false,
       validTimeFrame = validTimeFrame ?? TimeFrame.forever,
       whenExpired = whenExpired ?? ExpirationAction.warn;

  /// A collection of censor rules that will be applied to the request and response bodies.
  final Censors censors;

  /// The rules that will be used to match requests to recorded requests.
  final MatchRules matchRules;

  /// How to select a response when several recordings match a request.
  ///
  /// Sequential replay consumes each match once, then throws on exhaustion.
  /// It never falls back to a live request after exhaustion, including in auto.
  final ReplayStrategy replayStrategy;

  /// The number of milliseconds to delay before returning a response.
  final int manualDelay;

  /// If true, a replayed request will be delayed by the same amount of time it took to make the original live request.
  final bool simulateDelay;

  /// The time frame during which a request can be replayed.
  ///
  /// If the request is replayed outside of this time frame, the [whenExpired] action will be taken.
  final TimeFrame validTimeFrame;

  /// The action to take when a request is replayed outside of the [validTimeFrame].
  final ExpirationAction whenExpired;
}
