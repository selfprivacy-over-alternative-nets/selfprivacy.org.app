// This fork: a server reached over .onion or through a tunnel (Tailscale Funnel, Cloudflare) has no DNS provider by
// design. These tests pin both sides: such a server needs no records and its DNS step is "unchanged", while every
// other server keeps upstream's behaviour (a missing provider is still an error / a failed step).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:selfprivacy/config/connection_blocs.dart';
import 'package:selfprivacy/logic/api_maps/fork_transport.dart';
import 'package:selfprivacy/logic/api_maps/generic_result.dart';
import 'package:selfprivacy/logic/api_maps/graphql_maps/server_api/server_api.dart';
import 'package:selfprivacy/logic/api_maps/graphql_maps/server_api/server_mutation_result.dart';
import 'package:selfprivacy/logic/api_maps/rest_maps/dns_providers/desired_dns_record.dart';
import 'package:selfprivacy/logic/connection/server_connection.dart';
import 'package:selfprivacy/logic/connection/server_connection_hub.dart';
import 'package:selfprivacy/logic/cubit/client_jobs/client_jobs_cubit.dart';
import 'package:selfprivacy/logic/cubit/dns_records/dns_records_cubit.dart';
import 'package:selfprivacy/logic/cubit/dns_records/dns_records_repository.dart';
import 'package:selfprivacy/logic/get_it/resources_model.dart';
import 'package:selfprivacy/logic/models/hive/server_domain.dart';
import 'package:selfprivacy/logic/models/job_draft.dart';
import 'package:selfprivacy/logic/operations/operation_queue.dart';

import '../../helpers/fixtures/domain_mutation_fixtures.dart';
import '../../helpers/fixtures/server_fixtures.dart';
import '../../helpers/fixtures/service_fixtures.dart';
import '../../helpers/operation_fixture.dart';
import '../../helpers/widget_harness.dart';

class _Api extends Mock implements ServerApi {}

class _Resources extends Mock implements ResourcesModel {}

final ServerDomain _onion = aServerDomain(domainName: 'example.onion');
final ServerDomain _tunnel = aServerDomain(
  domainName: 'box.example.ts.net',
  provider: DnsProviderType.unknown,
);
final ServerDomain _cloudflare = aServerDomain();

void main() {
  group('ForkTransport.needsNoDns', () {
    test('a .onion server or one without a DNS provider needs no DNS', () {
      expect(ForkTransport.needsNoDns(_onion), isTrue);
      expect(ForkTransport.needsNoDns(_tunnel), isTrue);
    });
    test('a server with a DNS provider keeps upstream behaviour', () {
      expect(ForkTransport.needsNoDns(_cloudflare), isFalse);
      expect(ForkTransport.needsNoDns(null), isFalse);
    });
    test('the API of a .onion server is at the address itself', () {
      expect(ForkTransport.apiHost(_onion.domainName), _onion.domainName);
      expect(ForkTransport.apiHost('example.org'), 'api.example.org');
    });
  });

  group('DnsRecordsRepository without a provider', () {
    late _Api api;
    setUp(() {
      api = _Api();
    });
    DnsRecordsRepository repository(final ServerDomain domain) =>
        DnsRecordsRepository(
          api: api,
          domain: domain,
          provider: null,
          canContinue: () => true,
        );

    test('a server that needs no DNS reads as loaded and empty', () async {
      for (final domain in [_onion, _tunnel]) {
        final result = await repository(domain).read();
        expect(result.success, isTrue);
        expect(result.data, isEmpty);
      }
      verifyNever(api.getDnsRecords);
    });
    test('a server that should have a provider still fails', () async {
      final result = await repository(_cloudflare).read();
      expect(result.success, isFalse);
    });
  });

  group('DnsRecordsCubit on an empty result', () {
    Future<DnsRecordsStatus> statusAfterLoad({
      final bool Function()? needsNoRecords,
    }) async {
      final cubit = DnsRecordsCubit(
        access: Stream.value(true),
        read: () async =>
            GenericResult<List<DesiredDnsRecord>>(success: true, data: []),
        repair: () async => null,
        needsNoRecords: needsNoRecords,
      );
      await pumpEventQueue();
      final status = cubit.state.dnsState;
      await cubit.close();
      return status;
    }

    test('is good when the server needs no records', () async {
      expect(
        await statusAfterLoad(needsNoRecords: () => true),
        DnsRecordsStatus.good,
      );
    });
    test('stays uninitialized otherwise, as upstream', () async {
      expect(await statusAfterLoad(), DnsRecordsStatus.uninitialized);
      expect(
        await statusAfterLoad(needsNoRecords: () => false),
        DnsRecordsStatus.uninitialized,
      );
    });
  });

  group('applying a change that needs a DNS update', () {
    setUpAll(() async {
      await setUpWidgetTestHarness();
    });
    late _Api api;
    late ServerConnectionHub hub;
    late ServerConnection connection;
    late _Resources resources;
    late JobsCubit cubit;
    setUp(() async {
      api = _Api();
      hub = fixtureHub(api);
      connection = hub.active!..cache.setVersion(Version(3, 0, 0));
      resources = _Resources();
      when(() => resources.servers).thenReturn([aServer()]);
      when(api.getDnsRecords).thenAnswer((_) async => []);
      when(
        () => api.switchService(serviceId: 'gitea', needTurnOn: false),
      ).thenAnswer(
        (_) async => ServerMutationResult<void>(
          outcome: ServerMutationOutcome.confirmed,
          payload: const ServerMutationPayload.notExpected(),
        ),
      );
      when(api.apply).thenAnswer(
        (_) async => ServerMutationResult(
          outcome: ServerMutationOutcome.confirmed,
          payload: ServerMutationPayload.available(aServiceMoveJob()),
        ),
      );
      cubit = createJobsCubit(
        connection,
        resources: resources,
        dnsProvider: () => null,
        showMessage: (_) {},
      );
      await pumpEventQueue();
    });
    tearDown(() async {
      await cubit.close();
      hub.dispose();
    });

    Future<List<OperationStatus>> switchServiceOff(
      final WidgetTester tester,
      final ServerDomain domain,
    ) async {
      await pumpForTest(tester, const SizedBox.shrink());
      when(() => resources.servers).thenReturn([aServer(domain: domain)]);
      cubit.addJob(ServiceToggleJob(service: aService(), needToTurnOn: false));
      await tester.runAsync(cubit.applyAll);
      verify(api.apply).called(1);
      return connection.operations.history.single.steps
          .map((final step) => step.status)
          .toList();
    }

    const unchanged = [
      OperationStatus.succeeded,
      OperationStatus.succeeded,
      OperationStatus.accepted,
    ];

    testWidgets('a .onion server leaves its records unchanged', (
      final tester,
    ) async {
      expect(await switchServiceOff(tester, _onion), unchanged);
    });

    testWidgets(
      'a server without a DNS provider leaves its records unchanged',
      (final tester) async {
        expect(await switchServiceOff(tester, _tunnel), unchanged);
      },
    );

    testWidgets('a server that should have a provider still fails the step', (
      final tester,
    ) async {
      expect(await switchServiceOff(tester, _cloudflare), [
        OperationStatus.succeeded,
        OperationStatus.failed,
        OperationStatus.accepted,
      ]);
    });
  });
}
