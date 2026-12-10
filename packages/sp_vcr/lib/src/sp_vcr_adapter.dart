// Adapted from dartvcr (GPL-3.0); see NOTICE.

import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:sp_vcr/src/advanced_options.dart';
import 'package:sp_vcr/src/cassette.dart';
import 'package:sp_vcr/src/defaults.dart';
import 'package:sp_vcr/src/internal_utilities/replay_state.dart';
import 'package:sp_vcr/src/internal_utilities/vcr_dispatcher.dart';
import 'package:sp_vcr/src/mode.dart';
import 'package:sp_vcr/src/request_elements/http_interaction.dart';
import 'package:sp_vcr/src/request_elements/request.dart';

/// A Dio adapter that records and replays HTTP interactions.
class SpVcrAdapter implements HttpClientAdapter {
  /// Creates an adapter with a cassette, mode, and optional live [delegate].
  SpVcrAdapter(
    this._cassette,
    this._mode, {
    final AdvancedOptions? advancedOptions,
    final HttpClientAdapter? delegate,
    final ReplayState? replayState,
  }) : _advancedOptions = advancedOptions ?? AdvancedOptions(),
       _delegate = delegate ?? HttpClientAdapter() {
    _dispatcher = VcrDispatcher(
      _cassette,
      _mode,
      _advancedOptions,
      replayState: replayState,
    );
  }

  final Cassette _cassette;
  final Mode _mode;
  final AdvancedOptions _advancedOptions;
  final HttpClientAdapter _delegate;

  late final VcrDispatcher _dispatcher;

  @override
  Future<ResponseBody> fetch(
    final RequestOptions options,
    final Stream<Uint8List>? requestStream,
    final Future<void>? cancelFuture,
  ) {
    if (options.cancelToken?.isCancelled ?? false) {
      return Future<ResponseBody>.error(_cancellationException(options));
    }
    Uint8List? requestBytes;
    bool requestWasRead = false;

    Future<void> readRequest() async {
      if (!requestWasRead) {
        requestBytes = await _readRequest(requestStream, options, cancelFuture);
        requestWasRead = true;
      }
    }

    return _dispatcher.dispatch<ResponseBody>(
      request: () async {
        await readRequest();
        return Request.fromRequestOptions(
          options,
          requestBytes,
          _advancedOptions.censors,
        );
      },
      requestDescription: '${options.method} ${options.uri}',
      record: () async {
        await readRequest();
        return _record(options, requestBytes, cancelFuture);
      },
      bypass: () => _delegate.fetch(options, requestStream, cancelFuture),
      replay: _responseFromInteraction,
      delay: (final Duration duration) => _awaitWithCancellation(
        Future<void>.delayed(duration),
        options,
        cancelFuture,
      ),
    );
  }

  @override
  void close({final bool force = false}) {
    _delegate.close(force: force);
  }

  Future<Uint8List?> _readRequest(
    final Stream<Uint8List>? requestStream,
    final RequestOptions options,
    final Future<void>? cancelFuture,
  ) => requestStream == null
      ? Future<Uint8List?>.value()
      : _readBytes(requestStream, options, cancelFuture);

  Future<ResponseBody> _record(
    final RequestOptions options,
    final Uint8List? requestBytes,
    final Future<void>? cancelFuture,
  ) async {
    final Stopwatch stopwatch = Stopwatch()..start();
    final ResponseBody liveResponse = await _awaitWithCancellation(
      _delegate.fetch(
        options,
        requestBytes == null ? null : Stream<Uint8List>.value(requestBytes),
        cancelFuture,
      ),
      options,
      cancelFuture,
    );
    final Uint8List responseBytes = await _readBytes(
      liveResponse.stream,
      options,
      cancelFuture,
    );
    stopwatch.stop();

    final HttpInteraction interaction =
        HttpInteraction.fromInteraction(
            requestOptions: options,
            requestBodyBytes: requestBytes,
            response: liveResponse,
            responseBodyBytes: responseBytes,
            censors: _advancedOptions.censors,
          )
          ..duration = stopwatch.elapsedMilliseconds
          ..response.headers.addAll(replayHeaders);
    _cassette.update(interaction);
    _dispatcher.didRecord();

    liveResponse.stream = Stream<Uint8List>.value(responseBytes);
    return liveResponse;
  }

  ResponseBody _responseFromInteraction(final HttpInteraction interaction) {
    final ResponseBody response = interaction.toResponseBody(
      _advancedOptions.censors,
    );
    response.headers.addAll(<String, List<String>>{
      for (final MapEntry<String, String> header in replayHeaders.entries)
        header.key: <String>[header.value],
    });
    return response;
  }

  Future<T> _awaitWithCancellation<T>(
    final Future<T> future,
    final RequestOptions options,
    final Future<void>? cancelFuture,
  ) {
    if (options.cancelToken?.isCancelled ?? false) {
      return Future<T>.error(_cancellationException(options));
    }
    if (cancelFuture == null) {
      return future;
    }
    return Future.any(<Future<T>>[
      future,
      cancelFuture.then<T>((_) => throw _cancellationException(options)),
    ]);
  }

  DioException _cancellationException(final RequestOptions options) =>
      options.cancelToken?.cancelError ??
      DioException.requestCancelled(
        requestOptions: options,
        reason: 'The request was cancelled.',
      );

  Future<Uint8List> _readBytes(
    final Stream<Uint8List> stream,
    final RequestOptions options,
    final Future<void>? cancelFuture,
  ) {
    if (options.cancelToken?.isCancelled ?? false) {
      return Future<Uint8List>.error(_cancellationException(options));
    }

    final BytesBuilder bytes = BytesBuilder(copy: false);
    final Completer<Uint8List> completer = Completer<Uint8List>();
    late final StreamSubscription<Uint8List> subscription;
    subscription = stream.listen(
      bytes.add,
      onError: (final Object error, final StackTrace stackTrace) {
        if (!completer.isCompleted) {
          completer.completeError(error, stackTrace);
        }
      },
      onDone: () {
        if (!completer.isCompleted) {
          completer.complete(bytes.takeBytes());
        }
      },
      cancelOnError: true,
    );
    if (cancelFuture != null) {
      unawaited(
        cancelFuture.then<void>((_) async {
          if (completer.isCompleted) {
            return;
          }
          completer.completeError(_cancellationException(options));
          await subscription.cancel();
        }),
      );
    }
    return completer.future;
  }
}
