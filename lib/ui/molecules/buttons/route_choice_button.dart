import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// The top-right button of a server with two ways in, its public name and its
/// onion address: it shows the way this device takes now, and opens the
/// choice. The way and the choice come from `ServerRouteChoice`
/// (`ui/pages/server/server_route_choice.dart`).
class RouteChoiceButton extends StatelessWidget {
  const RouteChoiceButton({
    required this.viaTor,
    required this.onPressed,
    super.key,
  });

  final bool viaTor;
  final VoidCallback onPressed;

  @override
  Widget build(final BuildContext context) => IconButton(
    key: const ValueKey('routeChoice'),
    icon: Icon(viaTor ? Icons.vpn_lock_outlined : Icons.public),
    tooltip: context.tr(
      viaTor ? 'tor_route.now_tor' : 'tor_route.now_internet',
    ),
    onPressed: onPressed,
  );
}
