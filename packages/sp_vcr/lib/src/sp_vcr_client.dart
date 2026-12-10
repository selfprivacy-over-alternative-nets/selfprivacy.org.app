// Adapted from dartvcr (GPL-3.0); see NOTICE.

import 'package:http/http.dart' as http;
import 'package:sp_vcr/src/advanced_options.dart';
import 'package:sp_vcr/src/cassette.dart';
import 'package:sp_vcr/src/defaults.dart';
import 'package:sp_vcr/src/internal_utilities/replay_state.dart';
import 'package:sp_vcr/src/internal_utilities/vcr_dispatcher.dart';
import 'package:sp_vcr/src/mode.dart';
import 'package:sp_vcr/src/request_elements/http_interaction.dart';
import 'package:sp_vcr/src/request_elements/request.dart';
import 'package:sp_vcr/src/request_elements/response.dart';

/// A [http.BaseClient] that records and replays HTTP interactions.
class SpVcrClient extends http.BaseClient {
  /// Creates a client for the given cassette and mode.
  ///
  /// If [delegate] is null, this client creates and closes an [http.Client].
  /// An injected [delegate] remains open when this client closes.
  ///
  /// ```dart
  /// final client = SpVcrClient(
  ///  cassette,
  ///  Mode.auto,
  ///  advancedOptions: AdvancedOptions(
  ///   censors: Censors.defaultCensors,
  ///   matchRules: MatchRules.defaultMatchRules,
  ///   manualDelay: 0,
  ///   simulateDelay: false,
  ///   validTimeFrame: TimeFrame.forever,
  ///   whenExpired: ExpirationAction.warn,
  ///  ),
  /// );
  SpVcrClient(
    this._cassette,
    this._mode, {
    final AdvancedOptions? advancedOptions,
    final http.Client? delegate,
    final ReplayState? replayState,
  }) : _client = delegate ?? http.Client(),
       _ownsClient = delegate == null,
       _advancedOptions = advancedOptions ?? AdvancedOptions() {
    _dispatcher = VcrDispatcher(
      _cassette,
      _mode,
      _advancedOptions,
      replayState: replayState,
    );
  }

  /// The internal [http.Client] that will be used to make requests.
  final http.Client _client;

  final bool _ownsClient;

  /// The [Cassette] the client will use during requests.
  final Cassette _cassette;

  /// The [Mode] the client will use during requests.
  final Mode _mode;

  /// The [AdvancedOptions] the client will use during requests.
  final AdvancedOptions _advancedOptions;

  late final VcrDispatcher _dispatcher;

  /// Simulates an HTTP request and response.
  ///
  /// Makes a real request and records the response if the [Mode] is [Mode.record].
  /// Drops the request and returns a recorded response if the [Mode] is [Mode.replay].
  /// Makes a real request and returns the real response if the [Mode] is [Mode.bypass].
  /// Either makes a real request and records the response, or drops the request and returns a recorded response if the [Mode] is [Mode.auto].
  @override
  Future<http.StreamedResponse> send(final http.BaseRequest request) =>
      _dispatcher.dispatch<http.StreamedResponse>(
        request: () async =>
            Request.fromHttpRequest(request, _advancedOptions.censors),
        requestDescription: '${request.method} ${request.url}',
        record: () => _recordRequestAndResponse(request),
        bypass: () => _client.send(request),
        replay: (final HttpInteraction interaction) =>
            interaction.toStreamedResponse(_advancedOptions.censors),
      );

  @override
  void close() {
    if (_ownsClient) {
      _client.close();
    }
  }

  /// Makes a real request and records the response.
  Future<http.StreamedResponse> _recordRequestAndResponse(
    final http.BaseRequest request,
  ) async {
    final Stopwatch stopwatch = Stopwatch()..start();
    final http.StreamedResponse streamedResponse = await _client.send(request);
    stopwatch.stop();
    final http.Response response = await Response.fromStream(
      streamedResponse,
      _advancedOptions.censors,
    );
    final HttpInteraction interaction =
        HttpInteraction.fromHttpResponse(response, _advancedOptions.censors)
          ..duration = stopwatch.elapsedMilliseconds
          ..response.headers.addAll(replayHeaders);
    _cassette.update(interaction);
    _dispatcher.didRecord();

    // need to rebuild a new streamedResponse since this one has already been read
    return Response.toStream(response, _advancedOptions.censors);
  }
}
