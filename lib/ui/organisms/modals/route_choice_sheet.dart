import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Whether the Tor client of this device answers on its SOCKS port.
enum DeviceTor { looking, running, notRunning }

/// "Reach this server over: Internet · Tor" for a server with two ways in,
/// and whether this device's Tor client answers. The choice belongs to this
/// device; [onChanged] keeps it.
class RouteChoiceSheet extends StatelessWidget {
  const RouteChoiceSheet({
    required this.internetHost,
    required this.onionHost,
    required this.viaTor,
    required this.deviceTor,
    required this.torApp,
    required this.socksPort,
    required this.onChanged,
    super.key,
  });

  /// The server's API by its public name.
  final String internetHost;

  /// The server's API by its onion address.
  final String onionHost;
  final bool viaTor;
  final DeviceTor deviceTor;

  /// The Tor client by its name on this platform: Orbot on Android.
  final String torApp;
  final int socksPort;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(final BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('tor_route.title'),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            RadioGroup<bool>(
              groupValue: viaTor,
              onChanged: (final bool? tor) {
                if (tor != null) {
                  onChanged(tor);
                }
              },
              child: Column(
                children: [
                  RadioListTile<bool>.adaptive(
                    key: const ValueKey('routeInternet'),
                    value: false,
                    title: Text(context.tr('tor_route.internet')),
                    subtitle: Text(internetHost),
                  ),
                  RadioListTile<bool>.adaptive(
                    key: const ValueKey('routeTor'),
                    value: true,
                    title: Text(context.tr('tor_route.tor')),
                    subtitle: Text(
                      onionHost,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(
                switch (deviceTor) {
                  DeviceTor.looking => Icons.hourglass_empty,
                  DeviceTor.running => Icons.check_circle_outline,
                  DeviceTor.notRunning => Icons.error_outline,
                },
                color: deviceTor == DeviceTor.notRunning
                    ? theme.colorScheme.error
                    : null,
              ),
              title: Text(switch (deviceTor) {
                DeviceTor.looking => context.tr('tor_route.device_looking'),
                DeviceTor.running => context.tr(
                  'tor_route.device_tor_running',
                  namedArgs: {'app': torApp},
                ),
                DeviceTor.notRunning => context.tr(
                  'tor_route.device_tor_not_running',
                  namedArgs: {'app': torApp, 'port': '$socksPort'},
                ),
              }),
              subtitle: Text(context.tr('tor_route.per_device')),
            ),
          ],
        ),
      ),
    );
  }
}
