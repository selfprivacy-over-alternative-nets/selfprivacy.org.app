// This fork: Server ▸ Settings ▸ "Onion service (Tor)" never cuts the way the app is on without a word
// (tor_setting_tile.dart).
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:selfprivacy/logic/api_maps/fork_routes.dart';
import 'package:selfprivacy/logic/api_maps/graphql_maps/server_api/server_api.dart';
import 'package:selfprivacy/logic/bloc/server_settings/server_settings_bloc.dart';
import 'package:selfprivacy/logic/connection/server_connection.dart';
import 'package:selfprivacy/logic/cubit/app_readiness/app_readiness_cubit.dart';
import 'package:selfprivacy/logic/models/tor_settings.dart';
import 'package:selfprivacy/ui/pages/server/settings/tor_setting_tile.dart';

import '../../../helpers/fixtures/server_fixtures.dart';
import '../../../helpers/fixtures/system_settings_fixtures.dart';
import '../../../helpers/widget_harness.dart';

class _MockAppReadinessCubit extends Mock implements AppReadinessCubit {}

class _Api extends Mock implements ServerApi {}

void main() {
  const String domain = 'example.org';
  const String onion =
      'exampleexampleexampleexampleexampleexampleexampleexample.onion';
  late _MockAppReadinessCubit readiness;
  late ServerConnection connection;
  late ServerSettingsBloc bloc;
  late List<bool> changes;

  setUpAll(setUpWidgetTestHarness);
  setUp(() {
    ForkRoutes.reset();
    readiness = _MockAppReadinessCubit();
    when(
      () => readiness.stream,
    ).thenAnswer((_) => const Stream<AppReadinessState>.empty());
    connection = ServerConnection(
      api: _Api(),
      serverId: 'server',
      isAttached: () => true,
    )..cache.setVersion(Version(3, 9, 0));
    connection.cache.settings.push(aSystemSettings());
    connection.cache.tor.push(TorSettings(enable: true, onionAddress: onion));
    bloc = ServerSettingsBloc(connection: connection, showMessage: (_) {});
    changes = [];
  });
  tearDown(() async {
    await bloc.close();
    connection.dispose();
  });

  Future<void> pump(final WidgetTester tester, {required final String at}) {
    when(() => readiness.state).thenReturn(
      ServerConfigured(aServer(domain: aServerDomain(domainName: at))),
    );
    return pumpForTest(
      tester,
      BlocProvider<AppReadinessCubit>.value(
        value: readiness,
        child: Material(
          child: TorSettingTile(state: bloc.state, onChanged: changes.add),
        ),
      ),
    );
  }

  void learn() => ForkRoutes.learn(
    domain,
    TorSettings(enable: true, onionAddress: onion, serviceOnionUrls: const {}),
  );

  testWidgets('over the internet: switching Tor off asks nothing', (
    final tester,
  ) async {
    learn();
    await pump(tester, at: domain);
    expect(find.text(onion), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Switch Tor off?'), findsNothing);
    expect(changes, [false]);
  });

  testWidgets(
    'over Tor: switching Tor off asks first — Cancel keeps it, Switch off switches it off',
    (final tester) async {
      learn();
      ForkRoutes.choose(domain, tor: true);
      await pump(tester, at: domain);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(find.text('Switch Tor off?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Switch off'));
      await tester.pumpAndSettle();
      expect(changes, [false]);
    },
  );

  testWidgets(
    "a server reached at its onion address alone: Tor stays on — it is the only way in",
    (final tester) async {
      await pump(tester, at: onion);
      expect(
        find.text("Tor is this server's only way in: it stays on."),
        findsOneWidget,
      );
      final Switch toggle = tester.widget(find.byType(Switch));
      expect(toggle.value, isTrue);
      expect(toggle.onChanged, isNull);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
    },
  );
}
