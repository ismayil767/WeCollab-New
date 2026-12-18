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
import '../feed/campaign_detail_screen.dart';
import 'submit_content_sheet.dart';

/// White cards on the tinted page: the campaign, a progress stepper, the
/// request, what you get, what you'll post, then the actions for this stage.
class BookingDetailScreen extends StatelessWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final booking = context.select<AppState, Booking?>(
      (s) => s.bookingById(bookingId),
    );
    if (booking == null) {
      return const Scaffold(body: Center(child: Text('Collab not found')));
    }

    final c = booking.campaign;

    return Scaffold(
      backgroundColor: AppColors.page,
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: _headerTitle(booking.status),
              action: CircleButton(
                icon: Icons.more_horiz_rounded,
                onPressed: () => _showMenu(context, booking),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  Layout.gutter,
                  8,
                  Layout.gutter,
                  24,
                ),
                children: [
                  SectionCard(
                    padding: const EdgeInsets.all(14),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            CampaignDetailScreen(campaignId: c.id),
                      ),
                    ),
                    child: Row(
                      children: [
                        AppImage(
                          c.cover,
                          width: 60,
                          height: 60,
                          radius: Corners.tile,
                          placeholderSeed: c.venue.name,
                        ),
                        Gaps.w12,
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
                              Gaps.h2,
                              Text(c.venue.name, style: AppText.sub),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.faint,
                        ),
                      ],
                    ),
                  ),
                  Gaps.h16,
                  _ProgressCard(booking: booking),
                  if (booking.proposedSlots.isNotEmpty) ...[
                    Gaps.h16,
                    _ProposedTimes(booking: booking),
                  ],
                  Gaps.h16,
                  _RequestCard(booking: booking),
                  if (c.perk != null) ...[
                    Gaps.h16,
                    _WhatYouGet(booking: booking),
                  ],
                  Gaps.h16,
                  _WhatYouPost(booking: booking),
                  if (booking.content.isNotEmpty) ...[
                    Gaps.h16,
                    _SubmittedContent(booking: booking),
                  ],
                  Gaps.h24,
                  _Actions(booking: booking),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _headerTitle(BookingStatus s) => switch (s) {
        BookingStatus.applied => 'Application',
        BookingStatus.upcoming => 'Upcoming visit',
        BookingStatus.inProgress => 'In progress',
        BookingStatus.completed => 'Completed',
        _ => 'Collab',
      };

  void _showMenu(BuildContext context, Booking booking) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.storefront_outlined),
              title: Text('View ${booking.campaign.venue.name}'),
              onTap: () => Navigator.of(context).pop(),
            ),
            ListTile(
              leading: const Icon(Icons.help_outline_rounded),
              title: const Text('Get help'),
              onTap: () => Navigator.of(context).pop(),
            ),
            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: const Text('Report a problem'),
              onTap: () => Navigator.of(context).pop(),
            ),
            Gaps.h8,
          ],
        ),
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Text(text.toUpperCase(), style: AppText.eyebrow),
      );
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.booking});

  final Booking booking;

  int get _current => switch (booking.status) {
        BookingStatus.applied => 1,
        BookingStatus.upcoming => 2,
        BookingStatus.inProgress => 3,
        BookingStatus.completed => 4,
        _ => 1,
      };

  @override
  Widget build(BuildContext context) {
    final steps = <({String title, String? sub})>[
      (title: 'Applied', sub: Fmt.relative(booking.appliedAt)),
      (
        title: 'Venue reviews',
        sub: booking.status == BookingStatus.applied
            ? 'Usually replies within a day'
            : null,
      ),
      (
        title: 'Visit booked',
        sub: booking.visitAt == null ? null : Fmt.slot(booking.visitAt!),
      ),
      (
        title: 'Content posted',
        sub: booking.contentDueAt == null
            ? null
            : 'Due ${Fmt.date(booking.contentDueAt!)}',
      ),
      (title: 'Completed', sub: null),
    ];

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Eyebrow('Progress'),
          for (var i = 0; i < steps.length; i++)
            _Step(
              title: steps[i].title,
              subtitle: steps[i].sub,
              done: i < _current,
              current: i == _current,
              last: i == steps.length - 1,
            ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.title,
    required this.subtitle,
    required this.done,
    required this.current,
    required this.last,
  });

  final String title;
  final String? subtitle;
  final bool done;
  final bool current;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final active = done || current;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: done ? AppColors.accent : AppColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active ? AppColors.accent : AppColors.line2,
                    width: current ? 2 : 1,
                  ),
                ),
                child: done
                    ? const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: AppColors.white,
                      )
                    : current
                        ? Center(
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                          )
                        : null,
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 1.5,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: done ? AppColors.accent : AppColors.line,
                  ),
                ),
            ],
          ),
          Gaps.w12,
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.bodyStrong.copyWith(
                      color: active ? AppColors.ink : AppColors.faint,
                    ),
                  ),
                  if (subtitle != null) ...[
                    Gaps.h2,
                    Text(subtitle!, style: AppText.sub),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProposedTimes extends StatelessWidget {
  const _ProposedTimes({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Eyebrow('New times suggested'),
          if (booking.proposalNote != null) ...[
            Text(booking.proposalNote!, style: AppText.body),
            Gaps.h16,
          ],
          for (final slot in booking.proposedSlots)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                width: double.infinity,
                child: AppButton(
                  label: Fmt.slot(slot),
                  variant: AppButtonVariant.secondary,
                  height: 46,
                  onPressed: () => context
                      .read<AppState>()
                      .acceptProposedSlot(booking.id, slot),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: Layout.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: Layout.cardPadding),
            child: _Eyebrow('Your request'),
          ),
          SpecRow(
            label: 'Location',
            value: b.campaign.venue.name,
            padding: const EdgeInsets.only(bottom: 14),
          ),
          const Divider(height: 1),
          for (var i = 0; i < b.suggestedSlots.length; i++) ...[
            SpecRow(
              label: 'Option ${i + 1}',
              value: Fmt.slot(b.suggestedSlots[i]),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            const Divider(height: 1),
          ],
          SpecRow(
            label: 'Guest',
            value: b.guests > 1 ? '+${b.guests - 1} guest' : 'Just me',
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          if (b.status == BookingStatus.applied && b.expiresAt != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: Layout.cardPadding),
              child: Text(
                "If ${b.campaign.venue.name} doesn't reply by "
                '${Fmt.date(b.expiresAt!)}, the application expires and '
                'nothing is booked.',
                style: AppText.sub,
              ),
            ),
          ] else
            const SizedBox(height: Layout.cardPadding),
        ],
      ),
    );
  }
}

class _WhatYouGet extends StatelessWidget {
  const _WhatYouGet({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final c = booking.campaign;
    final items = <String>[
      if (c.perk != null) c.perk!,
      if (c.perkWorth != null) c.perkWorth!,
      if (c.fee != null && c.fee! > 0) '${c.fee} AZN fee after approval',
      if (c.guestsAllowed > 1 && c.guestNote != null) c.guestNote!,
    ];

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Eyebrow('What you get'),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(
                      color: AppColors.lavender,
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: AppColors.accent,
                    ),
                  ),
                  Gaps.w12,
                  Expanded(
                    child: Text(items[i], style: AppText.bodyStrong),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _WhatYouPost extends StatelessWidget {
  const _WhatYouPost({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final c = booking.campaign;
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: Layout.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: Layout.cardPadding),
            child: _Eyebrow("What you'll post"),
          ),
          for (final d in c.deliverables) ...[
            SpecRow(
              label: '${d.platform.label} ${d.type.label}',
              value: '× ${d.count}',
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            const Divider(height: 1),
          ],
          if (c.tagHandle != null) ...[
            SpecRow(
              label: 'Tag',
              value: c.tagHandle,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            const Divider(height: 1),
          ],
          SpecRow(
            label: 'Deadline',
            value: booking.contentDueAt == null
                ? '${c.contentDueDays} days after visit'
                : Fmt.date(booking.contentDueAt!),
            padding: const EdgeInsets.only(
              top: 14,
              bottom: Layout.cardPadding,
            ),
          ),
        ],
      ),
    );
  }
}

class _SubmittedContent extends StatelessWidget {
  const _SubmittedContent({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Eyebrow('Your posts'),
          for (final item in booking.content)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  AppImage(
                    item.thumbnail,
                    width: 52,
                    height: 52,
                    radius: Corners.tile,
                    placeholderSeed: item.id,
                  ),
                  Gaps.w12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${item.platform.label} ${item.type.label}',
                          style: AppText.bodyStrong,
                        ),
                        Gaps.h2,
                        Text(
                          '${Fmt.compact(item.views)} views',
                          style: AppText.sub,
                        ),
                      ],
                    ),
                  ),
                  item.approved
                      ? const StatusPill('Approved', tone: PillTone.green)
                      : const StatusPill(
                          'Changes asked',
                          tone: PillTone.amber,
                        ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final status = booking.status;

    if (status == BookingStatus.applied) {
      return AppButton(
        label: 'Withdraw application',
        variant: AppButtonVariant.danger,
        onPressed: () => _withdraw(context),
      );
    }

    if (status == BookingStatus.upcoming) {
      return Column(
        children: [
          AppButton(
            label: 'Add to calendar',
            variant: AppButtonVariant.secondary,
            onPressed: () {},
          ),
          Gaps.h12,
          AppButton(
            label: 'Cancel visit',
            variant: AppButtonVariant.danger,
            onPressed: () => _withdraw(context),
          ),
        ],
      );
    }

    if (status == BookingStatus.inProgress) {
      return AppButton(
        label: booking.deliverablesDone
            ? 'Add more content'
            : 'Submit content',
        onPressed: () => showSubmitContentSheet(context, booking),
      );
    }

    if (status == BookingStatus.completed && booking.rating == null) {
      return AppButton(
        label: 'Rate the venue',
        onPressed: () => _rate(context),
      );
    }

    return const SizedBox.shrink();
  }

  Future<void> _withdraw(BuildContext context) async {
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Withdraw this application?'),
        content: const Text(
          'The venue will be told you are no longer available. You can '
          'apply again while spots are open.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Withdraw'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await state.withdraw(booking.id, 'Withdrawn by creator');
    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Application withdrawn')),
    );
  }

  Future<void> _rate(BuildContext context) async {
    var rating = 5;
    final state = context.read<AppState>();
    final result = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.white,
      builder: (sheetContext) => StatefulBuilder(
        builder: (_, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(Layout.gutter),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How was ${booking.campaign.venue.name}?',
                  style: AppText.h2,
                ),
                Gaps.h20,
                Row(
                  children: [
                    for (var i = 1; i <= 5; i++)
                      IconButton(
                        icon: Icon(
                          i <= rating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 32,
                          color: AppColors.amber,
                        ),
                        onPressed: () => setSheetState(() => rating = i),
                      ),
                  ],
                ),
                Gaps.h20,
                AppButton(
                  label: 'Send rating',
                  onPressed: () =>
                      Navigator.of(sheetContext).pop(rating),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (result != null) {
      await state.rateVenue(booking.id, result, null);
    }
  }
}
