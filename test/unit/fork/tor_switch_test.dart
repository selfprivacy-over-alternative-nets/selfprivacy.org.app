// This fork: Server ▸ Settings ▸ "Onion service (Tor)" — the switch queues a change the way the SSH switch does
// (lib/logic/connection/repositories/tor_repository.dart), the job list sends it, and the app learns the result.
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:selfprivacy/logic/api_maps/graphql_maps/server_api/server_api.dart';
import 'package:selfprivacy/logic/api_maps/graphql_maps/server_api/server_mutation_result.dart';
import 'package:selfprivacy/logic/bloc/server_settings/server_settings_bloc.dart';
import 'package:selfprivacy/logic/connection/server_connection.dart';
import 'package:selfprivacy/logic/models/job_draft.dart';
import 'package:selfprivacy/logic/models/tor_settings.dart';

import '../../helpers/connection_fixture.dart';
import '../../helpers/fixtures/system_settings_fixtures.dart';
import '../../helpers/widget_harness.dart';

class _Api extends Mock implements ServerApi {}

void main() {
  setUpAll(setUpWidgetTestHarness);

  final String onion = '${'a' * 52}abcd.onion';
  late _Api api;
  late ServerConnection connection;

  setUp(() {
    api = _Api();
    connection = ServerConnection(
      api: api,
      serverId: 'server',
      isAttached: () => true,
    )..cache.setVersion(Version(3, 9, 0));
  });
  tearDown(() => connection.dispose());

  test(
    'a server whose API has no Tor shows no switch and takes no change',
    () async {
      connection.cache.settings.push(aSystemSettings());
      connection.cache.tor.push(const TorSettings.unsupported());
      final bloc = ServerSettingsBloc(
        connection: connection,
        showMessage: (_) {},
      );
      addTearDown(bloc.close);
      expect(bloc.state.hasTor, isFalse);
      expect(
        connection.tor.stageChange(ChangeTorSettingsJob(enable: true)),
        isFalse,
      );
      bloc.add(const TorSettingChanged(enabled: true));
      await pumpEventQueue();
      expect(connection.changeDraft.value, isEmpty);
    },
  );

  test(
    'the switch queues a change; switching back takes it out again',
    () async {
      connection.cache.settings.push(aSystemSettings());
      connection.cache.tor.push(TorSettings(enable: false));
      final bloc = ServerSettingsBloc(
        connection: connection,
        showMessage: (_) {},
      );
      addTearDown(bloc.close);
      expect(bloc.state.hasTor, isTrue);
      expect(bloc.state.canEditTor, isTrue);
      expect(bloc.state.torEnabled, isFalse);

      bloc.add(const TorSettingChanged(enabled: true));
      await pumpEventQueue();
      expect(bloc.state.pending<ChangeTorSettingsJob>()?.enable, isTrue);
      expect(bloc.state.torEnabled, isTrue);
      expect(bloc.state.tor.data!.enable, isFalse);

      bloc.add(const TorSettingChanged(enabled: false));
      await pumpEventQueue();
      expect(bloc.state.pending<ChangeTorSettingsJob>(), isNull);
      expect(connection.changeDraft.value, isEmpty);
    },
  );

  test(
    'the job list sends it, then the server is rebuilt; the switch shows what the server says',
    () async {
      connection.cache.tor.push(TorSettings(enable: true, onionAddress: onion));
      when(() => api.setTorSettings(enable: false)).thenAnswer(
        (_) async => ServerMutationResult(
          outcome: ServerMutationOutcome.confirmed,
          payload: const ServerMutationPayload.available((
            enable: false,
            onionAddress: null,
          )),
        ),
      );
      final operation = configurationOperation(connection);
      final result = await operation.execute(
        ChangeTorSettingsJob(enable: false),
      );
      expect(result.outcome, ServerMutationOutcome.confirmed);
      verify(() => api.setTorSettings(enable: false)).called(1);
      expect(connection.tor.value.data!.enable, isFalse);
      expect(connection.tor.value.data!.onionAddress, isNull);
      expect(ChangeTorSettingsJob(enable: false).requiresRebuild, isTrue);
    },
  );

  test('a refused change leaves what the server had', () async {
    connection.cache.tor.push(TorSettings(enable: true, onionAddress: onion));
    when(() => api.setTorSettings(enable: false)).thenAnswer(
      (_) async => ServerMutationResult(
        outcome: ServerMutationOutcome.rejected,
        payload: const ServerMutationPayload.missing(),
      ),
    );
    await configurationOperation(
      connection,
    ).execute(ChangeTorSettingsJob(enable: false));
    expect(connection.tor.value.data!.enable, isTrue);
    expect(connection.tor.value.data!.onionAddress, onion);
  });
}
