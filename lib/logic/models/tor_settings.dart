import 'package:equatable/equatable.dart';
import 'package:graphql/client.dart';
import 'package:selfprivacy/logic/api_maps/graphql_maps/schema/tor.graphql.dart';

/// This fork (selfprivacy-over-alternative-nets): Tor on the server, as its API tells it — the server's switch
/// (Server ▸ Settings), the API's onion address and each service's onion link. The app learns the way back over Tor
/// from it (lib/logic/api_maps/fork_routes.dart).
///
/// [supported] is false when the server's API has no Tor (upstream's, or one of ours from before): the app then shows
/// nothing of Tor for that server.
class TorSettings extends Equatable {
  TorSettings({
    required this.enable,
    this.onionAddress,
    final Map<String, String> serviceOnionUrls = const {},
  }) : supported = true,
       serviceOnionUrls = Map.unmodifiable(serviceOnionUrls);

  const TorSettings.unsupported()
    : supported = false,
      enable = false,
      onionAddress = null,
      serviceOnionUrls = const {};

  factory TorSettings.fromGraphQL(final Query$TorSettings data) => TorSettings(
    enable: data.system.settings.tor.enable,
    onionAddress: data.system.settings.tor.onionAddress,
    serviceOnionUrls: {
      for (final service in data.services.allServices)
        if (service.onionUrl case final String url) service.id: url,
    },
  );

  /// The answer of an API that does not know the query: GraphQL refused a field it does not have ("Cannot query field
  /// 'tor' on type 'SystemSettings'"). Any other error is a failed request, not a missing feature.
  static bool isMissingFromApi(final OperationException? exception) =>
      exception != null &&
      exception.linkException == null &&
      exception.graphqlErrors.isNotEmpty &&
      exception.graphqlErrors.every(
        (final error) => error.message.startsWith('Cannot query field'),
      );

  final bool supported;
  final bool enable;
  final String? onionAddress;
  final Map<String, String> serviceOnionUrls;

  TorSettings withSwitch({
    required final bool enable,
    required final String? onionAddress,
  }) => TorSettings(
    enable: enable,
    onionAddress: onionAddress,
    // a service's onion link comes with the rebuild that makes it; switched off, it is gone at once
    serviceOnionUrls: enable ? serviceOnionUrls : const {},
  );

  @override
  List<Object?> get props => [
    supported,
    enable,
    onionAddress,
    serviceOnionUrls,
  ];
}
