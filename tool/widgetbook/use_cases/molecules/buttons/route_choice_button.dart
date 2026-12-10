import 'package:flutter/material.dart';
import 'package:selfprivacy/ui/molecules/buttons/route_choice_button.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart';
import '../../../catalog_case.dart';

@UseCase(name: 'Internet', type: RouteChoiceButton, path: '[Molecules]/buttons')
Widget routeChoiceButtonInternet(final BuildContext context) => CatalogCase(
  key: const ValueKey('RouteChoiceButton/Internet'),
  id: 'RouteChoiceButton/Internet',
  variant: 'Internet',
  host: PreviewHost.content,
  width: 560,
  height: 170,
  builder: (final context, final fixtures, final controller, final update) =>
      RouteChoiceButton(
        viaTor: false,
        onPressed: () => catalogActions.record('Choose the way'),
      ),
);

@UseCase(name: 'Tor', type: RouteChoiceButton, path: '[Molecules]/buttons')
Widget routeChoiceButtonTor(final BuildContext context) => CatalogCase(
  key: const ValueKey('RouteChoiceButton/Tor'),
  id: 'RouteChoiceButton/Tor',
  variant: 'Tor',
  host: PreviewHost.content,
  width: 560,
  height: 170,
  builder: (final context, final fixtures, final controller, final update) =>
      RouteChoiceButton(
        viaTor: true,
        onPressed: () => catalogActions.record('Choose the way'),
      ),
);
