# sp_vcr
> _Synced with repository at revision `41917521da7089221eac637e9bc0791dfd47a2e5`._

sp_vcr records HTTP interactions to JSON files on disk and replays them, so that tests never reach the network.

The package is a SelfPrivacy fork of [dartvcr](https://codeberg.org/nwithan8/dartvcr), which ports [EasyVCR](https://github.com/EasyPost/easyvcr-csharp) to Dart. The SelfPrivacy app reaches the network through two HTTP clients. Dio carries the cloud provider REST APIs, and `package:http` carries GraphQL to the user's own server. Upstream covers `package:http` alone, so this fork adds a Dio adapter and keeps the original client.

## Status

The fork supports Dio and `package:http`.

| Part | State |
|---|---|
| `SpVcrClient`, for `package:http` | Ported from upstream commit `f76a01a9` |
| `SpVcrAdapter`, for Dio | Implemented |
| Cassette format version 1 | Implemented. |
| Sequential replay for polling | Implemented, opt-in. |
| URL path censoring and form body censoring | Implemented. |

## Install

Only tests read cassettes, so add the package as a dev dependency.

```yaml
dev_dependencies:
  sp_vcr:
    git:
      url: https://git.selfprivacy.org/SelfPrivacy/sp_vcr.git
      ref: 0.2.0
```

## Record and replay over package:http

```dart
import 'package:sp_vcr/sp_vcr.dart';

final cassette = Cassette('test/cassettes', 'list_servers');
final client = SpVcrClient(cassette, Mode.auto);

final response = await client.get(Uri.parse('https://api.example.com/servers'));
```

The first run makes the request and writes `test/cassettes/list_servers.json`. Every later run reads that file. To record again, delete it.

`SpVcrClient` extends `http.BaseClient`, so it fits anywhere a `Client` fits, including the `HttpLink` of `graphql_flutter`.

Pass an existing client as `delegate` to keep its TLS configuration. `SpVcrClient` does not close an injected client.

```dart
import 'package:http/http.dart' as http;

final liveClient = http.Client();
final client = SpVcrClient(cassette, Mode.auto, delegate: liveClient);

final vcr = VCR()..insert(cassette)..recordIfNeeded();
final configuredClient = vcr.clientFor(liveClient);
```

## Record and replay over Dio

Use `VCR.attach` to preserve a Dio instance's configured HTTP adapter.

```dart
import 'package:dio/dio.dart';
import 'package:sp_vcr/sp_vcr.dart';

final cassette = Cassette('test/cassettes', 'list_servers');
final vcr = VCR()..insert(cassette)..recordIfNeeded();
final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
vcr.attach(dio);

final response = await dio.get('/servers');
```

## Modes

| Mode | Behavior |
|---|---|
| `Mode.auto` | Replays a matching interaction, or records one when nothing matches |
| `Mode.record` | Makes the request and appends the interaction to the cassette |
| `Mode.replay` | Serves the matching interaction. Throws `VCRException` when nothing matches |
| `Mode.bypass` | Makes the request and leaves the cassette alone |

## Sequential replay

The default `ReplayStrategy.latest` reuses the last matching response. For polling, enable `ReplayStrategy.sequential` to replay `running → running → success` in recording order.

```dart
final vcr = VCR(
  advancedOptions: AdvancedOptions(
    replayStrategy: ReplayStrategy.sequential,
    matchRules: MatchRules.defaultStrictMatchRules,
  ),
)
  ..insert(Cassette('test/cassettes', 'create_server'))
  ..replay();
```

Each call consumes the earliest unused interaction that satisfies `matchRules`. Independent requests can arrive in a different order from the recording. The default ignores bodies. Use body-aware rules, as above, to separate POST requests with different payloads.

| Mode | With `ReplayStrategy.sequential` |
|---|---|
| `replay` | Consumes matching responses in order. A missing or exhausted match throws `VCRException` without a live request. |
| `auto` | Records a request only if no interaction matches. Exhausted matches throw without a live request. A newly recorded response counts as consumed. |
| `record` | Appends every live response without consuming replay entries. Use this mode to record an entire polling sequence. |
| `bypass` | Sends live requests without reading or changing the cassette. |

One VCR shares consumption across `client`, `clientFor`, `adapter`, and `attach`, including mixed Dio/http use. Closing or replacing a client does not rewind. Mode changes do not rewind either. Directly constructed transports and separate VCR objects have independent consumption state.

To replay from the start, insert the cassette again or create a new VCR. Ejecting or erasing a cassette also resets the state for newly created clients. Existing clients keep their original state and settings. Do not edit or erase a cassette while those clients are in use.

Parallel replay requests reserve different recorded responses before any replay delay. Cancellation after reservation consumes the response. It does not return that response to the queue.

Expiration checks run before reservation. An expiration exception leaves the selected entry unused. In `auto`, explicit `recordAgain` consumes the expired entry and its live replacement. If that live request fails, the error propagates and the expired entry stays consumed. Expiration does not permit a live fallback after exhaustion.

## Censoring

You commit a cassette to the repository that owns the tests, so a recorded credential is a leaked credential.

`Censors.defaultCredentialCensors` replaces 2 header values and 15 query parameter values. `lib/src/defaults.dart` names all of them. It does not read bodies. To censor a JSON body key, call `censorBodyElementsByKeys`.

```dart
final censors = Censors.defaultCredentialCensors
    .censorBodyElementsByKeys(['ssh_authorized_key']);

final client = SpVcrClient(
  cassette,
  Mode.record,
  advancedOptions: AdvancedOptions(censors: censors),
);
```

## Other options

`AdvancedOptions` carries the rest of the behavior.

| Field | Default | Effect |
|---|---|---|
| `censors` | Censors nothing | See above |
| `matchRules` | Method and full URL, query order ignored | Chooses the recorded interaction that answers a request |
| `replayStrategy` | `ReplayStrategy.latest` | Reuses the last match, or consumes matches in order with `sequential` |
| `simulateDelay` | `false` | Replays with the duration measured at record time |
| `manualDelay` | `0` | Replays after a fixed delay in milliseconds |
| `validTimeFrame` | `TimeFrame.forever` | Treats an interaction older than this as expired |
| `whenExpired` | `ExpirationAction.warn` | Warns, throws, or records again when an interaction expired |

## Limits

- A cassette goes through `dart:io`. It works on the Dart VM and not in a browser.
- sp_vcr cannot censor a multipart body, because it sees the encoded boundary bytes. Censor the headers instead.
- Repeated response headers are joined with `, ` in a cassette and replayed as one value. This is lossy for headers such as `Set-Cookie`.
- sp_vcr does not record WebSocket traffic, server-sent events or gRPC calls.
- Two clients must not write one cassette at the same time. `lock()` and `unlock()` are advisory.

## Development checks

`flake.nix` defines the checks for both local runs and Forgejo CI. It pins Dart 3.9.2 and development dependencies from `pubspec.lock`. Nix fetches dependency archives by their hashes, then runs the checks in its sandbox without network access or the user's Pub cache.

```bash
nix flake check --print-build-logs
```

To run one check on Linux x86-64:

```bash
nix build .#checks.x86_64-linux.format --no-link --print-build-logs
nix build .#checks.x86_64-linux.analyze --no-link --print-build-logs
nix build .#checks.x86_64-linux.test --no-link --print-build-logs
```

For interactive development, enter `nix develop` and run `dart pub get --enforce-lockfile`. The shell uses the same SDK. Commit `pubspec.lock` when development dependencies change. It does not constrain applications that depend on sp_vcr.

The flake declares Linux and macOS environments for x86-64 and ARM64. Each run checks its current system. Forgejo uses the Linux `x64` runner.

New flake and source files must be tracked by Git. To check untracked work without staging it, use `nix flake check --print-build-logs path:.`.

## License

GPL-3.0, inherited from dartvcr. `LICENSE` holds the full text and `NOTICE` holds the attribution.
