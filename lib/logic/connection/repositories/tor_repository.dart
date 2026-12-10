import 'package:selfprivacy/logic/api_maps/graphql_maps/server_api/server_mutation_result.dart';
import 'package:selfprivacy/logic/connection/cache/cached_value.dart';
import 'package:selfprivacy/logic/connection/cache/domain_reader.dart';
import 'package:selfprivacy/logic/connection/cache/domain_store.dart';
import 'package:selfprivacy/logic/connection/sync/server_command_coordinator.dart';
import 'package:selfprivacy/logic/models/job_draft.dart';
import 'package:selfprivacy/logic/models/tor_settings.dart';
import 'package:selfprivacy/logic/operations/change_draft.dart';

/// This fork: Tor on the server — the Server ▸ Settings switch ([ChangeTorSettingsJob]), staged and applied the way
/// upstream's settings are ([TelemetryRepository]).
class TorRepository {
  TorRepository({
    required this.commands,
    required this.reader,
    required final ChangeDraft draft,
  }) : _draft = draft {
    if (!commands.owns(reader.store)) {
      throw ArgumentError('Tor store belongs to another connection.');
    }
  }

  final ServerCommandCoordinator commands;
  final DomainReader<TorSettings> reader;
  final ChangeDraft _draft;

  CachedValue<TorSettings> get value => reader.value;
  Stream<CachedValue<TorSettings>> get changes => reader.changes;
  Future<RefreshResult> refresh({final bool force = false}) =>
      reader.refresh(force: force);

  bool stageChange(final ChangeTorSettingsJob change) {
    if (!commands.isAttached || !(value.data?.supported ?? false)) {
      return false;
    }
    return _matchesCurrent(change)
        ? _draft.removeWhere(change.replaces)
        : _draft.add(change);
  }

  void reconcileDraft() {
    final snapshot = value;
    if (snapshot.support != DomainSupport.supported ||
        snapshot.freshness != Freshness.fresh ||
        snapshot.lastError != null ||
        snapshot.needsReconciliation) {
      return;
    }
    _draft.removeWhere(
      (final change) =>
          change is ChangeTorSettingsJob && _matchesCurrent(change),
    );
  }

  bool _matchesCurrent(final ChangeTorSettingsJob change) =>
      value.data?.enable == change.enable;

  Future<ServerMutationResult<({bool enable, String? onionAddress})>>
  setEnabled({required final bool enable}) => commands.mutate(
    domains: [reader.store],
    send: (final api) => api.setTorSettings(enable: enable),
    applyConfirmed: (final result) {
      final returned = result.payload.value;
      if (returned == null) {
        return [];
      }
      final applied = reader.store.patch(
        (final current) => current.withSwitch(
          enable: returned.enable,
          onionAddress: returned.onionAddress,
        ),
      );
      return applied ? [reader.store] : [];
    },
  );
}
