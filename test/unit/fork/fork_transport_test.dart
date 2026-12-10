// This fork: which hosts the app reaches in its own way (lib/logic/api_maps/fork_transport.dart). Without dart-defines
// only .onion hosts are; the HTTPS_DOMAIN group runs when the test is started the way `./dash app` starts the app:
//   flutter test test/unit/fork/fork_transport_test.dart --dart-define=HTTPS_DOMAIN=example.org
//       (a Cloudflare box: the API at api.<domain>)
//   flutter test test/unit/fork/fork_transport_test.dart --dart-define=HTTPS_DOMAIN=box.example.ts.net --dart-define=HTTPS_APEX=1
//       (a Tailscale Funnel box: the API at the name itself)
import 'package:flutter_test/flutter_test.dart';
import 'package:selfprivacy/logic/api_maps/fork_transport.dart';

void main() {
  tearDown(ForkTransport.reset);

  test('a .onion server is reached over SOCKS, at the address itself', () {
    expect(ForkTransport.httpClientFor('example.onion'), isNotNull);
    expect(ForkTransport.apiHost('example.onion'), 'example.onion');
  });

  test('any other host is left to upstream unless HTTPS_DOMAIN names it', () {
    expect(ForkTransport.httpClientFor('unrelated.example.net'), isNull);
  });

  group(
    'HTTPS_DOMAIN',
    skip: ForkTransport.devHttpsDomain.isEmpty
        ? 'start with --dart-define=HTTPS_DOMAIN=… (see the top of this file)'
        : false,
    () {
      final String domain = ForkTransport.devHttpsDomain;

      test('the API host follows HTTPS_APEX', () {
        expect(
          ForkTransport.apiHost(domain),
          ForkTransport.httpsApex ? domain : 'api.$domain',
        );
      });

      test('the API host gets the development client', () {
        expect(
          ForkTransport.httpClientFor(ForkTransport.apiHost(domain)),
          isNotNull,
        );
      });

      test('a look-alike host does not', () {
        expect(ForkTransport.httpClientFor('api.$domain.example.net'), isNull);
        expect(ForkTransport.httpClientFor('x$domain'), isNull);
        expect(ForkTransport.httpClientFor('www.$domain'), isNull);
      });
    },
  );
}
