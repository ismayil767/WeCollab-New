import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/booking.dart';
import '../../models/enums.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../util/format.dart';
import '../../widgets/badges.dart';
import '../../widgets/buttons.dart';
import '../../widgets/common.dart';
import '../../widgets/inputs.dart';
import 'submit_content_sheet.dart';

class BookingDetailScreen extends StatelessWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final booking =
        context.select<AppState, Booking?>((s) => s.bookingById(bookingId));
    if (booking == null) {
      return const Scaffold(body: LoadingView());
    }
    final c = booking.campaign;

    return Scaffold(
      backgroundColor: AppColors.page,
      appBar: AppBar(title: Text(c.venue.name)),
      body: ListView(
        padding: const EdgeInsets.all(Insets.page),
        children: [
          AppCard(
            padding: EdgeInsets.zero,
            clip: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppImage(c.cover, height: 150, width: double.infinity),
                Padding(
                  padding: const EdgeInsets.all(Insets.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AppBadge.bookingStatus(booking.status),
                          Gaps.w6,
                          AppBadge.campaignType(c.type),
                        ],
                      ),
                      Gaps.h12,
                      Text(c.name, style: AppText.h2),
                      Gaps.h6,
                      Text(c.offerSummary, style: AppText.bodySm),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Gaps.h20,
          if (booking.proposedSlots.isNotEmpty) ...[
            _ProposalCard(booking: booking),
            Gaps.h20,
          ],
          if (booking.invited && booking.inviteNote != null) ...[
            _InviteCard(booking: booking),
            Gaps.h20,
          ],
          if (booking.status == BookingStatus.inProgress ||
              booking.status == BookingStatus.completed) ...[
            _DeliverablesCard(booking: booking),
            Gaps.h20,
          ],
          const SectionHeader('Details'),
          Gaps.h12,
          AppCard(
            child: Column(
              children: [
                DetailRow(
                  icon: Icons.place_outlined,
                  label: 'Where',
                  value: c.venue.address,
                ),
                if (booking.visitAt != null)
                  DetailRow(
                    icon: Icons.event_outlined,
                    label: 'Visit',
                    value: Fmt.slot(booking.visitAt!),
                  )
                else if (booking.suggestedSlots.isNotEmpty)
                  DetailRow(
                    icon: Icons.event_outlined,
                    label: 'You offered',
                    value: '',
                    valueWidget: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final s in booking.suggestedSlots)
                          Text(Fmt.slot(s), style: AppText.label),
                      ],
                    ),
                  ),
                DetailRow(
                  icon: Icons.group_outlined,
                  label: 'Guests',
                  value: booking.guests == 1
                      ? 'Just you'
                      : '${booking.guests} people',
                ),
                if (booking.contentDueAt != null)
                  DetailRow(
                    icon: Icons.timer_outlined,
                    label: 'Content due',
                    value: Fmt.dateYear(booking.contentDueAt!),
                  ),
                DetailRow(
                  icon: Icons.checklist_rtl_outlined,
                  label: 'Deliverables',
                  value: c.deliverablesLabel,
                ),
              ],
            ),
          ),
          if (booking.message != null) ...[
            Gaps.h20,
            const SectionHeader('Your note'),
            Gaps.h12,
            AppCard(
              color: AppColors.soft,
              child: Text(booking.message!, style: AppText.bodySm),
            ),
          ],
          Gaps.h20,
          const SectionHeader('Timeline'),
          Gaps.h12,
          AppCard(child: _Timeline(events: booking.events)),
          if (booking.status == BookingStatus.completed) ...[
            Gaps.h20,
            _RateCard(booking: booking),
          ],
          Gaps.h32,
        ],
      ),
      bottomNavigationBar: _Actions(booking: booking),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final buttons = <Widget>[];

    if (booking.status == BookingStatus.applied) {
      buttons.add(
        Expanded(
          child: AppButton(
            label: 'Withdraw application',
            block: true,
            size: AppButtonSize.lg,
            variant: AppButtonVariant.danger,
            onPressed: () => _confirmWithdraw(context, state, booking),
          ),
        ),
      );
    } else if (booking.status == BookingStatus.upcoming) {
      buttons.addAll([
        Expanded(
          child: AppButton(
            label: 'Add to calendar',
            size: AppButtonSize.lg,
            variant: AppButtonVariant.secondary,
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Calendar export is not wired up yet.'),
              ),
            ),
          ),
        ),
        Gaps.w12,
        Expanded(
          child: AppButton(
            label: 'Cancel visit',
            size: AppButtonSize.lg,
            variant: AppButtonVariant.danger,
            onPressed: () => _confirmWithdraw(context, state, booking),
          ),
        ),
      ]);
    } else if (booking.status == BookingStatus.inProgress) {
      buttons.add(
        Expanded(
          child: AppButton(
            label: booking.deliverablesDone
                ? 'All deliverables submitted'
                : 'Submit content',
            block: true,
            size: AppButtonSize.lg,
            icon: Icons.upload_rounded,
            onPressed: booking.deliverablesDone
                ? null
                : () => showSubmitContentSheet(context, booking),
          ),
        ),
      );
    } else {
      return const SizedBox.shrink();
    }

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(Insets.lg),
          child: Row(children: buttons),
        ),
      ),
    );
  }

  static Future<void> _confirmWithdraw(
    BuildContext context,
    AppState state,
    Booking booking,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Withdraw?'),
        content: const Text(
          'The venue will be told you are no longer coming. Frequent '
          'withdrawals affect your track record.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(ctx).pop('Withdrawn by the creator'),
            child: Text(
              'Withdraw',
              style: AppText.label.copyWith(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (reason == null) return;
    await state.withdraw(booking.id, reason);
    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Application withdrawn.')),
    );
  }
}

class _ProposalCard extends StatelessWidget {
  const _ProposalCard({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    return AppCard(
      color: AppColors.primarySoft,
      border: const Color(0xFFF2DFB4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.event_repeat_outlined,
                size: 18,
                color: AppColors.primaryInk,
              ),
              Gaps.w8,
              Text(
                'New times proposed',
                style: AppText.h3.copyWith(color: AppColors.primaryInk),
              ),
            ],
          ),
          if (booking.proposalNote != null) ...[
            Gaps.h8,
            Text(
              booking.proposalNote!,
              style: AppText.bodySm.copyWith(color: AppColors.primaryInk),
            ),
          ],
          Gaps.h12,
          for (final slot in booking.proposedSlots)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                color: AppColors.white,
                border: const Color(0xFFF2DFB4),
                padding: const EdgeInsets.symmetric(
                  horizontal: Insets.md,
                  vertical: Insets.md,
                ),
                onTap: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await state.acceptProposedSlot(booking.id, slot);
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text('Visit confirmed for ${Fmt.slot(slot)}.'),
                    ),
                  );
                },
                child: Row(
                  children: [
                    Expanded(
                      child: Text(Fmt.slot(slot), style: AppText.label),
                    ),
                    Text(
                      'Accept',
                      style: AppText.label.copyWith(color: AppColors.accent),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.accent,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InviteCard extends StatelessWidget {
  const _InviteCard({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.accentSoft,
      border: const Color(0xFFD9CCE9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.mail_outline_rounded,
                size: 18,
                color: AppColors.accent,
              ),
              Gaps.w8,
              Text(
                '${booking.campaign.venue.name} invited you',
                style: AppText.h3.copyWith(color: AppColors.accent),
              ),
            ],
          ),
          Gaps.h8,
          Text(
            booking.inviteNote!,
            style: AppText.bodySm.copyWith(color: AppColors.accent),
          ),
        ],
      ),
    );
  }
}

class _DeliverablesCard extends StatelessWidget {
  const _DeliverablesCard({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final done = booking.deliverablesSubmitted;
    final total = booking.deliverablesRequired;
    final progress = total == 0 ? 0.0 : done / total;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: Text('Deliverables', style: AppText.h3)),
              Text('$done of $total', style: AppText.caption),
            ],
          ),
          Gaps.h12,
          ClipRRect(
            borderRadius: Corners.rPill,
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.tint,
              color: AppColors.accent,
            ),
          ),
          if (booking.content.isNotEmpty) ...[
            Gaps.h16,
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: booking.content.length,
                separatorBuilder: (_, __) => Gaps.w8,
                itemBuilder: (_, i) => AppImage(
                  booking.content[i].thumbnail,
                  width: 60,
                  height: 76,
                  radius: Corners.rSm,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.events});
  final List<BookingEvent> events;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Text('Nothing has happened yet.', style: AppText.caption);
    }
    return Column(
      children: [
        for (var i = 0; i < events.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      margin: const EdgeInsets.only(top: 5),
                      decoration: BoxDecoration(
                        color: i == events.length - 1
                            ? AppColors.accent
                            : AppColors.line2,
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (i != events.length - 1)
                      const Expanded(
                        child: VerticalDivider(
                          width: 9,
                          thickness: 1,
                          color: AppColors.line,
                        ),
                      ),
                  ],
                ),
                Gaps.w12,
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i == events.length - 1 ? 0 : 18,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(events[i].title, style: AppText.label),
                        if (events[i].subtitle != null) ...[
                          Gaps.h4,
                          Text(events[i].subtitle!, style: AppText.caption),
                        ],
                        Gaps.h4,
                        Text(
                          Fmt.relative(events[i].at),
                          style: AppText.micro,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _RateCard extends StatefulWidget {
  const _RateCard({required this.booking});
  final Booking booking;

  @override
  State<_RateCard> createState() => _RateCardState();
}

class _RateCardState extends State<_RateCard> {
  late int _rating = widget.booking.rating ?? 0;

  @override
  Widget build(BuildContext context) {
    final already = widget.booking.rating != null;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            already ? 'You rated this venue' : 'How was the visit?',
            style: AppText.h3,
          ),
          Gaps.h12,
          StarRating(
            value: _rating,
            onChanged: already
                ? null
                : (v) {
                    setState(() => _rating = v);
                    context
                        .read<AppState>()
                        .rateVenue(widget.booking.id, v, null);
                  },
          ),
          if (widget.booking.feedback != null) ...[
            Gaps.h12,
            Text(widget.booking.feedback!, style: AppText.bodySm),
          ],
        ],
      ),
    );
  }
}
