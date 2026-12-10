import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:selfprivacy/config/get_it_config.dart';
import 'package:selfprivacy/logic/api_maps/fork_routes.dart';
import 'package:selfprivacy/logic/bloc/server_settings/server_settings_bloc.dart';
import 'package:selfprivacy/logic/cubit/app_readiness/app_readiness_cubit.dart';
import 'package:selfprivacy/logic/models/job_draft.dart';
import 'package:selfprivacy/ui/atoms/not_applied_label.dart';
import 'package:selfprivacy/ui/helpers/modals.dart';
import 'package:selfprivacy/utils/platform_adapter.dart';

/// This fork (selfprivacy-over-alternative-nets): Server ▸ Settings ▸ "Onion service (Tor)", under "Enable SSH" — the
/// server is reachable over Tor too, at an onion address of its own. Shown only for a server whose API has Tor
/// ([ServerSettingsState.hasTor]). Like the SSH switch it queues a change; the rebuild applies it, and the address
/// appears once Tor has made it.
///
/// It never cuts the way the app is on without a word: a server whose name IS its onion address has no other way in, so
/// there the switch cannot be turned off; and while this device reaches the server over Tor ([ForkRoutes.viaTor]),
/// switching it off asks first.
class TorSettingTile extends StatelessWidget {
  const TorSettingTile({
    required this.state,
    required this.onChanged,
    super.key,
  });

  final ServerSettingsState state;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(final BuildContext context) {
    final bool? enabled = state.torEnabled;
    final String? address = state.tor.data?.onionAddress;
    final bool pending = state.pending<ChangeTorSettingsJob>() != null;
    final TextTheme text = Theme.of(context).textTheme;
    final String domain = context.select(
      (final AppReadinessCubit cubit) => cubit.state.domain,
    );
    // a server reached at its onion address alone (installed with Tor as its only way in)
    final bool onlyWay = domain.endsWith('.onion') && enabled == true;
    if (enabled == null) {
      return ListTile(
        title: Text(context.tr('server.tor.title')),
        subtitle: Text(context.tr('server.tor.hint')),
        trailing: Text(context.tr('basis.no_data')),
        enabled: false,
      );
    }
    return SwitchListTile.adaptive(
      value: enabled,
      title: Text(context.tr('server.tor.title')),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr('server.tor.hint')),
          if (enabled && !pending && address != null)
            Row(
              children: [
                Expanded(
                  child: SelectableText(
                    address,
                    style: text.bodySmall?.copyWith(fontFamily: 'monospace'),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy_outlined, size: 18),
                  tooltip: context.tr('server.tor.copy'),
                  onPressed: () async {
                    await PlatformAdapter.setClipboard(address);
                    getIt<NavigationService>().showSnackBar(
                      'basis.copied_to_clipboard'.tr(),
                    );
                  },
                ),
              ],
            )
          else if (enabled && !pending)
            Text(
              context.tr('server.tor.no_address_yet'),
              style: text.bodySmall,
            ),
          if (onlyWay)
            Text(context.tr('server.tor.only_way'), style: text.bodySmall),
          if (pending) const NotAppliedLabel(),
        ],
      ),
      onChanged: state.canEditTor && !onlyWay
          ? (final bool value) {
              if (value || !ForkRoutes.viaTor(domain)) {
                onChanged(value);
                return;
              }
              showPopUpAlert(
                context: context,
                alertTitle: context.tr('server.tor.off_over_tor_title'),
                description: context.tr('server.tor.off_over_tor'),
                actionButtonTitle: context.tr('server.tor.switch_off'),
                actionButtonOnPressed: () => onChanged(false),
              );
            }
          : null,
    );
  }
}
