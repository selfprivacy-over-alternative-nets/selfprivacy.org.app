// This fork: the top-right choice between a server's public name and its onion address (server_route_choice.dart).
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:selfprivacy/logic/api_maps/fork_routes.dart';
import 'package:selfprivacy/logic/api_maps/fork_transport.dart';
import 'package:selfprivacy/logic/cubit/app_readiness/app_readiness_cubit.dart';
import 'package:selfprivacy/logic/models/tor_settings.dart';
import 'package:selfprivacy/ui/pages/server/server_route_choice.dart';

import '../../../helpers/fixtures/server_fixtures.dart';
import '../../../helpers/widget_harness.dart';

class _MockAppReadinessCubit extends Mock implements AppReadinessCubit {}

void main() {
  const String domain = 'example.org';
  const String onion =
      'exampleexampleexampleexampleexampleexampleexampleexample.onion';
  const button = ValueKey('routeChoice');
  late _MockAppReadinessCubit readiness;

  setUpAll(setUpWidgetTestHarness);
  setUp(() {
    ForkRoutes.reset();
    readiness = _MockAppReadinessCubit();
    when(() => readiness.state).thenReturn(ServerConfigured(aServer()));
    when(
      () => readiness.stream,
    ).thenAnswer((_) => const Stream<AppReadinessState>.empty());
  });
  tearDown(ForkTransport.reset);

  Future<void> pump(final WidgetTester tester, {final bool tor = false}) =>
      pumpForTest(
        tester,
        BlocProvider<AppReadinessCubit>.value(
          value: readiness,
          child: Align(
            alignment: Alignment.topRight,
            child: ServerRouteChoice(deviceTorAnswers: () async => tor),
          ),
        ),
      );

  void learn({required final bool enable}) => ForkRoutes.learn(
    domain,
    TorSettings(
      enable: enable,
      onionAddress: enable ? onion : null,
      serviceOnionUrls: const {},
    ),
  );

  testWidgets('a server with one way in: nothing top right', (
    final tester,
  ) async {
    await pump(tester);
    expect(find.byKey(button), findsNothing);
    learn(enable: false);
    await tester.pumpAndSettle();
    expect(find.byKey(button), findsNothing);
  });

  testWidgets(
    'the server told its onion: the button, and the sheet takes this device over Tor and back',
    (final tester) async {
      await pump(tester, tor: true);
      learn(enable: true);
      await tester.pumpAndSettle();
      expect(find.byKey(button), findsOneWidget);
      expect(find.byIcon(Icons.public), findsOneWidget);

      await tester.tap(find.byKey(button));
      await tester.pumpAndSettle();
      expect(find.text('Reach this server over'), findsOneWidget);
      expect(find.text('api.$domain'), findsOneWidget);
      expect(find.text(onion), findsOneWidget);
      expect(find.text('Tor is running on this device'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('routeTor')));
      await tester.pumpAndSettle();
      expect(ForkRoutes.viaTor(domain), isTrue);
      expect(ForkTransport.apiHost(domain), onion);
      expect(find.byIcon(Icons.vpn_lock_outlined), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('routeInternet')));
      await tester.pumpAndSettle();
      expect(ForkRoutes.viaTor(domain), isFalse);
      expect(ForkTransport.apiHost(domain), 'api.$domain');
    },
  );

  testWidgets('no Tor on this device: the sheet says so, with its port', (
    final tester,
  ) async {
    await pump(tester);
    learn(enable: true);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(button));
    await tester.pumpAndSettle();
    expect(
      find.text('Tor is not running on this device (SOCKS port 9050)'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Tor switched off on the server: the button goes, and the internet is the way again',
    (final tester) async {
      await pump(tester, tor: true);
      learn(enable: true);
      ForkRoutes.choose(domain, tor: true);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.vpn_lock_outlined), findsOneWidget);
      learn(enable: false);
      await tester.pumpAndSettle();
      expect(find.byKey(button), findsNothing);
      expect(ForkTransport.apiHost(domain), 'api.$domain');
    },
  );
}
