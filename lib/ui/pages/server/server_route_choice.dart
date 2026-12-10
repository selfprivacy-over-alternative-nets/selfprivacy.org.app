import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:selfprivacy/logic/api_maps/fork_routes.dart';
import 'package:selfprivacy/logic/api_maps/fork_transport.dart';
import 'package:selfprivacy/logic/cubit/app_readiness/app_readiness_cubit.dart';
import 'package:selfprivacy/ui/molecules/buttons/route_choice_button.dart';
import 'package:selfprivacy/ui/organisms/modals/route_choice_sheet.dart';

/// Top right on the Server page: for a server with two ways in (its public
/// name, and the onion address it told the app, [ForkRoutes]) the way this
/// device takes. Nothing at all for any other server.
class ServerRouteChoice extends StatelessWidget {
  const ServerRouteChoice({this.deviceTorAnswers = socksAnswers, super.key});

  /// Whether the Tor client of this device answers: the sheet's last line.
  final Future<bool> Function() deviceTorAnswers;

  /// Tor on this device (Linux: the tor service; Android: Orbot) answers on
  /// the SOCKS port the transport uses.
  static Future<bool> socksAnswers() async {
    try {
      final Socket socket = await Socket.connect(
        InternetAddress.loopbackIPv4,
        ForkTransport.socksPort,
        timeout: const Duration(seconds: 2),
      );
      socket.destroy();
      return true;
    } on SocketException {
      return false;
    }
  }

  @override
  Widget build(final BuildContext context) {
    final String domain = context.select(
      (final AppReadinessCubit cubit) => cubit.state.domain,
    );
    return StreamBuilder<String>(
      stream: ForkRoutes.changes.where((final changed) => changed == domain),
      builder: (final context, _) {
        if (!ForkRoutes.hasTwoWays(domain)) {
          return const SizedBox.shrink();
        }
        return RouteChoiceButton(
          viaTor: ForkRoutes.viaTor(domain),
          onPressed: () => unawaited(
            showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              builder: (_) => _RouteChoice(
                domain: domain,
                deviceTorAnswers: deviceTorAnswers,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RouteChoice extends StatefulWidget {
  const _RouteChoice({required this.domain, required this.deviceTorAnswers});

  final String domain;
  final Future<bool> Function() deviceTorAnswers;

  @override
  State<_RouteChoice> createState() => _RouteChoiceState();
}

class _RouteChoiceState extends State<_RouteChoice> {
  DeviceTor _deviceTor = DeviceTor.looking;

  @override
  void initState() {
    super.initState();
    unawaited(_lookAtDeviceTor());
  }

  Future<void> _lookAtDeviceTor() async {
    final bool answers = await widget.deviceTorAnswers();
    if (mounted) {
      setState(
        () => _deviceTor = answers ? DeviceTor.running : DeviceTor.notRunning,
      );
    }
  }

  @override
  Widget build(final BuildContext context) => RouteChoiceSheet(
    internetHost: ForkTransport.internetHost(widget.domain),
    onionHost: ForkRoutes.onionFor(widget.domain) ?? '',
    viaTor: ForkRoutes.viaTor(widget.domain),
    deviceTor: _deviceTor,
    torApp: Platform.isAndroid ? 'Orbot' : 'Tor',
    socksPort: ForkTransport.socksPort,
    onChanged: (final tor) {
      ForkRoutes.choose(widget.domain, tor: tor);
      setState(() {});
    },
  );
}
