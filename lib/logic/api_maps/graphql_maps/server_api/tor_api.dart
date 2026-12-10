part of 'server_api.dart';

/// This fork: Tor on the server (lib/logic/models/tor_settings.dart).
mixin TorApi on GraphQLApiMap {
  Future<TorSettings> getTorSettings() async {
    final client = await getClient();
    final response = await client.query$TorSettings();
    if (TorSettings.isMissingFromApi(response.exception)) {
      return const TorSettings.unsupported();
    }
    return TorSettings.fromGraphQL(requireServerApiData(response));
  }

  Future<ServerMutationResult<({bool enable, String? onionAddress})>>
  setTorSettings({required final bool enable}) async {
    final client = await getClient();
    final response = await client.mutate$ChangeTorSettings(
      Options$Mutation$ChangeTorSettings(
        variables: Variables$Mutation$ChangeTorSettings(
          settings: Input$TorSettingsInput(enable: enable),
        ),
        errorPolicy: ErrorPolicy.all,
        fetchPolicy: FetchPolicy.noCache,
      ),
    );
    return decodeServerMutation(
      response,
      select: (final data) => data.system.changeTorSettings,
      decodePayload: (final mutation) =>
          (enable: mutation.enable, onionAddress: mutation.onionAddress),
    );
  }
}
