// This fork: Tor on the server as its API tells it (lib/logic/models/tor_settings.dart, its query: schema/tor.graphql).
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';
import 'package:selfprivacy/logic/api_maps/graphql_maps/schema/tor.graphql.dart';
import 'package:selfprivacy/logic/models/tor_settings.dart';

void main() {
  final String api = '${'a' * 52}abcd.onion';
  final String cloud = 'https://${'b' * 52}abcd.onion';

  test(
    "read from the API: the switch, the API's address, each service's onion link",
    () {
      final settings = TorSettings.fromGraphQL(
        Query$TorSettings.fromJson({
          'system': {
            'settings': {
              'tor': {
                'enable': true,
                'onionAddress': api,
                '__typename': 'TorSettings',
              },
              '__typename': 'SystemSettings',
            },
            '__typename': 'System',
          },
          'services': {
            'allServices': [
              {'id': 'nextcloud', 'onionUrl': cloud, '__typename': 'Service'},
              {'id': 'monitoring', 'onionUrl': null, '__typename': 'Service'},
            ],
            '__typename': 'Services',
          },
          '__typename': 'Query',
        }),
      );
      expect(settings.supported, isTrue);
      expect(settings.enable, isTrue);
      expect(settings.onionAddress, api);
      expect(settings.serviceOnionUrls, {'nextcloud': cloud});
    },
  );

  group('an API without Tor', () {
    OperationException refused(final String message) =>
        OperationException(graphqlErrors: [GraphQLError(message: message)]);

    test(
      'refuses the query for a field it does not have: Tor is not supported there',
      () {
        expect(
          TorSettings.isMissingFromApi(
            refused("Cannot query field 'tor' on type 'SystemSettings'."),
          ),
          isTrue,
        );
        expect(
          TorSettings.isMissingFromApi(
            OperationException(
              graphqlErrors: [
                const GraphQLError(
                  message: "Cannot query field 'tor' on type 'SystemSettings'.",
                ),
                const GraphQLError(
                  message: "Cannot query field 'onionUrl' on type 'Service'.",
                ),
              ],
            ),
          ),
          isTrue,
        );
      },
    );

    test('any other failure is a failed request, not a missing feature', () {
      expect(TorSettings.isMissingFromApi(null), isFalse);
      expect(
        TorSettings.isMissingFromApi(refused('Not authenticated')),
        isFalse,
      );
      expect(
        TorSettings.isMissingFromApi(
          OperationException(linkException: const ServerException()),
        ),
        isFalse,
      );
    });
  });

  test(
    "switched off: the services' onion links are gone at once; switched on, they come with the rebuild",
    () {
      final settings = TorSettings(
        enable: true,
        onionAddress: api,
        serviceOnionUrls: {'nextcloud': cloud},
      );
      final off = settings.withSwitch(enable: false, onionAddress: null);
      expect(off.enable, isFalse);
      expect(off.serviceOnionUrls, isEmpty);
      final on = settings.withSwitch(enable: true, onionAddress: api);
      expect(on.serviceOnionUrls, {'nextcloud': cloud});
    },
  );
}
