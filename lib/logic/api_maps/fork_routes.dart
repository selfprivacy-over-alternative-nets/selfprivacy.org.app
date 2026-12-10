import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:selfprivacy/config/hive_config.dart';
import 'package:selfprivacy/logic/models/tor_settings.dart';

/// This fork (selfprivacy-over-alternative-nets): the second way to a server, over Tor.
///
/// The app learns a server's onion address — and its services' onion links — from the server itself (its API's
/// `system.settings.tor`, [TorSettings]), and keeps per server which way THIS device takes: the internet (upstream's
/// `api.<domain>`) or Tor (the onion address, through the device's Tor: [ForkTransport]). Both are kept in the app's
/// encrypted storage, so the way over Tor is still there at the next start when the internet way is down.
///
/// A server whose API knows no Tor, or says Tor is off, has no second way: nothing of this shows for it.
abstract final class ForkRoutes {
  static const String _key = 'forkOnionRoutes';
  static final Map<String, _Route> _routes = {};
  static final StreamController<String> _changes =
      StreamController<String>.broadcast();

  /// The domain of a server whose ways changed.
  static Stream<String> get changes => _changes.stream;

  /// Reads what was kept (after [HiveConfig.decryptBoxes]).
  static void load() {
    _routes.clear();
    if (!Hive.isBoxOpen(BNames.resourcesBox)) {
      return;
    }
    final Object? kept = Hive.box(BNames.resourcesBox).get(_key);
    if (kept is! Map) {
      return;
    }
    for (final MapEntry<dynamic, dynamic> entry in kept.entries) {
      final _Route? route = _Route.fromJson(entry.value);
      if (entry.key is String && route != null) {
        _routes[entry.key as String] = route;
      }
    }
  }

  /// The onion address the server at [domain] told this app, if any.
  static String? onionFor(final String? domain) => _routes[domain]?.onion;

  /// Whether this device reaches the server at [domain] over Tor.
  static bool viaTor(final String? domain) =>
      hasTwoWays(domain) && (_routes[domain]?.viaTor ?? false);

  /// Two ways to the server: an onion address next to its public name (a server that IS an onion address has one).
  static bool hasTwoWays(final String? domain) {
    final String? onion = onionFor(domain);
    return domain != null && onion != null && onion != domain;
  }

  /// The host to dial for the API of the server at [domain] when this device goes over Tor, else null.
  static String? torHost(final String? domain) =>
      viaTor(domain) ? onionFor(domain) : null;

  /// The service's own onion link, when this device reaches the server at [domain] over Tor and the service has one.
  static String? serviceOnionUrl(
    final String? domain,
    final String serviceId,
  ) => viaTor(domain) ? _routes[domain]?.services[serviceId] : null;

  /// What the server's API told ([TorSettings]). Tor on with an address: it is kept (the way chosen before stays).
  /// Tor off, or an API without Tor: the onion is forgotten, and the way is the internet again.
  static void learn(final String domain, final TorSettings settings) {
    final _Route? before = _routes[domain];
    final _Route? after = switch (settings) {
      TorSettings(supported: false) || TorSettings(enable: false) => null,
      TorSettings(onionAddress: final String onion) => _Route(
        onion: onion,
        viaTor: before?.onion == onion && before!.viaTor,
        services: settings.serviceOnionUrls,
      ),
      // on, but no address yet (the rebuild that makes it is still to come): nothing new
      _ => before,
    };
    _set(domain, before, after);
  }

  /// This device's way to the server at [domain]: over Tor ([tor]) or the internet.
  static void choose(final String domain, {required final bool tor}) {
    final _Route? before = _routes[domain];
    if (before == null) {
      return;
    }
    _set(domain, before, before.copyWith(viaTor: tor && hasTwoWays(domain)));
  }

  static void _set(
    final String domain,
    final _Route? before,
    final _Route? after,
  ) {
    if (before == after) {
      return;
    }
    if (after == null) {
      _routes.remove(domain);
    } else {
      _routes[domain] = after;
    }
    if (Hive.isBoxOpen(BNames.resourcesBox)) {
      unawaited(
        Hive.box(BNames.resourcesBox).put(_key, {
          for (final MapEntry<String, _Route> entry in _routes.entries)
            entry.key: entry.value.toJson(),
        }),
      );
    }
    _changes.add(domain);
  }

  @visibleForTesting
  static void reset() => _routes.clear();
}

@immutable
class _Route {
  const _Route({
    required this.onion,
    required this.viaTor,
    this.services = const {},
  });

  static _Route? fromJson(final Object? json) {
    if (json is! Map ||
        json['onion'] is! String ||
        json['viaTor'] is! bool ||
        json['services'] is! Map) {
      return null;
    }
    return _Route(
      onion: json['onion'] as String,
      viaTor: json['viaTor'] as bool,
      services: {
        for (final MapEntry<dynamic, dynamic> entry
            in (json['services'] as Map).entries)
          if (entry.key is String && entry.value is String)
            entry.key as String: entry.value as String,
      },
    );
  }

  final String onion;
  final bool viaTor;
  final Map<String, String> services;

  _Route copyWith({required final bool viaTor}) =>
      _Route(onion: onion, viaTor: viaTor, services: services);

  Map<String, Object> toJson() => {
    'onion': onion,
    'viaTor': viaTor,
    'services': services,
  };

  @override
  bool operator ==(final Object other) =>
      other is _Route &&
      other.onion == onion &&
      other.viaTor == viaTor &&
      mapEquals(other.services, services);

  @override
  int get hashCode => Object.hash(
    onion,
    viaTor,
    Object.hashAllUnordered(
      services.entries.map((final e) => Object.hash(e.key, e.value)),
    ),
  );
}
