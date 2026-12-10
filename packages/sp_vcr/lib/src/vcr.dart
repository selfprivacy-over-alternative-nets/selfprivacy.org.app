// Adapted from dartvcr (GPL-3.0); see NOTICE.

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:sp_vcr/src/advanced_options.dart';
import 'package:sp_vcr/src/cassette.dart';
import 'package:sp_vcr/src/internal_utilities/replay_state.dart';
import 'package:sp_vcr/src/mode.dart';
import 'package:sp_vcr/src/sp_vcr_adapter.dart';
import 'package:sp_vcr/src/sp_vcr_client.dart';

/// A [VCR] can store consistent settings and control a cassette.
class VCR {
  /// Creates a new [VCR] with the given [AdvancedOptions]. The [mode] defaults to [Mode.bypass].
  ///
  /// ```dart
  /// final vcr = VCR(AdvancedOptions());
  /// ```
  VCR({this.advancedOptions}) : mode = Mode.bypass;

  /// The cassette that is currently being used.
  Cassette? _currentCassette;
  ReplayState _replayState = ReplayState();

  /// The mode that the VCR is currently in.
  Mode mode;

  /// The [AdvancedOptions] the VCR is currently using during requests.
  ///
  /// These options will be passed to the [SpVcrClient] when making requests.
  AdvancedOptions? advancedOptions;

  /// Get the name of the current [Cassette], or null if there is no cassette.
  String? get cassetteName => _currentCassette?.name;

  /// Get a configured [SpVcrClient] with the current [AdvancedOptions], [Mode] and [Cassette].
  SpVcrClient get client => _currentCassette == null
      ? throw Exception('No cassette is loaded')
      : SpVcrClient(
          _currentCassette!,
          mode,
          advancedOptions: advancedOptions ?? AdvancedOptions(),
          replayState: _replayState,
        );

  /// Gets a configured client that sends live requests through [delegate].
  ///
  /// Closing the returned client does not close [delegate].
  SpVcrClient clientFor(final http.Client delegate) => _currentCassette == null
      ? throw Exception('No cassette is loaded')
      : SpVcrClient(
          _currentCassette!,
          mode,
          advancedOptions: advancedOptions ?? AdvancedOptions(),
          delegate: delegate,
          replayState: _replayState,
        );

  /// Gets a configured Dio adapter for the current cassette.
  SpVcrAdapter get adapter => _currentCassette == null
      ? throw Exception('No cassette is loaded')
      : SpVcrAdapter(
          _currentCassette!,
          mode,
          advancedOptions: advancedOptions ?? AdvancedOptions(),
          replayState: _replayState,
        );

  /// Installs a configured adapter that wraps Dio's current live adapter.
  void attach(final Dio dio) {
    if (dio.httpClientAdapter is SpVcrAdapter) {
      throw StateError('A SpVcrAdapter is already attached to this Dio.');
    }
    if (_currentCassette == null) {
      throw Exception('No cassette is loaded');
    }
    dio.httpClientAdapter = SpVcrAdapter(
      _currentCassette!,
      mode,
      advancedOptions: advancedOptions ?? AdvancedOptions(),
      delegate: dio.httpClientAdapter,
      replayState: _replayState,
    );
  }

  /// Unload the current [Cassette].
  ///
  /// ```dart
  /// final vcr = VCR();
  /// vcr.insert(Cassette());
  /// vcr.eject();
  /// ```
  void eject() {
    _currentCassette = null;
    _replayState = ReplayState();
  }

  /// Load a [Cassette].
  ///
  /// ```dart
  /// final vcr = VCR();
  /// vcr.insert(Cassette());
  /// ```
  void insert(final Cassette cassette) {
    _currentCassette = cassette;
    _replayState = ReplayState();
  }

  /// Delete all recorded interactions from the current [Cassette].
  ///
  /// ```dart
  /// final vcr = VCR();
  /// vcr.insert(Cassette());
  /// vcr.erase();
  /// ```
  void erase() {
    _currentCassette?.erase();
    _replayState = ReplayState();
  }

  /// Set the [Mode] of the VCR to [Mode.bypass].
  ///
  /// ```dart
  /// final vcr = VCR();
  /// vcr.pause();
  /// ```
  void pause() {
    mode = Mode.bypass;
  }

  /// Set the [Mode] of the VCR to [Mode.record].
  ///
  /// ```dart
  /// final vcr = VCR();
  /// vcr.record();
  /// ```
  void record() {
    mode = Mode.record;
  }

  /// Set the [Mode] of the VCR to [Mode.replay].
  ///
  /// ```dart
  /// final vcr = VCR();
  /// vcr.replay();
  /// ```
  void replay() {
    mode = Mode.replay;
  }

  /// Set the [Mode] of the VCR to [Mode.auto].
  ///
  /// ```dart
  /// final vcr = VCR();
  /// vcr.recordIfNeeded();
  /// ```
  void recordIfNeeded() {
    mode = Mode.auto;
  }
}
