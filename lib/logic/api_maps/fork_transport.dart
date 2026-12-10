// The values a build was made with (--dart-define) are this fork's way to point a debug build at one server.
// ignore_for_file: do_not_use_environment

import 'dart:io';

import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:selfprivacy/logic/api_maps/fork_routes.dart';
import 'package:selfprivacy/logic/models/hive/server_domain.dart';
import 'package:socks5_proxy/socks_client.dart';

/// This fork (selfprivacy-over-alternative-nets): how the app reaches a server that is not at `api.<domain>` with a
/// public certificate. Kept in one file, so upstream's transport ([GraphQLTransport], [TlsContext]) changes by a few
/// lines only.
///
/// * **Tor**: a `.onion` domain is dialled as is (no `api.` prefix) through the local SOCKS5 proxy (Tor on Linux, Orbot
///   on Android; port 9050, or `--dart-define=SOCKS_PORT=<port>`) — and so is the onion address a server with a public
///   name told the app, when this device chose Tor for it ([ForkRoutes]). Its certificate is self-signed: the onion address
///   itself authenticates the server. One warm client per onion address, so later requests reuse the slow-to-build
///   circuit; queries get 30 s instead of 5 s and transient network failures are retried ([onionRetryLink]).
/// * **A developer build for one server** (`--dart-define=HTTPS_DOMAIN=<domain>`, made by dev-dashboard's `./dash app`,
///   `./dash apk` and its L3 tests): `HTTPS_APEX` dials `<domain>` itself instead of `api.<domain>` (a one-hostname
///   tunnel such as Tailscale Funnel or a Cloudflare tunnel). `HTTPS_CA=<file>` validates the server's certificate
///   against exactly that CA bundle (strict: no built-in roots). Without `HTTPS_CA` the certificate of that one server
///   is not checked (a local test server's own certificate).
///
/// A build without these values, for a server at `api.<domain>`, behaves as upstream's.
abstract final class ForkTransport {
  static const int socksPort = int.fromEnvironment(
    'SOCKS_PORT',
    defaultValue: 9050,
  );
  static const String devHttpsDomain = String.fromEnvironment('HTTPS_DOMAIN');
  static const bool httpsApex = bool.hasEnvironment('HTTPS_APEX');
  static const String httpsCa = String.fromEnvironment('HTTPS_CA');

  static const Duration onionQueryTimeout = Duration(seconds: 30);

  static bool isOnion(final String? domain) =>
      (domain ?? '').endsWith('.onion');

  /// A server that has no DNS provider by design: a .onion address, or a domain the app was given no DNS provider for
  /// (a tunnel such as Tailscale Funnel or Cloudflare). Nobody asks the app to manage its records, so "no records" is
  /// the right answer there, not an error. Every other server keeps upstream's behaviour.
  static bool needsNoDns(final ServerDomain? domain) =>
      domain != null &&
      (domain.provider == DnsProviderType.unknown ||
          isOnion(domain.domainName));

  /// The host that serves the API of the server at [domain]: its onion address when this device goes there over Tor
  /// ([ForkRoutes]), else the domain itself (a .onion server, HTTPS_APEX) or upstream's `api.<domain>`.
  static String apiHost(final String? domain) =>
      ForkRoutes.torHost(domain) ?? internetHost(domain);

  /// The host that serves the API of the server at [domain] the usual way (not over a learnt onion address).
  static String internetHost(final String? domain) =>
      isOnion(domain) || httpsApex ? '$domain' : 'api.$domain';

  static final Map<String, HttpClient> _clients = {};

  /// The client for [host] when this fork reaches it in its own way, else null: upstream's [TlsContext] decides.
  static HttpClient? httpClientFor(final String host) {
    if (isOnion(host)) {
      return _clients.putIfAbsent(host, () => _onionClient(host));
    }
    if (devHttpsDomain.isNotEmpty && _isDevHost(host)) {
      return _clients.putIfAbsent(host, () => _devHttpsClient(host));
    }
    return null;
  }

  static bool _isDevHost(final String host) =>
      host == devHttpsDomain || host == 'api.$devHttpsDomain';

  static HttpClient _onionClient(final String host) {
    final HttpClient client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 30)
      ..badCertificateCallback =
          (final X509Certificate cert, final String h, final int port) =>
              h == host;
    SocksTCPClient.assignToHttpClientWithSecureOptions(client, [
      ProxySettings(InternetAddress.loopbackIPv4, socksPort),
    ], onBadCertificate: (final X509Certificate certificate) => true);
    return client;
  }

  static HttpClient _devHttpsClient(final String host) {
    if (httpsCa.isNotEmpty) {
      // withTrustedRoots: false: ONLY this CA. With the built-in roots, which on Linux include the computer's own store
      // (where a local test CA is installed), a wrong HTTPS_CA would still pass, and the check would prove nothing.
      return HttpClient(
        context: SecurityContext(withTrustedRoots: false)
          ..setTrustedCertificates(httpsCa),
      );
    }
    return HttpClient()
      ..badCertificateCallback =
          (final X509Certificate cert, final String h, final int port) =>
              h == host;
  }

  /// Closes the clients made here ([TlsContext.reset]).
  static void reset() {
    for (final HttpClient client in _clients.values) {
      client.close(force: true);
    }
    _clients.clear();
  }

  /// Retries a query that failed in the network (a cold Tor circuit: `hostUnreachable`, `ttlExpired`, a timeout), for
  /// a `.onion` server only. Never after a response came, never on a GraphQL error (HttpLink yields those).
  static Link onionRetryLink() => _OnionRetryLink();
}

class _OnionRetryLink extends Link {
  static const int _maxAttempts = 3;
  static const Duration _delay = Duration(seconds: 2);

  @override
  Stream<Response> request(
    final Request request, [
    final NextLink? forward,
  ]) async* {
    for (int attempt = 1; attempt <= _maxAttempts; attempt++) {
      bool emitted = false;
      try {
        await for (final Response response in forward!(request)) {
          emitted = true;
          yield response;
        }
        return;
      } catch (_) {
        if (emitted || attempt >= _maxAttempts) {
          rethrow;
        }
        await Future<void>.delayed(_delay);
      }
    }
  }
}
