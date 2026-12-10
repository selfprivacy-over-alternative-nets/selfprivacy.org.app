// This fork: the second way to a server, over Tor (lib/logic/api_maps/fork_routes.dart) — what the app learns from the
// server's API, which way this device takes, and the host the transport then dials (fork_transport.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:selfprivacy/config/hive_config.dart';
import 'package:selfprivacy/logic/api_maps/fork_routes.dart';
import 'package:selfprivacy/logic/api_maps/fork_transport.dart';
import 'package:selfprivacy/logic/models/tor_settings.dart';

import '../../fakes/hive/in_memory_hive.dart';

void main() {
  const String domain = 'example.org';
  final String onion = '${'a' * 52}abcd.onion';
  final String cloud = 'https://${'b' * 52}abcd.onion';

  TorSettings on({final String? address}) => TorSettings(
    enable: true,
    onionAddress: address,
    serviceOnionUrls: {'nextcloud': cloud},
  );

  setUp(ForkRoutes.reset);
  tearDown(ForkTransport.reset);

  test("a server that told nothing: upstream's way, no second way", () {
    expect(ForkRoutes.hasTwoWays(domain), isFalse);
    expect(ForkTransport.apiHost(domain), 'api.$domain');
  });

  test(
    'Tor on with an address: a second way, but the internet stays the way until this device chooses',
    () {
      ForkRoutes.learn(domain, on(address: onion));
      expect(ForkRoutes.hasTwoWays(domain), isTrue);
      expect(ForkRoutes.onionFor(domain), onion);
      expect(ForkRoutes.viaTor(domain), isFalse);
      expect(ForkTransport.apiHost(domain), 'api.$domain');
      expect(ForkRoutes.serviceOnionUrl(domain, 'nextcloud'), isNull);
    },
  );

  test(
    'over Tor: the API at the onion address, through SOCKS; the services at their own onion links',
    () {
      ForkRoutes.learn(domain, on(address: onion));
      ForkRoutes.choose(domain, tor: true);
      expect(ForkRoutes.viaTor(domain), isTrue);
      expect(ForkTransport.apiHost(domain), onion);
      expect(ForkTransport.httpClientFor(onion), isNotNull);
      expect(ForkRoutes.serviceOnionUrl(domain, 'nextcloud'), cloud);
      expect(ForkRoutes.serviceOnionUrl(domain, 'monitoring'), isNull);
      expect(ForkTransport.internetHost(domain), 'api.$domain');

      ForkRoutes.choose(domain, tor: false);
      expect(ForkTransport.apiHost(domain), 'api.$domain');
    },
  );

  test(
    'Tor switched off on the server: the onion is forgotten, the way is the internet again',
    () {
      ForkRoutes.learn(domain, on(address: onion));
      ForkRoutes.choose(domain, tor: true);
      ForkRoutes.learn(domain, TorSettings(enable: false));
      expect(ForkRoutes.hasTwoWays(domain), isFalse);
      expect(ForkTransport.apiHost(domain), 'api.$domain');
    },
  );

  test('an API without Tor: nothing of Tor', () {
    ForkRoutes.learn(domain, on(address: onion));
    ForkRoutes.learn(domain, const TorSettings.unsupported());
    expect(ForkRoutes.hasTwoWays(domain), isFalse);
  });

  test(
    'Tor on, but no address yet (before the rebuild): what was known stays',
    () {
      ForkRoutes.learn(domain, on(address: onion));
      ForkRoutes.choose(domain, tor: true);
      ForkRoutes.learn(domain, on());
      expect(ForkTransport.apiHost(domain), onion);
    },
  );

  test(
    'a new address (the server reinstalled): this device goes over the internet until it chooses again',
    () {
      ForkRoutes.learn(domain, on(address: onion));
      ForkRoutes.choose(domain, tor: true);
      final String other = '${'c' * 52}abcd.onion';
      ForkRoutes.learn(domain, on(address: other));
      expect(ForkRoutes.onionFor(domain), other);
      expect(ForkRoutes.viaTor(domain), isFalse);
    },
  );

  test('no onion known: choosing Tor does nothing', () {
    ForkRoutes.choose(domain, tor: true);
    expect(ForkTransport.apiHost(domain), 'api.$domain');
  });

  test('a server that IS an onion address has one way only', () {
    ForkRoutes.learn(onion, on(address: onion));
    expect(ForkRoutes.hasTwoWays(onion), isFalse);
    expect(ForkTransport.apiHost(onion), onion);
  });

  test('each change is told, once', () async {
    final List<String> told = [];
    final subscription = ForkRoutes.changes.listen(told.add);
    ForkRoutes.learn(domain, on(address: onion));
    ForkRoutes.learn(domain, on(address: onion));
    ForkRoutes.choose(domain, tor: true);
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();
    expect(told, [domain, domain]);
  });

  group("kept in the app's storage", () {
    setUp(() async {
      await setUpInMemoryHive();
      await Hive.openBox(BNames.resourcesBox);
    });
    tearDown(tearDownInMemoryHive);

    test('the next start knows the onion and the way chosen', () async {
      ForkRoutes.learn(domain, on(address: onion));
      ForkRoutes.choose(domain, tor: true);
      await Hive.box(BNames.resourcesBox).flush();
      ForkRoutes.reset();
      expect(ForkTransport.apiHost(domain), 'api.$domain');
      ForkRoutes.load();
      expect(ForkTransport.apiHost(domain), onion);
      expect(ForkRoutes.serviceOnionUrl(domain, 'nextcloud'), cloud);
    });

    test('a damaged entry is left out', () async {
      await Hive.box(BNames.resourcesBox).put('forkOnionRoutes', {
        domain: {'onion': 42},
        'other.example': {
          'onion': onion,
          'viaTor': true,
          'services': <String, String>{},
        },
      });
      ForkRoutes.load();
      expect(ForkRoutes.hasTwoWays(domain), isFalse);
      expect(ForkRoutes.viaTor('other.example'), isTrue);
    });
  });
}
