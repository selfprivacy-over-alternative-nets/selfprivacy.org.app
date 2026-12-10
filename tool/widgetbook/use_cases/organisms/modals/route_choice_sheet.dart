import 'package:flutter/material.dart';
import 'package:selfprivacy/ui/organisms/modals/route_choice_sheet.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart';
import '../../../catalog_case.dart';

const _onion = 'exampleexampleexampleexampleexampleexampleexampleexample.onion';

@UseCase(name: 'Internet', type: RouteChoiceSheet, path: '[Organisms]/modals')
Widget routeChoiceSheetInternet(final BuildContext context) => CatalogCase(
  key: const ValueKey('RouteChoiceSheet/Internet'),
  id: 'RouteChoiceSheet/Internet',
  variant: 'Internet',
  host: PreviewHost.sheet,
  width: 560,
  height: 520,
  builder: (final context, final fixtures, final controller, final update) =>
      RouteChoiceSheet(
        internetHost: 'api.example.org',
        onionHost: _onion,
        viaTor: false,
        deviceTor: DeviceTor.notRunning,
        torApp: 'Tor',
        socksPort: 9050,
        onChanged: (final tor) =>
            catalogActions.record(tor ? 'Over Tor' : 'Over the internet'),
      ),
);

@UseCase(name: 'Tor', type: RouteChoiceSheet, path: '[Organisms]/modals')
Widget routeChoiceSheetTor(final BuildContext context) => CatalogCase(
  key: const ValueKey('RouteChoiceSheet/Tor'),
  id: 'RouteChoiceSheet/Tor',
  variant: 'Tor',
  host: PreviewHost.sheet,
  width: 560,
  height: 520,
  builder: (final context, final fixtures, final controller, final update) =>
      RouteChoiceSheet(
        internetHost: 'api.example.org',
        onionHost: _onion,
        viaTor: true,
        deviceTor: DeviceTor.running,
        torApp: 'Orbot',
        socksPort: 9050,
        onChanged: (final tor) =>
            catalogActions.record(tor ? 'Over Tor' : 'Over the internet'),
      ),
);
