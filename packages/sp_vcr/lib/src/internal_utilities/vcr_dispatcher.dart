// Adapted from dartvcr (GPL-3.0); see NOTICE.

import 'dart:async';

import 'package:sp_vcr/src/advanced_options.dart';
import 'package:sp_vcr/src/cassette.dart';
import 'package:sp_vcr/src/expiration_actions.dart';
import 'package:sp_vcr/src/internal_utilities/replay_state.dart';
import 'package:sp_vcr/src/mode.dart';
import 'package:sp_vcr/src/replay_strategy.dart';
import 'package:sp_vcr/src/request_elements/http_interaction.dart';
import 'package:sp_vcr/src/request_elements/request.dart';
import 'package:sp_vcr/src/vcr_exception.dart';

typedef VcrRequestFactory = Future<Request> Function();
typedef VcrLiveRequest<T> = Future<T> Function();
typedef VcrReplay<T> = T Function(HttpInteraction interaction);
typedef VcrDelay = Future<void> Function(Duration duration);

class VcrDispatcher {
  VcrDispatcher(
    this._cassette,
    this._mode,
    this._advancedOptions, {
    final ReplayState? replayState,
  }) : _replayState = replayState ?? ReplayState();

  final Cassette _cassette;
  final Mode _mode;
  final AdvancedOptions _advancedOptions;
  final ReplayState _replayState;

  bool get _sequential =>
      _advancedOptions.replayStrategy == ReplayStrategy.sequential;

  void didRecord() {
    if (_sequential && _mode == Mode.auto) {
      _reserve(_cassette.numberOfInteractions - 1);
    }
  }

  Future<T> dispatch<T>({
    required final VcrRequestFactory request,
    required final String requestDescription,
    required final VcrLiveRequest<T> record,
    required final VcrLiveRequest<T> bypass,
    required final VcrReplay<T> replay,
    final VcrDelay? delay,
  }) async {
    switch (_mode) {
      case Mode.record:
        return record();
      case Mode.replay:
        final (int, HttpInteraction)? match = _findMatchingInteraction(
          await request(),
        );
        if (match == null) {
          throw VCRException(
            _sequential
                ? 'No matching recorded interaction.'
                : 'No matching interaction found for request $requestDescription',
          );
        }
        final (int index, HttpInteraction interaction) = match;
        _handleReplayExpiration(interaction);
        _reserve(index);
        await _simulateDelay(interaction, delay);
        return replay(interaction);
      case Mode.auto:
        final (int, HttpInteraction)? match = _findMatchingInteraction(
          await request(),
        );
        if (match == null) {
          return record();
        }
        final (int index, HttpInteraction interaction) = match;
        final bool recordAgain = _shouldRecordAgain(interaction);
        _reserve(index);
        if (recordAgain) {
          return record();
        }
        await _simulateDelay(interaction, delay);
        return replay(interaction);
      case Mode.bypass:
        return bypass();
    }
  }

  (int, HttpInteraction)? _findMatchingInteraction(final Request request) {
    final List<HttpInteraction> interactions = _cassette.read();
    bool hasMatch = false;
    for (int offset = 0; offset < interactions.length; offset++) {
      final int index = _sequential ? offset : interactions.length - offset - 1;
      final HttpInteraction interaction = interactions[index];
      if (_advancedOptions.matchRules.requestsMatch(
        request,
        interaction.request,
      )) {
        hasMatch = true;
        if (!_sequential || !_replayState.consumed.contains(index)) {
          return (index, interaction);
        }
      }
    }
    if (_sequential && hasMatch) {
      throw VCRException(
        'All matching recorded interactions have been consumed.',
      );
    }
    return null;
  }

  void _reserve(final int index) {
    if (_sequential) {
      _replayState.consumed.add(index);
    }
  }

  void _handleReplayExpiration(final HttpInteraction interaction) {
    if (!_advancedOptions.validTimeFrame.hasLapsed(interaction.recordedAt)) {
      return;
    }
    switch (_advancedOptions.whenExpired) {
      case ExpirationAction.warn:
        Zone.current.print('WARNING: Matching interaction has expired');
      case ExpirationAction.throwException:
        throw VCRException('Matching interaction has expired');
      case ExpirationAction.recordAgain:
        throw VCRException(
          'Cannot re-record an expired interaction in Replay mode.',
        );
    }
  }

  bool _shouldRecordAgain(final HttpInteraction interaction) {
    if (!_advancedOptions.validTimeFrame.hasLapsed(interaction.recordedAt)) {
      return false;
    }
    switch (_advancedOptions.whenExpired) {
      case ExpirationAction.warn:
        Zone.current.print('WARNING: Matching interaction has expired');
        return false;
      case ExpirationAction.throwException:
        throw VCRException('Matching interaction has expired');
      case ExpirationAction.recordAgain:
        return true;
    }
  }

  Future<void> _simulateDelay(
    final HttpInteraction interaction,
    final VcrDelay? delay,
  ) {
    final Duration duration = Duration(
      milliseconds: _advancedOptions.simulateDelay
          ? interaction.duration
          : _advancedOptions.manualDelay,
    );
    return delay?.call(duration) ?? Future<void>.delayed(duration);
  }
}
