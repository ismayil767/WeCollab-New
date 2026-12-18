import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/booking.dart';
import '../../models/enums.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/pills.dart';
import 'booking_detail_screen.dart';

/// Collabs: a big title, capsule tabs with counts, then flat rows with a
/// pastel thumbnail and a status pill.
class CollabsScreen extends StatefulWidget {
  const CollabsScreen({super.key});

  @override
  State<CollabsScreen> createState() => _CollabsScreenState();
}

class _CollabsScreenState extends State<CollabsScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    final tabs = <({String label, List<Booking> items})>[
      (label: 'Applied', items: state.openApplications),
      (label: 'Upcoming', items: state.upcoming),
      (label: 'In progress', items: state.inProgress),
      (label: 'Completed', items: state.completed),
      (label: 'Archived', items: state.archived),
    ];
    final current = tabs[_tab];

    return Container(
      color: AppColors.white,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Layout.gutter,
                12,
                Layout.gutter,
                0,
              ),
              child: Row(
                children: [
                  Expanded(child: Text('Collabs', style: AppText.title)),
                  CircleButton(
                    icon: Icons.calendar_today_outlined,
                    border: AppColors.line2,
                    onPressed: () => _showCalendar(context, state),
                  ),
                ],
              ),
            ),
            Gaps.h20,
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: Layout.gutter),
                itemCount: tabs.length,
                separatorBuilder: (_, __) => Gaps.w10,
                itemBuilder: (_, i) => SegmentPill(
                  label: tabs[i].label,
                  count: tabs[i].items.length,
                  selected: i == _tab,
                  onTap: () => setState(() => _tab = i),
                ),
              ),
            ),
            Gaps.h20,
            Expanded(
              child: current.items.isEmpty
                  ? EmptyState(
                      icon: Icons.calendar_today_outlined,
                      title: 'Nothing ${current.label.toLowerCase()}',
                      body: _emptyBody(current.label),
                    )
                  : RefreshIndicator(
                      onRefresh: () => context.read<AppState>().refresh(),
                      color: AppColors.accent,
                      child: ListView.separated(
                        padding: const EdgeInsets.only(
                          bottom: Layout.navClearance,
                        ),
                        itemCount: current.items.length,
                        separatorBuilder: (_, __) => const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: Layout.gutter,
                          ),
                          child: Divider(height: 1),
                        ),
                        itemBuilder: (_, i) =>
                            BookingRow(booking: current.items[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _emptyBody(String tab) => switch (tab) {
        'Applied' => 'Apply from Explore and your applications land here.',
        'Upcoming' => 'Once a venue accepts, your visit shows up here.',
        'In progress' =>
          'After a visit, this is where you submit your content.',
        'Completed' => 'Finished collabs and their ratings live here.',
        _ => 'Declined and expired applications are kept here.',
      };

  void _showCalendar(BuildContext context, AppState state) {
    final dated = [...state.upcoming, ...state.inProgress]
        .where((b) => b.visitAt != null)
        .toList()
      ..sort((a, b) => a.visitAt!.compareTo(b.visitAt!));

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Layout.gutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Your visits', style: AppText.h2),
              Gaps.h16,
              if (dated.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text('No visits booked yet.', style: AppText.body),
                )
              else
                for (final b in dated)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: const BoxDecoration(
                            color: AppColors.lavender,
                            borderRadius: Corners.tile,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                Fmt.weekday(b.visitAt!),
                                style: AppText.micro
                                    .copyWith(color: AppColors.accent),
                              ),
                              Text(
                                '${b.visitAt!.day}',
                                style: AppText.h5
                                    .copyWith(color: AppColors.accent),
                              ),
                            ],
                          ),
                        ),
                        Gaps.w12,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                b.campaign.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.bodyStrong,
                              ),
                              Text(
                                '${b.campaign.venue.name} · '
                                '${Fmt.time(b.visitAt!)}',
                                style: AppText.sub,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One row in the Collabs list.
class BookingRow extends StatelessWidget {
  const BookingRow({super.key, required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final c = booking.campaign;
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => BookingDetailScreen(bookingId: booking.id),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Layout.gutter,
          vertical: 16,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppImage(
              c.cover,
              width: 72,
              height: 72,
              radius: Corners.thumb,
              placeholderSeed: c.venue.name,
            ),
            Gaps.w16,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.h4,
                  ),
                  Gaps.h4,
                  Text(
                    _subtitle(booking),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.sub,
                  ),
                  Gaps.h8,
                  _statusPill(booking),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 24, left: 8),
              child: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.faint,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _subtitle(Booking b) {
    final venue = b.campaign.venue.name;
    return switch (b.status) {
      BookingStatus.applied when b.invited =>
        '$venue · Invited you · ${Fmt.inboxTime(b.appliedAt)} ago',
      BookingStatus.applied =>
        '$venue · Sent ${Fmt.relative(b.appliedAt)}',
      BookingStatus.upcoming when b.visitAt != null =>
        '$venue · ${Fmt.slot(b.visitAt!)}',
      BookingStatus.inProgress =>
        '$venue · ${b.deliverablesSubmitted} of '
            '${b.deliverablesRequired} delivered',
      BookingStatus.completed when b.visitAt != null =>
        '$venue · Visited ${Fmt.date(b.visitAt!)}',
      _ => '$venue · ${b.campaign.type.label}',
    };
  }

  static Widget _statusPill(Booking b) {
    if (b.status == BookingStatus.applied) {
      if (b.invited) return const StatusPill('Invited');
      if (b.proposedSlots.isNotEmpty) {
        return const StatusPill('New times suggested');
      }
      return const StatusPill('Waiting for venue', tone: PillTone.amber);
    }
    return switch (b.status) {
      BookingStatus.upcoming => const StatusPill('Confirmed',
          tone: PillTone.green),
      BookingStatus.inProgress => b.needsConfirmation
          ? const StatusPill('Changes requested', tone: PillTone.amber)
          : const StatusPill('Content due'),
      BookingStatus.completed =>
        const StatusPill('Completed', tone: PillTone.green),
      BookingStatus.declined =>
        const StatusPill('Declined', tone: PillTone.rose),
      _ => StatusPill(b.status.label, tone: PillTone.plain),
    };
  }
}
