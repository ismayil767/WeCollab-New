import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/venue_profile.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/flow.dart';
import '../feed/campaign_card.dart';
import '../settings/support_screen.dart';

void openVenue(BuildContext context, String venueId) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => VenueProfileScreen(venueId: venueId),
    ));

/// The venue behind a campaign: about, where it is, what it is offering now and
/// what other creators said. Menu: block or report.
class VenueProfileScreen extends StatefulWidget {
  const VenueProfileScreen({super.key, required this.venueId});

  final String venueId;

  @override
  State<VenueProfileScreen> createState() => _VenueProfileScreenState();
}

class _VenueProfileScreenState extends State<VenueProfileScreen> {
  late Future<VenueProfile> _future = _load();

  Future<VenueProfile> _load() =>
      context.read<AppState>().repo.venueProfile(widget.venueId);

  void _reload() => setState(() => _future = _load());

  Future<void> _menu(VenueProfile p) async {
    final choice = await showAppSheet<String>(
      context,
      builder: (c) => Column(
        children: [
          MenuRow(
            icon: p.blocked ? Icons.check_circle_outline : Icons.block_rounded,
            title: p.blocked ? 'Unblock venue' : 'Block venue',
            subtitle: p.blocked
                ? 'Show its campaigns again'
                : "Hide this venue's campaigns from your feed",
            onTap: () => Navigator.of(c).pop('block'),
          ),
          MenuRow(
            icon: Icons.flag_outlined,
            title: 'Report venue',
            onTap: () => Navigator.of(c).pop('report'),
          ),
          MenuRow(
            icon: Icons.help_outline_rounded,
            title: 'Contact support',
            onTap: () => Navigator.of(c).pop('support'),
          ),
        ],
      ),
    );
    if (!mounted || choice == null) return;
    final state = context.read<AppState>();
    try {
      switch (choice) {
        case 'block':
          p.blocked
              ? await state.unblockVenue(p.venue.id)
              : await state.blockVenue(p.venue.id);
          if (mounted) {
            showNote(context, p.blocked ? 'Venue unblocked.' : 'Venue blocked.');
            _reload();
          }
        case 'report':
          await showReportSheet(
            context,
            title: 'Report this venue',
            reasons: const [
              'Fake or misleading venue',
              'Rude or unsafe behaviour',
              'Asked to deal outside WeCollab',
              'Other',
            ],
            onSend: (reason, details) =>
                state.repo.reportVenue(p.venue.id, reason, details),
          );
        case 'support':
          await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => const SupportScreen(),
          ));
      }
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.page,
      body: SafeArea(
        child: FutureBuilder<VenueProfile>(
          future: _future,
          builder: (context, snap) {
            final p = snap.data;
            return Column(
              children: [
                ScreenHeader(
                  title: 'Venue',
                  action: p == null
                      ? null
                      : CircleButton(
                          icon: Icons.more_horiz_rounded,
                          onPressed: () => _menu(p),
                        ),
                ),
                Expanded(
                  child: snap.hasError
                      ? EmptyState(
                          icon: Icons.storefront_outlined,
                          title: "Couldn't load this venue",
                          body: snap.error.toString(),
                          actionLabel: 'Try again',
                          onAction: _reload,
                        )
                      : p == null
                          ? const LoadingView()
                          : _Body(profile: p),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.profile});

  final VenueProfile profile;

  @override
  Widget build(BuildContext context) {
    final v = profile.venue;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        Layout.gutter,
        8,
        Layout.gutter,
        32,
      ),
      children: [
        SectionCard(
          child: Column(
            children: [
              Avatar(name: v.name, image: v.logo, size: 84),
              Gaps.h16,
              Text(v.name, style: AppText.h1, textAlign: TextAlign.center),
              Gaps.h4,
              Text(
                [v.category, v.district].where((s) => s.isNotEmpty).join(' · '),
                style: AppText.body,
              ),
              if (profile.blocked) ...[
                Gaps.h12,
                Text('You blocked this venue', style: AppText.sub),
              ],
              if (v.about != null && v.about!.isNotEmpty) ...[
                Gaps.h16,
                Text(
                  v.about!,
                  textAlign: TextAlign.center,
                  style: AppText.body.copyWith(color: AppColors.ink),
                ),
              ],
              Gaps.h16,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: AppColors.amber,
                  ),
                  Gaps.w4,
                  Text(
                    v.rating > 0 ? v.rating.toStringAsFixed(1) : 'New',
                    style: AppText.bodyStrong,
                  ),
                  Gaps.w12,
                  Text('${v.collabs} collabs', style: AppText.sub),
                ],
              ),
            ],
          ),
        ),
        if (profile.locations.isNotEmpty) ...[
          Gaps.h16,
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CardHeading('Where'),
                Gaps.h8,
                for (final l in profile.locations)
                  IconFactRow(
                    icon: Icons.place_outlined,
                    title: l.address.isEmpty ? l.name : l.address,
                    subtitle: l.city,
                  ),
              ],
            ),
          ),
        ],
        Gaps.h16,
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CardHeading('Campaigns (${profile.campaigns.length})'),
              Gaps.h12,
              if (profile.campaigns.isEmpty)
                Text('Nothing running right now.', style: AppText.sub)
              else
                SizedBox(
                  height: 300,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: profile.campaigns.length,
                    separatorBuilder: (_, __) => Gaps.w12,
                    itemBuilder: (_, i) => CampaignCard(
                      campaign: profile.campaigns[i],
                      width: 220,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (profile.reviews.isNotEmpty) ...[
          Gaps.h16,
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CardHeading('What creators say'),
                for (final r in profile.reviews)
                  Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(r.creator, style: AppText.bodyStrong),
                            const Spacer(),
                            const Icon(
                              Icons.star_rounded,
                              size: 16,
                              color: AppColors.amber,
                            ),
                            Text('${r.rating}', style: AppText.label),
                          ],
                        ),
                        Gaps.h4,
                        Text(r.quote, style: AppText.body),
                        if (r.at != null) ...[
                          Gaps.h4,
                          Text(
                            '${r.campaign} · ${Fmt.dateYear(r.at!)}',
                            style: AppText.sub,
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// "What went wrong?" bottom sheet used for both venue and booking reports.
Future<void> showReportSheet(
  BuildContext context, {
  required String title,
  required List<String> reasons,
  required Future<void> Function(String reason, String? details) onSend,
}) async {
  final sent = await showAppSheet<bool>(
    context,
    builder: (c) => _ReportForm(title: title, reasons: reasons, onSend: onSend),
  );
  if (sent == true && context.mounted) {
    showNote(context, 'Thanks. The WeCollab team will take a look.');
  }
}

class _ReportForm extends StatefulWidget {
  const _ReportForm({
    required this.title,
    required this.reasons,
    required this.onSend,
  });

  final String title;
  final List<String> reasons;
  final Future<void> Function(String, String?) onSend;

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  String? _reason;
  final _details = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _busy = true);
    try {
      await widget.onSend(
        _reason!,
        _details.text.trim().isEmpty ? null : _details.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        showError(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.title, style: AppText.h2),
        Gaps.h4,
        Text('Only the WeCollab team sees this.', style: AppText.sub),
        Gaps.h16,
        for (final r in widget.reasons)
          OptionTile(
            label: r,
            selected: r == _reason,
            onTap: () => setState(() => _reason = r),
          ),
        Gaps.h8,
        TextField(
          controller: _details,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Details (optional)',
          ),
        ),
        Gaps.h16,
        AppButton(
          label: 'Send report',
          loading: _busy,
          onPressed: _reason == null || _busy ? null : _send,
        ),
        Gaps.h8,
        AppButton(
          label: 'Cancel',
          variant: AppButtonVariant.quiet,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
