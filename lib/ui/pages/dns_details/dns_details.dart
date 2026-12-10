import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:selfprivacy/logic/api_maps/rest_maps/dns_providers/desired_dns_record.dart';
import 'package:selfprivacy/logic/cubit/app_readiness/app_readiness_cubit.dart';
import 'package:selfprivacy/logic/cubit/dns_records/dns_records_cubit.dart';
import 'package:selfprivacy/logic/cubit/server_installation/server_installation_cubit.dart';
import 'package:selfprivacy/ui/atoms/icons/brand_icons.dart';
import 'package:selfprivacy/ui/atoms/list_tiles/section_headline.dart';
import 'package:selfprivacy/ui/layouts/brand_hero_screen.dart';
import 'package:selfprivacy/ui/molecules/cards/dns_state_card.dart';
import 'package:selfprivacy/ui/molecules/list_items/dns_record_item.dart';
import 'package:selfprivacy/utils/fake_data.dart';
import 'package:skeletonizer/skeletonizer.dart';

@RoutePage()
class DnsDetailsPage extends StatefulWidget {
  const DnsDetailsPage({super.key});

  @override
  State<DnsDetailsPage> createState() => _DnsDetailsPageState();
}

class _DnsDetailsPageState extends State<DnsDetailsPage> {
  @override
  Widget build(final BuildContext context) {
    final AppReadinessState appReadinessState = context
        .watch<AppReadinessCubit>()
        .state;
    final bool isReady = appReadinessState is ServerConfigured;
    final String domain = appReadinessState.domain;
    if (!isReady) {
      return BrandHeroScreen(
        hasBackButton: true,
        heroIcon: BrandIcons.globe,
        heroTitle: context.tr('domain.screen_title'),
        heroSubtitle: context.tr('not_ready_card.in_menu'),
        children: const [],
      );
    }

    final cubit = context.watch<DnsRecordsCubit>();
    final state = cubit.state;
    final dnsRecords = state.dnsRecords;
    final recordsToShow = dnsRecords.isEmpty
        ? FakeSelfPrivacyData.desiredDnsRecords
        : dnsRecords;
    final checking = state.dnsState == DnsRecordsStatus.refreshing;
    // This fork: loaded and empty = this server needs no DNS records (.onion, a tunnel): say so, no placeholders.
    final bool noRecords =
        state.dnsState == DnsRecordsStatus.good && dnsRecords.isEmpty;
    final refreshing = checking || (dnsRecords.isEmpty && !noRecords);

    List<Widget> recordsSection(
      final String title,
      final String subtitle,
      final DnsRecordsCategory category,
    ) => [
      SectionHeadline(title: title, subtitle: subtitle),
      ...recordsToShow
          .where((final dnsRecord) => dnsRecord.category == category)
          .map(
            (final dnsRecord) => Skeletonizer(
              enabled: refreshing,
              enableSwitchAnimation: true,
              child: DnsRecordItem(
                dnsRecord: dnsRecord,
                refreshing: refreshing,
              ),
            ),
          ),
    ];

    final screen = BrandHeroScreen(
      hasBackButton: true,
      heroSubtitle: domain,
      heroIcon: BrandIcons.globe,
      heroTitle: context.tr('domain.screen_title'),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: MaterialLocalizations.of(
            context,
          ).refreshIndicatorSemanticLabel,
          onPressed: checking ? null : cubit.refresh,
        ),
      ],
      children: <Widget>[
        DnsStateCard(dnsState: state.dnsState, fixCallback: cubit.fix),
        const Gap(8),
        if (noRecords)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              context.tr(
                'domain.no_records_needed',
                namedArgs: {'setup': _setupLabel(domain)},
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else ...[
          ...recordsSection(
            context.tr('domain.services_title'),
            context.tr('domain.services_subtitle'),
            DnsRecordsCategory.services,
          ),
          const Gap(8),
          ...recordsSection(
            context.tr('domain.email_title'),
            context.tr('domain.email_subtitle'),
            DnsRecordsCategory.email,
          ),
          const Gap(8),
          ...recordsSection(
            context.tr('domain.other_title'),
            context.tr('domain.other_subtitle'),
            DnsRecordsCategory.other,
          ),
        ],
      ],
    );
    final scrollBehavior = ScrollConfiguration.of(context);
    return RefreshIndicator(
      onRefresh: cubit.refresh,
      child: ScrollConfiguration(
        behavior: scrollBehavior.copyWith(
          physics: AlwaysScrollableScrollPhysics(
            parent: scrollBehavior.getScrollPhysics(context),
          ),
        ),
        child: screen,
      ),
    );
  }
}

/// This fork: how the server is reached, read from its domain, so that the "no DNS records needed" text says why there is
/// nothing to set up. A one-hostname tunnel or a .onion address has no DNS records for the app to manage.
String _setupLabel(final String domain) {
  final String d = domain.toLowerCase();
  if (d.endsWith('.ts.net')) {
    return 'a Tailscale Funnel tunnel';
  }
  if (d.endsWith('.trycloudflare.com')) {
    return 'a Cloudflare quick tunnel';
  }
  if (d.endsWith('.ngrok-free.app') ||
      d.endsWith('.ngrok.app') ||
      d.endsWith('.ngrok.io')) {
    return 'an ngrok tunnel';
  }
  if (d.endsWith('.loca.lt')) {
    return 'a LocalTunnel tunnel';
  }
  if (d.endsWith('.pinggy.link')) {
    return 'a Pinggy tunnel';
  }
  if (d.endsWith('.onion')) {
    return 'a Tor hidden service';
  }
  return 'a tunnel (no DNS provider to manage)';
}
