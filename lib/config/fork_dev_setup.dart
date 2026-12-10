// The values a build was made with (--dart-define) are this fork's way to point a debug build at one server.
// ignore_for_file: do_not_use_environment

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';
import 'package:selfprivacy/config/get_it_config.dart';
import 'package:selfprivacy/config/hive_config.dart';
import 'package:selfprivacy/logic/connection/server_connection_hub.dart';
import 'package:selfprivacy/logic/get_it/resources_model.dart';
import 'package:selfprivacy/logic/models/hive/server.dart';
import 'package:selfprivacy/logic/models/hive/server_details.dart';
import 'package:selfprivacy/logic/models/hive/server_domain.dart';

/// This fork (selfprivacy-over-alternative-nets): a DEBUG build sets itself up for one server, so dev-dashboard's
/// `./dash app`, `./dash apk` and L3 tests start straight in that server's dashboard, over any network:
///
/// * from the values it was built with: `--dart-define=ONION_DOMAIN=<x>.onion` (Tor) or `HTTPS_DOMAIN=<domain>`, and
///   `API_TOKEN=<the server's API token>` (how the app reaches them: lib/logic/api_maps/fork_transport.dart);
/// * else, with no server saved yet, from a screen that asks the domain and the token.
///
/// It runs after [getItSetup] and BEFORE the connections start ([ServerConnectionHub.start]): the first request then
/// goes to the server this build names, never to one saved by an earlier build. A release build does nothing here.
abstract final class ForkDevSetup {
  static const String _onionDomain = String.fromEnvironment('ONION_DOMAIN');
  static const String _httpsDomain = String.fromEnvironment('HTTPS_DOMAIN');
  static const String _apiToken = String.fromEnvironment('API_TOKEN');

  static Future<void> run() async {
    if (!kDebugMode) {
      return;
    }
    final String address = _onionDomain.isNotEmpty
        ? _onionDomain
        : _httpsDomain;
    if (address.isNotEmpty && _apiToken.isNotEmpty) {
      await _setupServer(address, _apiToken);
    } else if (getIt<ResourcesModel>().servers.isEmpty) {
      final result = await _askForServer();
      if (result != null) {
        await _setupServer(result.domain, result.token);
      }
    }
  }

  /// Makes the server at [domain] with [apiToken] the app's only server, and skips the onboarding.
  static Future<void> _setupServer(
    final String domain,
    final String apiToken,
  ) async {
    final ResourcesModel resources = getIt<ResourcesModel>();

    // The token is shared: dev-dashboard, the computer's app and the phone's .apk all use the one the build was given.
    // Upstream's app replaces ("rotates") its token on the server by itself — at once for a server set up this way, as
    // its token has no rotation date. That would lock every other user of the token out. So not for this app.
    await getIt<DeveloperSettingsModel>().setAutomaticGraphqlTokenRefresh(
      enabled: false,
    );

    // A server saved by an earlier run is kept when it is this one (same domain and token). Any other is removed: a
    // reinstalled server has a new .onion or token, and the app would keep dialling the old one (every request then
    // fails at the SOCKS layer with `hostUnreachable`, which looks like a connection bug but is stale local state).
    Server? current;
    for (final Server server in List<Server>.of(resources.servers)) {
      if (current == null &&
          server.domain.domainName == domain &&
          server.hostingDetails.apiToken == apiToken) {
        current = server;
      } else {
        await resources.removeServer(server);
      }
    }

    if (current == null) {
      current = Server.create(
        domain: ServerDomain(
          domainName: domain,
          provider: DnsProviderType.unknown,
        ),
        hostingDetails: ServerHostingDetails(
          apiToken: apiToken,
          ip4: domain,
          providerId: null,
          createTime: null,
          startTime: null,
          provider: ServerProviderType.unknown,
          volume: ServerProviderVolume(
            id: null,
            name: 'tor-vm',
            sizeByte: 10737418240,
            serverId: null,
            linuxDevice: '',
          ),
        ),
      );
      await resources.addServer(current);
      await getIt<WizardDataModel>().clearServerInstallation();
    }

    await getIt<ServerConnectionHub>().selectServer(current.uuid);
    await Hive.box(
      BNames.appSettingsBox,
    ).put(BNames.shouldShowOnboarding, false);
  }

  /// A screen that asks the server's domain (.onion or not) and API token. Null when the user skips it.
  static Future<({String domain, String token})?> _askForServer() {
    final completer = Completer<({String domain, String token})?>();
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: _ServerSetupScreen(
          onComplete: (final domain, final token) =>
              completer.complete((domain: domain, token: token)),
          onSkip: () => completer.complete(null),
        ),
      ),
    );
    return completer.future;
  }

  /// Flutter's HardwareKeyboard can lose track of a modifier key pressed while the focus changes on Linux, and then
  /// asserts "KeyDownEvent is dispatched, but the state shows that the physical key is already pressed" (debug only;
  /// the keys still work). Fixed in Flutter's master (PR #181894). Silences just that assertion, in a debug build.
  static void silenceKeyboardStateAssertion() {
    if (!kDebugMode) {
      return;
    }
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (final FlutterErrorDetails details) {
      if (details.exceptionAsString().contains(
        'is dispatched, but the state shows that the physical key',
      )) {
        return;
      }
      originalOnError?.call(details);
    };
  }
}

class _ServerSetupScreen extends StatefulWidget {
  const _ServerSetupScreen({required this.onComplete, required this.onSkip});

  final void Function(String domain, String token) onComplete;
  final VoidCallback onSkip;

  @override
  State<_ServerSetupScreen> createState() => _ServerSetupScreenState();
}

class _ServerSetupScreenState extends State<_ServerSetupScreen> {
  final _domainController = TextEditingController();
  final _tokenController = TextEditingController(
    text: 'throwaway-vm-test-token-public',
  );

  @override
  void dispose() {
    _domainController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('SelfPrivacy Tor Setup')),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Enter your .onion domain and API token to connect.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _domainController,
            decoration: const InputDecoration(
              labelText: 'Onion Domain',
              hintText: 'abc...xyz.onion',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _tokenController,
            decoration: const InputDecoration(
              labelText: 'API Token',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(onPressed: widget.onSkip, child: const Text('Skip')),
              const SizedBox(width: 16),
              FilledButton(
                onPressed: () {
                  final domain = _domainController.text.trim();
                  final token = _tokenController.text.trim();
                  if (domain.isNotEmpty && token.isNotEmpty) {
                    widget.onComplete(domain, token);
                  }
                },
                child: const Text('Connect'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
